# 初期セットアップの Issue

このフォルダの Markdown は、テンプレートから作ったリポジトリで、**最初の1回だけ Issue になります**（[.github/workflows/initialization.yaml](../workflows/initialization.yaml)）。Issue になった後、このフォルダは自動で消えます。

テンプレートを取り込むと、ファイルは全部そのまま写ります。リポジトリごとに手で決める・設定するものは、ファイルでは配れないので、Issue として配ります。

## 書き方

先頭に、題名とラベルを書きます。ラベルは「,」区切りで1行です。

```markdown
---
title: "[初期セットアップ] ..."
labels: initialization, required
---

本文
```

- `required`：必ず行うもの
- `optional`：任意のもの

この `README.md` は Issue になりません。
