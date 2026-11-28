#!/usr/bin/env bash
# .github/initialization/ の Markdown を、1枚につき1つの Issue にする。
# 各ファイルの先頭に、次の形で題名とラベルを書く（ラベルは「,」区切りで1行）。
#   ---
#   title: "[初期セットアップ] ..."
#   labels: initialization, required
#   ---
# README.md は Issue にしない。
# 使い方: create-init-issues.sh [フォルダ]
# DRY_RUN=1 のときは、作る Issue の題名とラベルを表示するだけ。
set -euo pipefail

dir="${1:-.github/initialization}"

# 途中で止まってやり直したときに、同じ Issue を2回作らない
existing=""
if [[ "${DRY_RUN:-}" != "1" ]]; then
  existing="$(gh issue list --state all --label initialization --limit 200 --json title --jq '.[].title')"
fi

shopt -s nullglob
for file in "$dir"/*.md; do
  [[ "$(basename "$file")" == "README.md" ]] && continue

  if [[ "$(head -n 1 "$file")" != "---" ]]; then
    echo "先頭に --- がないので飛ばします: $file" >&2
    continue
  fi

  # 2つ目の --- の行番号
  end="$(awk 'NR > 1 && $0 == "---" { print NR; exit }' "$file")"
  if [[ -z "$end" ]]; then
    echo "題名とラベルの終わりの --- がないので飛ばします: $file" >&2
    continue
  fi

  header="$(sed -n "2,$((end - 1))p" "$file")"
  title="$(printf '%s\n' "$header" | sed -n 's/^title:[[:space:]]*//p' | head -n 1 | sed -e 's/^"//' -e 's/"$//')"
  labels="$(printf '%s\n' "$header" | sed -n 's/^labels:[[:space:]]*//p' | head -n 1 | sed -e 's/[[:space:]]*,[[:space:]]*/,/g')"

  if [[ -z "$title" ]]; then
    echo "title がないので飛ばします: $file" >&2
    continue
  fi

  body="$(mktemp)"
  tail -n "+$((end + 1))" "$file" > "$body"

  if [[ "${DRY_RUN:-}" != "1" ]] && printf '%s\n' "$existing" | grep -q -x -F "$title"; then
    echo "同じ題名の Issue があるので飛ばします: $title"
    rm -f "$body"
    continue
  fi

  if [[ "${DRY_RUN:-}" == "1" ]]; then
    echo "title=$title | labels=$labels | 本文 $(wc -l < "$body" | tr -d ' ') 行"
  else
    gh issue create --title "$title" --body-file "$body" --label "$labels"
  fi
  rm -f "$body"
done
