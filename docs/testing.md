# テスト方針

## 結論

- **unit**: Widgetを含まない純粋なロジック（例: freezedモデルの`copyWith`）を`flutter_test`でカバーする
- **widget**: `features/*`の公開Widgetと、`app/*`の画面（Riverpod Providerをoverrideして検証）を`testWidgets`でカバーする
- **e2e**: `patrol`によるシナリオテスト（Issue #7で導入予定）

---

## unit

対象は状態管理・Widgetを含まない、入力→出力が決まるロジックのみ。

- 例: [`packages/features/todo/test/todo_item_test.dart`](../packages/features/todo/test/todo_item_test.dart)（`TodoItem`の`copyWith`）
- Riverpodの Provider 層（`todoRepositoryProvider`のようにネットワーク呼び出しを伴うもの）は、モック基盤が無い現状では対象外とする。対象にする場合は別途モック方針を決めてから着手する

## widget

### `features/*`

各featureパッケージの`test/`にWidgetごとの`testWidgets`を用意する（既存: [`packages/features/ui_kit/test/`](../packages/features/ui_kit/test/), [`packages/features/todo/test/`](../packages/features/todo/test/)）。

### `app/*`

画面はfeaturesのProviderに依存しているため、`ProviderScope.overrides`でfeature側のProviderを差し替えてから`testWidgets`で検証する。実際のネットワーク呼び出しを避けつつ、画面がProviderの状態を正しく描画できているかを確認する。

例（[`packages/app/mvvm/test/widget_test.dart`](../packages/app/mvvm/test/widget_test.dart)）:

```dart
class _FakeTodoList extends TodoList {
  _FakeTodoList(this._todos);
  final List<TodoItem> _todos;

  @override
  Future<List<TodoItem>> build() async => _todos;
}

testWidgets('HomeScreen renders todos from todoListProvider', (tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        todoListProvider.overrideWith(() => _FakeTodoList([...])),
      ],
      child: const MaterialApp(home: HomeScreen()),
    ),
  );
  await tester.pump();

  expect(find.text('title'), findsOneWidget);
});
```

## e2e (patrol)

Issue #7で導入予定。実機/シミュレータ上で、Todo追加 → 一覧反映 → 削除のようなユーザー操作の流れを検証する。導入後、本セクションから`patrol`関連ドキュメントへリンクする。

---

## 既存テストの扱い

- `packages/app/mvvm/test/widget_test.dart`: `flutter create`直後のデフォルトテスト（カウンターアプリ用で、実装済みのTodoアプリと不整合だった）を、上記方針に沿った`HomeScreen`のwidgetテストに置き換え済み（本ドキュメント作成と同じIssueで対応）
- 他5アーキテクチャ（`clean_architecture` / `redux` / `flux` / `layer_architecture` / `feature`）の`test/widget_test.dart`は、まだ`flutter create`直後のデフォルトテストのまま。各アーキテクチャを本実装するIssue（#9）で、実装内容に応じたテストに置き換える
