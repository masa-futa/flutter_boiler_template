# モデリングの決まり

アプリが扱う「もの」（Todo、ユーザー、注文など）を、コードでどう表すかの決まり。パッケージの分け方は [architecture.md](architecture.md) にある。

この文書は既定の内容で、プロダクトに合わせて調整する（初期セットアップの Issue「開発の決まりを調整する」）。

## 置き場所

モデルは、そのドメインの `features` パッケージに置く。

```
packages/features/<ドメイン>/
  lib/
    <ドメイン>.dart          # 外に見せるものだけを export する
    src/
      <モデル名>/<モデル名>.dart
  test/
    <モデル名>_test.dart
```

- **モデルは、画面にも、通信や保存の手段にも頼らない**。Widget・Riverpod・HTTP・DB の型を import しない
- **`app/*` にモデルを置かない**。`app` は構成ごとの見本なので、置くと構成の数だけ同じモデルができる
- **API や DB の形と、モデルの形を分ける**。外から来たデータは、リポジトリでモデルに変えてから渡す。API の項目名が変わっても、直すのはリポジトリだけで済む

例：[`TodoItem`](../packages/features/todo/lib/src/todo_item/todo_item.dart)（`packages/features/todo`）

## 変えられない形にする

モデルは、作った後に中身を変えられない形にする。変えたいときは、新しいものを作る。

- 普通のモデルは [`freezed`](https://pub.dev/packages/freezed) で書く（`copyWith` と等しさの比べ方が付く）
- 値を1つ包むだけなら [extension type](https://dart.dev/language/extension-types) でもよい

```dart
@freezed
class TodoItem with _$TodoItem {
  factory TodoItem({
    int? id,
    required String title,
    required bool done,
  }) = _TodoItem;
}

final finished = todo.copyWith(done: true); // 元の todo は変わらない
```

どこかで書き換えられる心配がなくなり、状態の変化を「前の値と後の値」として追える。

## 値と、同じものかを見分けるもの

| | 見分け方 | 例 |
|---|---|---|
| **値**（値オブジェクト） | 中身が同じなら同じ | メールアドレス、金額、期間、版 |
| **エンティティ** | ID が同じなら同じ。中身が変わっても同じもの | Todo、ユーザー、注文 |

- **意味のある値は、`String` や `int` のまま持ち回らず、型にする**。決まり（文字数、書式、範囲）を型の中に置けば、確かめる場所が1つになる
- **ID も型にする**（`TodoId`・`UserId`）。別の種類の ID を取り違えると、コンパイルで分かる

```dart
extension type const TodoId(int value) {}

extension type const TodoTitle._(String value) {
  factory TodoTitle(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed.length > 100) {
      throw ArgumentError.value(value, 'value', '題名は 1〜100 文字');
    }
    return TodoTitle._(trimmed);
  }
}
```

## 状態は sealed で表す

「どれか1つ」の状態は、フラグの組み合わせではなく `sealed class`（または freezed の union）で表す。

```dart
// よくない：isLoading と hasError が両方 true になれる
class TodoListState {
  final bool isLoading;
  final bool hasError;
  final List<TodoItem> todos;
}

// よい：ありえない組み合わせを作れない
sealed class TodoListState {}
class TodoListLoading extends TodoListState {}
class TodoListLoaded extends TodoListState {
  TodoListLoaded(this.todos);
  final List<TodoItem> todos;
}
class TodoListFailed extends TodoListState {
  TodoListFailed(this.message);
  final String message;
}
```

`switch` で分けると、状態を足したときに、対応していない場所がコンパイルで分かる。

## 決まりは、モデルの中に置く

そのモデルだけで決まる判断は、モデルのメソッドにする。画面や ViewModel に書かない。

```dart
@freezed
class TodoItem with _$TodoItem {
  const TodoItem._();
  factory TodoItem({ ... }) = _TodoItem;

  /// 期限を過ぎていて、終わっていない
  bool isOverdue(DateTime now) => !done && dueAt != null && dueAt!.isBefore(now);
}
```

- **モデルの中に置く**：そのモデルの値だけで決まること（期限切れか、編集できるか、合計はいくらか）
- **モデルの外に置く**：複数のモデルにまたがること、通信や保存が要ること。これは `features` のリポジトリやプロバイダーに置く
- **今の時刻や乱数は、引数でもらう**。モデルの中で `DateTime.now()` を呼ぶと、テストで結果が決まらない

## テスト

モデルの決まりは、unit テストで確かめる（[testing.md](testing.md)）。画面を通さずに確かめられるので、速く、壊れにくい。

- 値の型：受け付ける値と、はじく値（境目の値を入れる）
- モデルのメソッド：決まりごとに1つ以上
- sealed の状態：状態の移り変わり

## 今あるコードとの違い

今の `TodoItem` は、`id` が `int?`、`title` が `String` で、上の決まり（ID と値を型にする）にまだ合っていない。サンプルは今のままにしてあり、新しく書くモデルからこの決まりを使う。

## プロダクトで足すこと

主なモデル（何がエンティティで、何が値か、どうつながるか）が決まったら、この文書に足す。図は mermaid のクラス図で書く。大きくなったら、ドメインごとにファイルを分ける。
