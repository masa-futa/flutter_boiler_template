#!/usr/bin/env bash
# 変更されたファイルが「AI が自動では触らない場所」に当たらないかを確かめる。
# 当たったファイルを表示して 1 で終わる。当たらなければ 0。
# 使い方: check-protected-paths.sh <パターンのファイル> < 変更されたファイルの一覧（NUL 区切り）
#   一覧は `git -c core.quotePath=false diff --name-only -z` で作る。
#   改行区切りにすると、日本語などを含むパスが引用符つきで出て、パターンに当たらなくなる。
set -euo pipefail

patterns_file="${1:-.github/flow/protected-paths.txt}"

patterns=()
while IFS= read -r line || [[ -n "$line" ]]; do
  line="${line%%$'\r'}"
  [[ -z "$line" || "$line" == \#* ]] && continue
  patterns+=("$line")
done < "$patterns_file"

hit=0
while IFS= read -r -d '' file || [[ -n "$file" ]]; do
  [[ -z "$file" ]] && continue
  for pattern in "${patterns[@]}"; do
    # shellcheck disable=SC2053 # 右辺をパターンとして当てるため、わざと引用しない
    if [[ "$file" == $pattern ]]; then
      echo "$file （パターン: $pattern）"
      hit=1
      break
    fi
  done
done

exit "$hit"
