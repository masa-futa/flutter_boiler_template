# constants

`packages/app/*` ・ `packages/features/*` から共有される、サードパーティ依存を持たないコンパイル時定数を置く場所。最初の用途は Widget Preview の `group` 名（[`PreviewGroup`](lib/src/preview_group.dart)）。

`features/*` とは性質が異なる（状態管理やロジックを持たず、定数のみ）ため `packages/shared/` に配置している。詳細は [`docs/architecture.md`](../../../docs/architecture.md) を参照。

## PreviewGroup

`@Preview(group: ...)` に生文字列を書くと、パッケージ間でのタイポ・重複に気付けない。`PreviewGroup` の定数を使うことで、コンパイル時に検出できるようにする。

```dart
import 'package:constants/constants.dart';
import 'package:flutter/widget_previews.dart';

@Preview(name: 'AppButton', group: PreviewGroup.uiKit)
Widget appButtonPreview() => ...;
```

新しい features パッケージにプレビューを追加する場合は、`PreviewGroup` に対応する定数を1つ追加すること（`values` リストにも追加し、`test/preview_group_test.dart` の重複チェックに乗せる）。
