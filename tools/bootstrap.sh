#!/usr/bin/env bash
# 作業を始める前の用意：依存を取得し、コミットしていない生成物を作る。
# 使い方: mise run bootstrap
set -euo pipefail

cd "$(dirname "$0")/.."

# pubspec.lock と食い違えば失敗する
flutter pub get --enforce-lockfile

# 環境の値（packages/features/environment）は、.env から生成する。
# .env も生成物も秘密の値を含むのでコミットしていない。なければ、見本の値で作る
env_dir="packages/features/environment"
if [[ ! -f "$env_dir/.env" ]]; then
  cp "$env_dir/.env.example" "$env_dir/.env"
  echo "$env_dir/.env を、見本（.env.example）から作りました"
fi
if [[ ! -f "$env_dir/lib/src/env/env.g.dart" ]]; then
  (cd "$env_dir" && dart run build_runner build --delete-conflicting-outputs)
fi
