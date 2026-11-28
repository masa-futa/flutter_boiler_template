---
title: "[初期セットアップ] AI（Claude）が動くように設定する"
labels: initialization, required
---

## 概要

このリポジトリでは、不具合のトリアージ・修正・PR のレビューを、GitHub Actions の中で Claude が行います（流れは `docs/bug-flow.md`）。動かすには、リポジトリごとに次の設定が要ります。

## Todo

- [ ] **認証情報を登録する**：Settings → Secrets and variables → Actions に、次のどちらか1つを登録する
  - `CLAUDE_CODE_OAUTH_TOKEN`（Claude のサブスクリプションを使う。手元で `claude setup-token` を実行して作る）
  - `ANTHROPIC_API_KEY`（API の従量課金を使う）
- [ ] **Actions に PR の作成を許す**：Settings → Actions → General → Workflow permissions で「Allow GitHub Actions to create and approve pull requests」にチェックを入れる
- [ ] **ラベルを確かめる**：Issues → Labels に `triage`・`ai-ready` などがあること（なければ Actions の「Labels」を手で実行する）
- [ ] **動きを確かめる**：試しの不具合を「不具合の報告」のテンプレートで起票し、トリアージのコメントとラベルが付くこと

## 知っておくこと

- AI が動くジョブには、読む権限しか渡していません。コメント・ラベル・コミット・PR の作成は、決まった手順のジョブが行います。
- 自動で始まるのは、リポジトリの関係者（OWNER・MEMBER・COLLABORATOR）が書いた Issue とコメントだけです（外からの入力で AI を動かさないため）。外の人の報告は、メンバーが内容を確かめてから、Actions の「Bug Triage」を Issue の番号を入れて実行してください。

**全部終わったら、この Issue を閉じてください。**
