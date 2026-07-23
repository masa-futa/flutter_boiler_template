# アーキテクチャ方針

## 結論

`flutter_boiler_template` は以下の2軸で構成する。

- **`packages/app/*`** = アーキテクチャ別のサンプルアプリ（clean_architecture / mvvm / redux / flux / layer_architecture / feature）
- **`packages/features/*`** = アーキテクチャに依存しない再利用可能な部品ライブラリ

`app` は「型」を示すためのショーケース、`features` は複数の `app` から使い回せる資産。features を育てるほど、新しいアーキテクチャサンプルを追加するコストが下がる、という関係にする。

## なぜこの構成か

- 1つのアプリだけで複数アーキテクチャを比較できるようにしたい → `app` をアーキテクチャ単位で分割
- 同じ画面（Todo機能など）を6つのアーキテクチャで毎回ゼロから実装すると、UI部品の実装がアーキテクチャごとにブレて比較にならない → 見た目とドメインWidgetは `features` に切り出して共通化する
- 転職活動でのポートフォリオとしても、拡張しやすい構成であること自体に価値がある

---

# ディレクトリ構造

```
packages/
  app/                        # アーキテクチャ別サンプル
    mvvm/                     # リファレンス実装(features参照構成の完成形)
    clean_architecture/
    redux/
    flux/
    layer_architecture/
    feature/

  features/                   # 再利用可能な部品・機能ライブラリ
    # インフラ系(既存)
    theme/
    logger/
    isar/
    environment/
    device_info/
    local_preferences/
    package_info/
    slang/
    flutter_gen/
    custom_lint/
    # UI/ドメイン系(新設・拡張していく対象)
    ui_kit/                   # 汎用Widget(ボタン・カード・エラー表示など)
    todo/                     # Todoドメイン単位のWidget・ロジック

  server/
    sample/
      sample_client/
      sample_server/
```

> **Note:** `packages/server/sample/sample_flutter` と直下の `example/` は melos / pub workspace の管理対象外（`sample_flutter` は独立パッケージ、`example/` は `pubspec.yaml` すら存在せずDartパッケージとして機能していない残骸）。触る場合は別途扱いを相談する。

---

# 責務分離

| | `packages/app/*` | `packages/features/*` |
|---|---|---|
| 役割 | 特定アーキテクチャの「型」を示すショーケース | アーキテクチャに依存しない部品・機能の提供 |
| やってよいこと | 状態管理の実装（Riverpod/Redux/Bloc等、アーキテクチャ固有のもの）、画面の組み立て、featuresの呼び出し | 見た目の実装、featureに閉じたロジック・状態管理、他のfeaturesへの依存 |
| やってはいけないこと | featuresに置くべき汎用UI・ドメインWidgetの再実装 | 特定の`app`や特定アーキテクチャへの依存、`app`の呼び出し |

---

# 依存ルール

```
packages/app/*  ──depends on──>  packages/features/*
packages/features/*  ──depends on──>  packages/features/*  (相互依存OK)
packages/features/*  ──depends on──>  packages/app/*        禁止
```

- `app` → `features` の一方向のみ。逆方向の依存は禁止
- `features` 同士の依存は許可（例: `todo` が `ui_kit` や `theme` に依存する）
- `app` 側に残るのは「アーキテクチャ固有の状態管理・画面遷移・featuresの組み立て」のみ

## features内の状態管理方針

feature は「Widgetだけ」に閉じた存在ではなく、必要であればロジックも持ってよい。ただし公開範囲には差をつける。

| 種類 | 方針 |
|---|---|
| 見た目に閉じた部品（ボタン・カード・エラー表示など） | `flutter_hooks` のみで完結させる。状態管理ライブラリ（Riverpodなど）には依存させない |
| ロジックを内包する部品（一覧取得・削除など） | feature内部でRiverpodを使ってよい。ただし Provider は feature 内に閉じ、`app` 側には公開Widget/公開Providerだけを見せる |

---

# 新しい `features` パッケージを追加する手順

1. `packages/features/<name>/` を作成し、以下を用意する
   - `lib/<name>.dart`（バレルファイル。外部に公開するものだけをexportする）
   - `lib/src/...`（実装本体）
   - `test/`
   - `README.md`（部品一覧・公開Provider・使い方）
   - `pubspec.yaml`（`environment.sdk: '>=3.9.0 <4.0.0'`、`resolution: workspace` を含める。既存パッケージからコピーするのが早い）
2. **ルート `pubspec.yaml` の `workspace:` フィールドに新パッケージのパスを追記する**
   pub workspace は glob 非対応のため、ここへの追記を忘れると `flutter pub get` の対象に含まれない
3. 命名規則
   - 汎用UI部品パッケージ: 用途ベースの名前（例: `ui_kit`）
   - ドメイン単位パッケージ: ドメイン名そのもの（例: `todo`）
4. ルートで `fvm flutter pub get` → `fvm dart run melos bootstrap` を実行して解決できることを確認する
5. 見た目に閉じるか・ロジックを持つかで「features内の状態管理方針」に沿って実装する

# 新しいアーキテクチャサンプルを `packages/app` に追加する手順

1. `packages/app/<name>/` に対象アーキテクチャの作法でTodoアプリ相当を実装する（状態管理の実装方法はアーキテクチャごとに異なってよい）
2. `features/ui_kit` `features/todo` など、既存featuresへの依存を追加し、UI部品を再実装しない
3. ルート `pubspec.yaml` の `workspace:` に追記する（features追加時と同様）
4. `pubspec.yaml` の `environment.sdk` / `resolution: workspace` を既存の `app/*` パッケージに揃える
5. デフォルトの `test/widget_test.dart` を、実装内容に対応する意味のあるテストに置き換える

---

# Widget Preview 運用ルール

Flutter標準の Widget Previewer（`@Preview`アノテーション、Flutter 3.35+でstable channel導入・現在もexperimental）を使い、アプリ全体を起動せずにChrome上でWidget単体の見た目を確認できるようにする。`packages/features/*` の公開Widgetが主な対象。

## 起動方法

```
fvm flutter widget-preview start
```

ワークスペースルートで実行する。pub workspace（#1で移行済み）のおかげで、`packages/app/*` と `packages/features/*` を横断して1つのプレビュー環境に表示できる（Widget Previewerはmonorepo全体ではなく「単一のpub workspace」単位で対応するため、pub workspace化していることが前提）。

> **既知の制約: リポジトリパスは英数字のみにすること。**
> `flutter widget-preview start` / `flutter analyze` は内部でLSPベースのanalysis serverを使う。リポジトリのパスに日本語などの非ASCII文字（例: `00_開発`のようなディレクトリ名）が含まれていると、LSP通信の`Content-Length`計算が壊れて `FormatException: Unexpected end of input` でクラッシュする（Flutter/Dart SDK側の既知の類の不具合と見られる。`dart analyze`はLSPを使わないため影響を受けない）。リポジトリは英数字のみのパスにcloneして使うこと。

## 何にプレビューを付けるか

- `packages/features/*` の**公開Widget**（バレルファイルからexportされているもの）を優先的に対象にする
- `packages/app/*` 側（画面全体・状態管理を伴う実装）には基本的に付けない

## 書き方のルール

- `@Preview` が付けられるのは「トップレベル関数／staticメソッド／必須引数なしのpublic Widgetコンストラクタ」のみ
  - 必須引数を持つWidget（例: `todo`一覧行のようにデータを要求するもの）は、直接アノテーションできないため、**サンプルデータを渡すトップレベルのラッパー関数**を用意し、そちらに `@Preview` を付ける
    ```dart
    @Preview(name: 'TodoTile - 未完了')
    Widget todoTilePreview() => TodoTile(todo: sampleTodo);
    ```
- ファイル配置: プレビュー関数はWidget本体のファイルに追記するのではなく、`lib/src/<widget>/` 配下に `<widget_name>_preview.dart` として隣接配置する（本体コードとプレビュー専用コードを分離し、本体ファイルの見通しを保つ）
- `group` パラメータでfeatureパッケージ単位（例: `group: 'ui_kit'`, `group: 'todo'`）にグルーピングする
- 制約
  - `dart:io` / `dart:ffi` ・ネイティブプラグインに依存する実装はプレビュー不可（そもそも `features/ui_kit` は状態管理ライブラリにも依存させない方針なので、通常は抵触しない）
  - コールバック引数は public かつ constant にする
  - サイズが不定なWidgetは `size` パラメータで明示的に制約する

---

# テスト方針・patrol関連ドキュメント

準備中。Issue #6（テスト方針）・#7（patrol導入）・#8（patrol_mcp導入）完了後に、このセクションから各ドキュメントへリンクする。

---

# 参照ドキュメント

- [Dart Pub workspaces](https://dart.dev/tools/pub/workspaces)
- [Melos migrations guide](https://melos.invertase.dev/guides/migrations)
- [Flutter Widget Previewer](https://docs.flutter.dev/tools/widget-previewer)
- [Patrol](https://patrol.leancode.co/)
- [Patrol MCP](https://patrol.leancode.co/documentation/other/patrol-mcp)
