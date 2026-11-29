#!/usr/bin/env bash
# テストのあるパッケージで、テストを回す。1つでも失敗すれば、最後に失敗で終わる。
# 使い方: mise run test                               … workspace の全パッケージ
#         mise run test packages/features/todo        … パッケージを絞る
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1

if [[ "$#" -gt 0 ]]; then
  packages=("$@")
  # 引数で絞ったときは、指定の間違いを「成功」にしない
  for package in "${packages[@]}"; do
    if [[ ! -d "$package/test" ]]; then
      echo "テストのフォルダがありません: $package/test" >&2
      exit 1
    fi
  done
else
  packages=()
  while IFS= read -r package; do
    packages+=("$package")
  done < <(./tools/packages.sh)
fi

failed=()
ran=0
for package in "${packages[@]}"; do
  [[ -d "$package/test" ]] || continue
  echo "::group::flutter test（$package）"
  # --no-pub：依存は bootstrap で取ってある。付けないと、パッケージごとに pub.dev へ取りに行き、
  # ネットワークを絞った AI の囲いの中では失敗する
  if (cd "$package" && flutter test --no-pub); then
    :
  else
    failed+=("$package")
  fi
  echo "::endgroup::"
  ran=$((ran + 1))
done

echo "テストを回したパッケージ: $ran"
if [[ "${#failed[@]}" -gt 0 ]]; then
  echo "失敗したパッケージ:"
  printf '  %s\n' "${failed[@]}"
  exit 1
fi
