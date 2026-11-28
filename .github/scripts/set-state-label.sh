#!/usr/bin/env bash
# Issue の「状態」のラベルを1つに付け替える。
# 使い方: set-state-label.sh <Issue 番号> <triage|needs-info|needs-human|ai-ready|in-progress|none>
# none のときは、状態のラベルを全部はずす。
# DRY_RUN=1 のときは、実行するコマンドを表示するだけ。
set -euo pipefail

issue="$1"
new="$2"
states=(triage needs-info needs-human ai-ready in-progress)

valid=0
for s in "${states[@]}" none; do
  [[ "$s" == "$new" ]] && valid=1
done
if [[ "$valid" != "1" ]]; then
  echo "状態のラベルではありません: $new" >&2
  exit 2
fi

args=()
for s in "${states[@]}"; do
  [[ "$s" != "$new" ]] && args+=(--remove-label "$s")
done
[[ "$new" != "none" ]] && args+=(--add-label "$new")

if [[ "${DRY_RUN:-}" == "1" ]]; then
  echo "gh issue edit $issue ${args[*]}"
else
  gh issue edit "$issue" "${args[@]}"
fi
