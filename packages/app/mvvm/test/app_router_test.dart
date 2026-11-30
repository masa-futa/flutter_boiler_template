import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mvvm/screen/todo_detail/todo_detail_screen.dart';
import 'package:mvvm/util/router/app_router.dart';
import 'package:todo/todo.dart';

class _FakeTodoList extends TodoList {
  @override
  Future<List<TodoItem>> build() async => [];
}

Future<void> _open(WidgetTester tester, String location) async {
  final container = ProviderContainer(
    overrides: [todoListProvider.overrideWith(_FakeTodoList.new)],
  );
  addTearDown(container.dispose);
  final router = container.read(routerProvider);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump();

  router.go(location);
  await tester.pumpAndSettle();
}

TodoDetailScreen _detail(WidgetTester tester) =>
    tester.widget<TodoDetailScreen>(find.byType(TodoDetailScreen));

void main() {
  group('todo detail route with missing query parameters', () {
    testWidgets('uses defaults when only isDone is missing', (tester) async {
      await _open(tester, '/todo_detail?title=t&message=m');

      final screen = _detail(tester);
      expect(screen.title, 't');
      expect(screen.message, 'm');
      expect(screen.isDone, false);
    });

    testWidgets('uses defaults when message and isDone are missing', (
      tester,
    ) async {
      await _open(tester, '/todo_detail?title=t');

      final screen = _detail(tester);
      expect(screen.title, 't');
      expect(screen.message, '');
      expect(screen.isDone, false);
    });

    testWidgets('uses defaults when there is no query', (tester) async {
      await _open(tester, '/todo_detail');

      final screen = _detail(tester);
      expect(screen.title, '');
      expect(screen.message, '');
      expect(screen.isDone, false);
    });

    testWidgets('reads isDone=true when given', (tester) async {
      await _open(tester, '/todo_detail?title=t&message=m&isDone=true');

      expect(_detail(tester).isDone, true);
    });
  });
}
