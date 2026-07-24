# アーキテクチャ方針

## 結論

`flutter_boiler_template` は以下の3軸で構成する。

- **`packages/app/*`** = アーキテクチャ別のサンプルアプリ（clean_architecture / mvvm / redux / flux / layer_architecture / feature）
- **`packages/features/*`** = アーキテクチャに依存しない再利用可能な部品ライブラリ
- **`packages/shared/*`** = 状態管理・ロジックを持たない、依存の少ない共有定数・ユーティリティ

`app` は「型」を示すためのショーケース、`features` は複数の `app` から使い回せる資産、`shared` は `features` 同士・`app` 同士でも重複させたくない生の値（文字列定数など）を1箇所にまとめる場所。features を育てるほど、新しいアーキテクチャサンプルを追加するコストが下がる、という関係にする。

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

  shared/                     # 状態管理・ロジックを持たない共有定数・ユーティリティ
    constants/                 # 例: Widget Previewのgroup名(PreviewGroup)

  server/
    sample/
      sample_client/
      sample_server/
```

> **Note:** `packages/server/sample/sample_flutter` と直下の `example/` は melos / pub workspace の管理対象外（`sample_flutter` は独立パッケージ、`example/` は `pubspec.yaml` すら存在せずDartパッケージとして機能していない残骸）。触る場合は別途扱いを相談する。

---

# 責務分離

| | `packages/app/*` | `packages/features/*` | `packages/shared/*` |
|---|---|---|---|
| 役割 | 特定アーキテクチャの「型」を示すショーケース | アーキテクチャに依存しない部品・機能の提供 | features/app 間で重複させたくない定数・ユーティリティの提供 |
| やってよいこと | 状態管理の実装（Riverpod/Redux/Bloc等、アーキテクチャ固有のもの）、画面の組み立て、featuresの呼び出し | 見た目の実装、featureに閉じたロジック・状態管理、他のfeaturesへの依存 | サードパーティ依存のない定数・純粋関数の提供 |
| やってはいけないこと | featuresに置くべき汎用UI・ドメインWidgetの再実装 | 特定の`app`や特定アーキテクチャへの依存、`app`の呼び出し | 状態管理・ロジックの実装、`features`/`app`への依存 |

---

# 依存ルール

```
packages/app/*       ──depends on──>  packages/features/*, packages/shared/*
packages/features/*  ──depends on──>  packages/features/*  (相互依存OK), packages/shared/*
packages/shared/*     ──depends on──>  (何にも依存しない)
```

- `app` → `features` → `shared` の一方向のみ。逆方向の依存は禁止
- `features` 同士の依存は許可（例: `todo` が `ui_kit` や `theme` に依存する）
- `shared` は他のどの層にも依存しない（依存すると循環や責務の逆転が起きるため）
- `app` 側に残るのは「アーキテクチャ固有の状態管理・画面遷移・featuresの組み立て」のみ

## features内の状態管理方針

feature は「Widgetだけ」に閉じた存在ではなく、必要であればロジックも持ってよい。ただし公開範囲には差をつける。

| 種類 | 方針 |
|---|---|
| 見た目に閉じた部品（ボタン・カード・エラー表示など） | `flutter_hooks` のみで完結させる。状態管理ライブラリ（Riverpodなど）には依存させない |
| ロジックを内包する部品（一覧取得・削除など） | feature内部でRiverpodを使ってよい。ただし Provider は feature 内に閉じ、`app` 側には公開Widget/公開Providerだけを見せる |

## 実装規約

- Flexレイアウト（`Row`/`Column`）内の余白は `SizedBox` ではなく [`gap`](https://pub.dev/packages/gap) パッケージの `Gap` を使う（例: `const Gap(8)`）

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

# 新しい `shared` パッケージを追加する手順

`shared` は「features/app間で重複させたくない値・ロジックゼロの純粋な定数」専用（状態管理・Widgetは置かない。それらは `features` へ）。手順は `features` パッケージの追加手順と同様（バレルファイル・`test/`・`README.md`・`workspace:` への追記）だが、以下の点が異なる:

- 他パッケージへの依存は持たせない（`flutter: sdk: flutter` のみは可）
- 既存に近い定数がないか必ず確認し、無ければ `packages/shared/constants` のような既存パッケージにファイルを追加する形を優先する（新規パッケージを都度作らない）

# 新しいアーキテクチャサンプルを `packages/app` に追加する手順

1. `flutter create --platforms=ios,android packages/app/<name>` のように、**対応プラットフォームをiOS/Androidのみに絞って**作成する（本プロジェクトで実際に使うのはiOS/Androidのみのため。後から絞る場合は不要な `linux/` `macos/` `web/` `windows/` ディレクトリと、`.metadata` の `migration.platforms` 内の対応エントリを削除する）
2. 対象アーキテクチャの作法でTodoアプリ相当を実装する（状態管理の実装方法はアーキテクチャごとに異なってよい）
3. `features/ui_kit` `features/todo` など、既存featuresへの依存を追加し、UI部品を再実装しない
4. ルート `pubspec.yaml` の `workspace:` に追記する（features追加時と同様）
5. `pubspec.yaml` の `environment.sdk` / `resolution: workspace` を既存の `app/*` パッケージに揃える
6. デフォルトの `test/widget_test.dart` を、実装内容に対応する意味のあるテストに置き換える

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
    // features/todo 実装時のイメージ。実装前に PreviewGroup.todo を追加すること
    @Preview(name: 'TodoTile - 未完了', group: PreviewGroup.todo)
    Widget todoTilePreview() => TodoTile(todo: sampleTodo);
    ```
- ファイル配置: プレビュー関数はWidget本体のファイルに追記するのではなく、`lib/src/<widget>/` 配下に `<widget_name>_preview.dart` として隣接配置する（本体コードとプレビュー専用コードを分離し、本体ファイルの見通しを保つ）
- `group` パラメータは生文字列を書かず、`packages/shared/constants` の [`PreviewGroup`](../packages/shared/constants/lib/src/preview_group.dart) を使う（例: `group: PreviewGroup.uiKit`）
  - 生文字列だとパッケージ間でのタイポ・重複に気付けない（例: `'ui_kit'` と `'uiKit'` が別グループとして扱われてしまう）ため、必ず `PreviewGroup` に定数を追加してから使う
  - 新しい features パッケージにプレビューを追加する場合は、`PreviewGroup` に対応する定数を1つ追加し、`values` リストにも追加する（`packages/shared/constants/test/preview_group_test.dart` が重複を検知する）
- 制約
  - `dart:io` / `dart:ffi` ・ネイティブプラグインに依存する実装はプレビュー不可（そもそも `features/ui_kit` は状態管理ライブラリにも依存させない方針なので、通常は抵触しない）
  - コールバック引数は public かつ constant にする
  - サイズが不定なWidgetは `size` パラメータで明示的に制約する

---

# テスト方針・patrol関連ドキュメント

unit/widget/e2eの役割分担は [`docs/testing.md`](testing.md) を参照。patrol（#7）・patrol_mcp（#8）導入後、本セクションから追加のドキュメントへリンクする。

---

# 参照ドキュメント

- [Dart Pub workspaces](https://dart.dev/tools/pub/workspaces)
- [Melos migrations guide](https://melos.invertase.dev/guides/migrations)
- [Flutter Widget Previewer](https://docs.flutter.dev/tools/widget-previewer)
- [Patrol](https://patrol.leancode.co/)
- [Patrol MCP](https://patrol.leancode.co/documentation/other/patrol-mcp)
