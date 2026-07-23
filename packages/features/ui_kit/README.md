# ui_kit

`packages/app/*` の各アーキテクチャサンプルから共通で使える、Todoドメインに依存しない汎用UI部品。状態管理ライブラリには依存しない（ローカル状態が必要な場合のみ `flutter_hooks` を使用）。

詳細な運用方針（Widget Previewのルールなど）は [`docs/architecture.md`](../../../docs/architecture.md) を参照。

## Widget一覧

| Widget | 説明 |
|---|---|
| `AppCircleIconButton` | 円形のアイコンボタン |
| `AppTappableCard` | タップ可能なカードの入れ物 |
| `ErrorView` | エラーメッセージ表示 |
| `LoadingView` | ローディング表示 |
| `AppTextField` | ヒントテキスト付きの入力欄 |
| `SectionHeader` | カラーバー付きのセクション見出し |
| `BodyText` | 本文用のテキスト |
| `AppDivider` | 区切り線 |

## 使い方

```dart
import 'package:ui_kit/ui_kit.dart';

AppTappableCard(
  onTap: () {},
  child: const ListTile(title: Text('タイトル')),
);

AppTextField(
  hintText: 'タイトルを記載',
  onChanged: (value) {},
);

ErrorView(message: error.toString());
```

## プレビュー

各Widgetには `@Preview` を付与している。ワークスペースルートで以下を実行すると確認できる。

```
fvm flutter widget-preview start
```
