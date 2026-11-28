#!/usr/bin/env bash
# .github/labels.yml にあるラベルを作る・更新する。定義にないラベルは消さない。
# 使い方: sync-labels.sh [labels.yml のパス]
# DRY_RUN=1 のときは、実行するコマンドを表示するだけ。
set -euo pipefail

file="${1:-.github/labels.yml}"
count="$(yq 'length' "$file")"

for ((i = 0; i < count; i++)); do
  name="$(yq -r ".[$i].name" "$file")"
  color="$(yq -r ".[$i].color" "$file")"
  description="$(yq -r ".[$i].description // \"\"" "$file")"
  if [[ "${DRY_RUN:-}" == "1" ]]; then
    echo "gh label create '$name' --color '$color' --description '$description' --force"
  else
    gh label create "$name" --color "$color" --description "$description" --force
  fi
done
