#!/usr/bin/env bash
# 目印つきのコメントを1つだけ保つ。あれば書き換え、なければ新しく書く。
# Issue にも PR にも使える。
# 使い方: upsert-comment.sh <Issue か PR の番号> <目印> <本文のファイル>
#   目印の例: triage:v1 → 本文の先頭に <!-- triage:v1 --> を付ける
set -euo pipefail

number="$1"
marker="<!-- $2 -->"
body_file="$3"
repo="${GITHUB_REPOSITORY:?GITHUB_REPOSITORY が要ります}"

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
{
  echo "$marker"
  cat "$body_file"
} > "$tmp"

# ワークフロー自身（Bot）が書いた、同じ目印のコメントだけを対象にする
comment_id="$(
  gh api --paginate "repos/$repo/issues/$number/comments" \
    | jq -rs --arg m "$marker" \
      '[.[][] | select(.user.type == "Bot") | select(.body | startswith($m))] | first | .id // empty'
)"

if [[ -n "$comment_id" ]]; then
  gh api --method PATCH "repos/$repo/issues/comments/$comment_id" -F "body=@$tmp" > /dev/null
  echo "コメントを書き換えました: $comment_id"
else
  gh api --method POST "repos/$repo/issues/$number/comments" -F "body=@$tmp" > /dev/null
  echo "コメントを書きました"
fi
