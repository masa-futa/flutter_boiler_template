#!/usr/bin/env bash
# workspace の全パッケージの lib/ と test/ を整形する。生成されたコードは対象にしない。
# 使い方: mise run format         … 書き換える
#         mise run format:check   … 書き換えずに、整形されていないファイルがあれば失敗する
set -euo pipefail

cd "$(dirname "$0")/.."

files=()
while IFS= read -r package; do
  for dir in lib test; do
    [[ -d "$package/$dir" ]] || continue
    while IFS= read -r -d '' file; do
      files+=("$file")
    done < <(find "$package/$dir" -name '*.dart' \
      -not -name '*.g.dart' -not -name '*.freezed.dart' -not -name '*.gen.dart' \
      -not -path '*/generated/*' -print0)
  done
done < <(./tools/packages.sh)

if [[ "${1:-}" == "--check" ]]; then
  dart format --output=none --set-exit-if-changed "${files[@]}"
else
  dart format "${files[@]}"
fi
