---
title: "[初期セットアップ] 使う構成を1つ選び、要らないサンプルを消す"
labels: initialization, required
---

## 概要

このテンプレートには、アーキテクチャを比べるためのサンプルアプリが6つ入っています（`packages/app/` の `clean_architecture`・`feature`・`flux`・`layer_architecture`・`mvvm`・`redux`）。サーバーのサンプル（`packages/server/`）もあります。プロダクトで使うのは1つなので、残りを消します。

構成の説明は `docs/architecture.md` にあります。

## Todo

- [ ] 使う構成を1つ選ぶ（迷ったら、リファレンス実装の `mvvm`）
- [ ] 使わないサンプルアプリを `packages/app/` から消す
- [ ] サーバーのサンプルを使わないなら `packages/server/` を消す
- [ ] 使わない部品を `packages/features/` から消す
- [ ] ルートの `pubspec.yaml` の `workspace:` から、消したパッケージの行を消す
- [ ] `flutter pub get` と `flutter analyze` が通ることを確かめる
- [ ] `README.md` と `docs/architecture.md` を、このプロダクトの内容に書き換える
- [ ] `.github/flow/protected-paths.txt` の `packages/server/*` を、残した構成に合わせて直す

**全部終わったら、この Issue を閉じてください。**
