#!/usr/bin/env python3
"""AI レビューの結果を、PR のレビューとして投稿する。

- 周ごとに新しいレビューとして投稿する（前の周の投稿は書き換えない）
- 本文は、7つの分類ごとの表に、指摘を全部並べる（docs/review.md の「投稿の形」）
- 差分の中の行への指摘は、コードの該当行にも付ける
- 「必ず直す」が残っていれば、コミットに付ける結果（ai-review）を失敗にする

AI は動かない。AI の結果（JSON）を受け取り、決まった形に整えて投稿するだけ。

環境変数:
  RESULT             AI の結果（JSON）。STOPPED=true のときは要らない
  PR_NUMBER          PR の番号
  SHA                レビューしたコミット
  FROM_SHA           見た範囲の始まり（1周目は元のブランチの先頭、2周目からは前の周のコミット）
  ROUND              何周目か
  AUTOMATION         自動化そのもの（.github/・.claude/）を変える PR なら true
  STOPPED            「必ず直す」が続いたため、AI を動かさずに人へ返すなら true
  RESET              周の数え直し（reset）で動いたなら true。投稿に印を残す
  GITHUB_REPOSITORY  owner/name
  DIFF_FILE          差分のファイル（なければ gh pr diff で取る）
  DRY_RUN            1 なら、投稿する内容を表示するだけ
"""

from __future__ import annotations

import json
import os
import re
import subprocess
import sys

MARKER = "ai-review:v2"
MAX_ROUNDS = 3

SEVERITIES = {
    "must": ("🔴", "must", "必ず直す"),
    "should": ("🟡", "should", "直したほうがよい"),
    "nit": ("🟢", "nits", "細かいこと"),
    "ask": ("💬", "ask", "質問"),
}
ORDER = {key: index for index, key in enumerate(SEVERITIES)}

# 分類（docs/review.md と pr-review スキルの「分類」と同じ番号）
CATEGORIES = {
    1: "仕様・要件",
    2: "PR 本文と実装",
    3: "構成",
    4: "規約",
    5: "実装の質",
    6: "セキュリティ・ログ",
    7: "テスト",
}


def run_gh(args: list[str], stdin: str | None = None) -> str:
    done = subprocess.run(
        ["gh", *args], input=stdin, capture_output=True, text=True, check=False
    )
    if done.returncode != 0:
        raise RuntimeError(done.stderr.strip() or f"gh {' '.join(args)} が失敗しました")
    return done.stdout


def commentable_lines(diff: str) -> dict[str, set[int]]:
    """差分から、コメントを付けられる行（変更後の側）をファイルごとに集める。"""
    lines_by_path: dict[str, set[int]] = {}
    path: str | None = None
    new_line = 0
    in_hunk = False
    for line in diff.splitlines():
        if line.startswith("diff --git "):
            path = None
            in_hunk = False
        elif not in_hunk and line.startswith("+++ "):
            target = line[4:].strip()
            path = None if target == "/dev/null" else re.sub(r"^b/", "", target)
        elif line.startswith("@@"):
            found = re.match(r"@@ -\d+(?:,\d+)? \+(\d+)(?:,\d+)? @@", line)
            if found and path is not None:
                new_line = int(found.group(1))
                in_hunk = True
        elif in_hunk and path is not None:
            if line.startswith("+") or line.startswith(" "):
                lines_by_path.setdefault(path, set()).add(new_line)
                new_line += 1
            elif line.startswith("-") or line.startswith("\\"):
                pass
            else:
                in_hunk = False
    return lines_by_path


def label(severity: str) -> str:
    emoji, term, meaning = SEVERITIES[severity]
    return f"{emoji} **{term}**（{meaning}）"


def cell(text: str) -> str:
    """表の1マスに入れられる形にする（縦棒と改行を逃がす）。"""
    return text.strip().replace("|", "\\|").replace("\r", "").replace("\n", "<br>")


def id_number(finding: dict) -> int:
    found = re.fullmatch(r"R(\d+)", (finding.get("id") or "").strip())
    return int(found.group(1)) if found else 10**9


def short(sha: str) -> str:
    return sha[:7]


def category_of(finding: dict) -> int:
    value = finding.get("category")
    return value if value in CATEGORIES else 5


def where(finding: dict) -> str:
    path = (finding.get("path") or "").strip()
    if not path:
        return "（全体）"
    if isinstance(finding.get("line"), int):
        return f"`{path}:{finding['line']}`"
    return f"`{path}`"


def finding_text(finding: dict) -> str:
    """コードの行に付ける指摘の本文。"""
    category = category_of(finding)
    text = f"{label(finding['severity'])}・{finding.get('id', '')}・{category}. {CATEGORIES[category]}"
    text += f"\n\n{finding['body'].strip()}"
    fix = (finding.get("fix") or "").strip()
    if fix:
        text += f"\n\n**直す案**：{fix}"
    basis = (finding.get("basis") or "").strip()
    if basis:
        text += f"\n\n**根拠**：{basis}"
    return text


def build(
    result: dict,
    diff: str,
    round_number: int,
    sha: str,
    automation: bool,
    reset: bool = False,
    from_sha: str = "",
    allow_inline: bool = True,
):
    findings = [f for f in result.get("findings", []) if f.get("severity") in SEVERITIES]
    findings.sort(key=lambda f: (ORDER[f["severity"]], id_number(f)))
    counts = {key: sum(1 for f in findings if f["severity"] == key) for key in SEVERITIES}
    valid = commentable_lines(diff) if allow_inline else {}

    inline, inline_ids = [], set()
    for index, finding in enumerate(findings):
        path, line = finding.get("path", ""), finding.get("line")
        if isinstance(line, int) and line in valid.get(path, set()):
            inline.append(
                {"path": path, "line": line, "side": "RIGHT", "body": finding_text(finding)}
            )
            inline_ids.add(index)

    by_category: dict[int, list[tuple[int, dict]]] = {number: [] for number in CATEGORIES}
    for index, finding in enumerate(findings):
        by_category[category_of(finding)].append((index, finding))

    checked: dict[int, dict] = {}
    for item in result.get("categories", []):
        if item.get("category") in CATEGORIES:
            checked[item["category"]] = item

    scope = f"`{short(from_sha)}..{short(sha)}`" if from_sha else f"`{short(sha)}`"
    out = [
        f"<!-- {MARKER} round={round_number} must={counts['must']} sha={sha}{' reset=1' if reset else ''} -->",
        f"## 🤖 AI レビュー（{round_number} 周目、{scope}）",
        "",
        "| 分類 | 🔴 | 🟡 | 🟢 | 💬 |",
        "| --- | :---: | :---: | :---: | :---: |",
    ]
    for number, name in CATEGORIES.items():
        row = [sum(1 for _, f in by_category[number] if f["severity"] == key) for key in SEVERITIES]
        out.append(f"| {number}. {name} | " + " | ".join(str(n) for n in row) + " |")
    out.append("| **合計** | " + " | ".join(f"**{counts[key]}**" for key in SEVERITIES) + " |")
    out.append("")

    verdict = "🔴 あり → 要修正" if counts["must"] else "🔴 なし → コメントのみ"
    out.append(f"**判定：** {verdict}")
    premise = (result.get("premise") or "").strip()
    if premise:
        out.append(f"**前提：** {premise}")
    out += [
        "",
        "🔴 must（必ず直す）・🟡 should（直したほうがよい）・🟢 nits（細かいこと）・💬 ask（質問）。"
        "🔴 が残っていると `ai-review` は失敗します。",
    ]
    if inline:
        out.append(f"指摘のうち {len(inline)} 件は、コードの該当行にも付けています（場所に 📌）。")
    out.append("")

    previous = result.get("previous", [])
    if previous:
        out += ["### 前の周の指摘", ""]
        for item in previous:
            mark = "✅ 直った" if item.get("status") == "resolved" else "❌ 残っている"
            ident = (item.get("id") or "").strip()
            head = f"{mark}（{ident}）" if ident else mark
            out.append(f"- {head}：{item.get('summary', '').strip()}")
        out.append("")

    for number, name in CATEGORIES.items():
        out += [f"### {number}. {name}", ""]
        item = checked.get(number)
        note = (item or {}).get("note", "").strip()
        if item is None:
            out.append("⚠️ 未確認：AI がこの分類の結果を返しませんでした")
        elif item.get("status") == "unverified":
            out.append(f"⚠️ 未確認：{note}")
        else:
            out.append(f"確認したこと：{note}")
        out.append("")
        rows = by_category[number]
        if not rows:
            out += ["指摘なし", ""]
            continue
        out += ["| ID | 重要度 | 場所 | 指摘 | 直す案 |", "| --- | --- | --- | --- | --- |"]
        for index, finding in rows:
            emoji, term, _ = SEVERITIES[finding["severity"]]
            place = where(finding) + (" 📌" if index in inline_ids else "")
            body = finding["body"].strip()
            basis = (finding.get("basis") or "").strip()
            if basis:
                body += f"\n根拠：{basis}"
            out.append(
                f"| {cell(finding.get('id', ''))} | {emoji} {term} | {place} | {cell(body)} | {cell(finding.get('fix') or '')} |"
            )
        out.append("")

    out_of_scope = [text for text in result.get("out_of_scope", []) if text.strip()]
    out += ["### この PR の外の、前からの問題", ""]
    out += [f"- {text.strip()}" for text in out_of_scope] or ["なし"]
    out.append("")

    for_human = [text for text in result.get("for_human", []) if text.strip()]
    if for_human:
        out += ["### 👀 人に見てほしいこと", ""]
        out += [f"- {text.strip()}" for text in for_human]
        out.append("")

    level = (result.get("review_level") or "").strip()
    if level:
        out += ["### レビューレベルの提案", "", level, ""]

    if automation:
        out += [
            "> [!WARNING]",
            "> この PR は自動化そのもの（`.github/`・`.claude/`）を変えます。"
            "レビューの手順や基準も変えられるので、`ai-review` の結果を当てにせず、人が差分を確かめてください。",
            "",
        ]
    if counts["must"] > 0 and round_number >= MAX_ROUNDS:
        out += [
            "> [!NOTE]",
            f"> {MAX_ROUNDS} 周続けて「必ず直す」が残ると、AI のレビューは止まり、人に返します。",
            "",
        ]

    return "\n".join(out).rstrip() + "\n", inline, counts


def stopped_body(round_number: int, sha: str) -> str:
    return (
        f"<!-- {MARKER}-stopped round={round_number} sha={sha} -->\n"
        "## 🤖 AI レビュー（止めました）\n\n"
        f"{MAX_ROUNDS} 周続けて 🔴 must（必ず直す）が残ったため、AI のレビューを止めました。"
        "ここからは人が判断してください。\n\n"
        "もう一度 AI にレビューさせるときは、Actions の「PR Review」を、"
        "PR の番号を入れ、`reset` にチェックを入れて実行します。\n"
    )


def post_review(repo: str, pr: str, sha: str, body: str, inline: list[dict], fallback_body: str) -> None:
    payload = {"commit_id": sha, "event": "COMMENT", "body": body}
    if inline:
        try:
            run_gh(
                ["api", "--method", "POST", f"repos/{repo}/pulls/{pr}/reviews", "--input", "-"],
                stdin=json.dumps({**payload, "comments": inline}),
            )
            return
        except RuntimeError as error:
            # 行に付けられなかったときは、行に付けない形の本文で投稿し直す（指摘は全部、本文の表にある）
            print(f"行への投稿に失敗したので、本文だけで投稿します: {error}", file=sys.stderr)
            payload["body"] = fallback_body
    run_gh(
        ["api", "--method", "POST", f"repos/{repo}/pulls/{pr}/reviews", "--input", "-"],
        stdin=json.dumps(payload),
    )


def set_status(repo: str, sha: str, state: str, description: str) -> None:
    run_gh(
        [
            "api", "--method", "POST", f"repos/{repo}/statuses/{sha}",
            "-f", f"state={state}", "-f", "context=ai-review", "-f", f"description={description}",
        ]
    )


def main() -> int:
    repo = os.environ["GITHUB_REPOSITORY"]
    pr = os.environ["PR_NUMBER"]
    sha = os.environ["SHA"]
    round_number = int(os.environ.get("ROUND", "1"))
    automation = os.environ.get("AUTOMATION") == "true"
    stopped = os.environ.get("STOPPED") == "true"
    dry_run = os.environ.get("DRY_RUN") == "1"

    if stopped:
        body, inline = stopped_body(round_number, sha), []
        fallback_body = body
        state, description = "failure", f"{MAX_ROUNDS} 周で収まりませんでした。人が判断してください"
    else:
        raw = os.environ.get("RESULT", "")
        if not raw:
            print("AI の結果が空です", file=sys.stderr)
            return 1
        result = json.loads(raw)
        diff_file = os.environ.get("DIFF_FILE")
        diff = open(diff_file, encoding="utf-8").read() if diff_file else run_gh(["pr", "diff", pr])
        reset = os.environ.get("RESET") == "true"
        from_sha = os.environ.get("FROM_SHA", "")
        body, inline, counts = build(result, diff, round_number, sha, automation, reset, from_sha)
        fallback_body = build(
            result, diff, round_number, sha, automation, reset, from_sha, allow_inline=False
        )[0]
        if counts["must"] == 0:
            state, description = "success", "必ず直す指摘はありません"
        else:
            state, description = "failure", f"必ず直す指摘が {counts['must']} 件あります"

    if dry_run:
        print(body)
        print(f"--- コードの行に付ける指摘: {len(inline)} 件")
        for comment in inline:
            print(f"[{comment['path']}:{comment['line']}]\n{comment['body']}\n")
        print(f"--- ai-review: {state}（{description}）")
        return 0

    post_review(repo, pr, sha, body, inline, fallback_body)
    set_status(repo, sha, state, description)
    print(f"投稿しました（行に付けた指摘 {len(inline)} 件、ai-review: {state}）")
    return 0


if __name__ == "__main__":
    sys.exit(main())
