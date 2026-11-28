#!/usr/bin/env bash
# ルートの pubspec.yaml の workspace: にあるパッケージのフォルダを、1行に1つ出す。
# ほかのスクリプトから呼ぶ。
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
awk '
  /^workspace:/ { in_list = 1; next }
  in_list && /^[[:space:]]*-[[:space:]]*/ { sub(/^[[:space:]]*-[[:space:]]*/, ""); print; next }
  in_list && /^[^[:space:]]/ { in_list = 0 }
' "$root/pubspec.yaml"
