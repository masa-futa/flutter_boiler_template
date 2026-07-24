# todo

Todoドメインに紐づくWidget・データ取得ロジックをまとめたfeatureパッケージ。`packages/features/ui_kit` に依存する。`packages/app/*` は本パッケージの公開Widget/Providerを組み合わせて画面を組み立てる。

詳細な運用方針は [`docs/architecture.md`](../../../docs/architecture.md) を参照。

## Widget一覧

| Widget | 説明 |
|---|---|
| `TodoListTile` | Todo一覧の1行分（タップ・削除選択モード対応） |
| `TodoForm` | タイトル・メッセージ入力フォーム＋送信ボタン |
| `TodoDetailView` | Todo詳細（タイトル・メッセージ・完了有無） |

いずれもRiverpodには依存しない。データはコンストラクタ引数で受け取り、状態管理は呼び出し側（`app`）が担う。

## 公開Provider

| Provider | 説明 |
|---|---|
| `todoRepositoryProvider` | Serverpodクライアント経由でのTodo取得・追加・削除 |
| `todoListProvider` | Todo一覧の取得・削除選択状態の管理（`AsyncNotifier<List<TodoItem>>`） |
| `addTodoProvider` | Todo追加（`family`。`title`/`message`を指定して`ref.invalidate`で実行） |

**Provider層はローカルのServerpodサーバー（`packages/server/sample/sample_server`）への接続を前提とするため、自動テスト対象には含めていない。** モック基盤を整備した際にあらためて追加する。

## 使い方

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo/todo.dart';

// 一覧表示
final todosAsync = ref.watch(todoListProvider);

// 1行分の表示
TodoListTile(
  todo: todo,
  isShowDeleteButton: false,
  onChanged: (isDeleted) {
    ref.read(todoListProvider.notifier).changedTodo(id: todo.id!, isDeleted: isDeleted);
  },
  onTap: () {},
);
```

## プレビュー

各Widgetには `@Preview` を付与している。ワークスペースルートで以下を実行すると確認できる。

```
fvm flutter widget-preview start
```
