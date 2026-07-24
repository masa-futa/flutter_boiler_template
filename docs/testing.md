# テスト方針

## 結論

- **unit**: Widgetを含まない純粋なロジック（例: freezedモデルの`copyWith`）を`flutter_test`でカバーする
- **widget**: `features/*`の公開Widgetと、`app/*`の画面（Riverpod Providerをoverrideして検証）を`testWidgets`でカバーする
- **e2e**: `patrol`によるシナリオテスト（Issue #7で導入予定）。ネイティブOS操作まで自動化できる点・Dartのまま書ける点・`patrol_mcp`でAIエージェントから対話的にテストを実行できる点を評価して採用した

全部をE2Eで担保しようとすると実行が遅く壊れやすいテストになるため、`unit > widget > e2e`の順に比率を大きくする「テストピラミッド」を意識する。6アーキテクチャを比較するボイラーテンプレートという性質上、各層で「壊れていないこと」を機械的に検証できる状態を保つこと自体が、テンプレートとしての信頼性・ポートフォリオとしての説得力に直結する。

---

## unit

| | 内容 |
|---|---|
| 目的 | ロジックの正しさを、実行が速く壊れにくい形で保証する |
| 求めること | 新しいfreezedモデル・純粋関数を追加したら、その振る舞い（`copyWith`・変換ロジックなど）を最低限カバーする |
| 達成できること | リファクタ時の壊れを1秒未満のフィードバックで検知できる。Widget/ネットワークに依存しないため、テストコード自体の保守コストが低い |
| 対象外 | Riverpod Provider層（`todoRepositoryProvider`など、ネットワーク呼び出しを伴うもの）。モック基盤が無い現状ではコストに見合わないため対象外とし、モック方針（`mocktail`等の導入）を決めてから改めて着手する |
| 例 | [`packages/features/todo/test/todo_item_test.dart`](../packages/features/todo/test/todo_item_test.dart)（`TodoItem`の`copyWith`） |

## widget

| | 内容 |
|---|---|
| 目的 | Widget単体・画面単位の「見た目」と「Providerとの繋ぎこみ」が壊れていないことを保証する |
| 求めること | `features/*`の公開Widgetは追加時に必ず`testWidgets`を1本以上用意する（レンダリング確認＋コールバックがあればインタラクション確認）。`app/*`の画面は、feature側のProviderを`ProviderScope.overrides`で差し替えて検証する |
| 達成できること | 実際のネットワーク呼び出しを避けつつ、「Providerがこの状態のとき画面はこう表示される」という契約を高速に検証できる。UIリグレッション（表示崩れ・コールバック未接続など）を早期に検知できる |
| 配置 | `features/*`は各パッケージの`test/`、`app/*`は各パッケージの`test/widget_test.dart`（または画面ごとにファイルを分割してもよい） |
| 例（features） | [`packages/features/ui_kit/test/`](../packages/features/ui_kit/test/), [`packages/features/todo/test/`](../packages/features/todo/test/) |
| 例（app、Provider override） | [`packages/app/mvvm/test/widget_test.dart`](../packages/app/mvvm/test/widget_test.dart) |

Provider overrideの例:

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

### なぜPatrolを採用したか

| 観点 | 内容 |
|---|---|
| Flutter公式`integration_test`との違い | `integration_test`はFlutterのWidgetツリー内でしか操作できず、権限ダイアログ・通知・システム設定などネイティブUIには関与できない。Patrolは`integration_test`を拡張し、Android(UIAutomator)/iOS(XCUITest)によるネイティブ自動化層を追加することで、これらのネイティブUI操作も自動化できる |
| 今回のTodoアプリへの当てはめ | 現状のTodoアプリ自体はカメラ権限などネイティブ操作を必要としないが、テンプレートとして「本格的なアプリでも通用するE2E基盤」を示す方が、他5アーキテクチャへの展開（#9）やポートフォリオとしての価値が高い |
| 開発言語 | Dartのまま書ける（Appium等、別言語・別ツールチェーンを持ち込む必要がない） |
| プラットフォーム | Android/iOSのネイティブ自動化に対応（本プロジェクトが対応プラットフォームをiOS/Androidに絞ったことと一致） |
| メンテナンス状況 | LeanCode社が開発・活発にメンテナンスしており、2026年時点でもFlutterネイティブE2Eツールの中で最も成熟した選択肢と評価されている |
| 開発体験 | `patrol develop`によるHot Restartでの反復開発、カスタムFinder（`$(Text('...'))`）による簡潔な記述、DevTools拡張によるネイティブView検査に対応 |

### patrol MCPの利便性

`patrol_mcp`は`patrol develop`をMCPサーバーとして公開するパッケージで、Claude CodeのようなAIエージェントから対話的にPatrolテストを実行・デバッグできるようにする（Issue #8で導入予定）。

- **実行・再実行**: `run`/`status`/`quit`ツールで、AIがテストを実行し結果を読み取り、失敗したら修正して再実行するというループを人手を介さず回せる
- **Hot Restartセッションの維持**: `patrol develop`のセッションを維持したまま反復できるため、毎回フルビルドし直す必要がない
- **視覚的デバッグ**: `screenshot`/`native-tree`ツールで、実行中の画面・ネイティブUIツリーをAIが直接参照できる（Flutter/ネイティブどちらの階層で問題が起きているか切り分けやすい）
- テストの作成・デバッグを人手を介さず高速に回せることに加えて、「AIを活用した開発ワークフローを実践している」こと自体もポートフォリオとしての価値になる

### 求めること・達成できること

| | 内容 |
|---|---|
| 求めること | 主要なユーザーフロー（Todo追加 → 一覧反映 → 削除）を最低1本、実機/シミュレータ上で検証する |
| 達成できること | unit/widgetでは検知できない「実際の画面遷移・実機での操作を通したE2Eの繋ぎこみ」の壊れを検知できる |
| スコープ外 | CIでの自動実行（Issue #10）。まずはローカルでの実行を安定させてから着手する |

導入後、本セクションから`patrol`関連の詳細ドキュメントへリンクする。

---

## 既存テストの扱い

- `packages/app/mvvm/test/widget_test.dart`: `flutter create`直後のデフォルトテスト（カウンターアプリ用で、実装済みのTodoアプリと不整合だった）を、上記方針に沿った`HomeScreen`のwidgetテストに置き換え済み（本ドキュメント作成と同じIssueで対応）
- 他5アーキテクチャ（`clean_architecture` / `redux` / `flux` / `layer_architecture` / `feature`）の`test/widget_test.dart`は、まだ`flutter create`直後のデフォルトテストのまま。各アーキテクチャを本実装するIssue（#9）で、実装内容に応じたテストに置き換える
