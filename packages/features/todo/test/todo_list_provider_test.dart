import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sample_client/sample_client.dart';
import 'package:todo/todo.dart';

class _FakeTodoRepository extends TodoRepository {
  _FakeTodoRepository() : super(client: Client('http://localhost:8080/'));

  final deletedIds = <int>[];
  var getTodosCalls = 0;

  @override
  Future<List<Todo>> getTodos() async {
    getTodosCalls++;
    return [Todo(id: 2, title: 'remaining', message: 'm', done: false)];
  }

  @override
  Future<void> deleteTodo({required int id}) async {
    deletedIds.add(id);
  }
}

void main() {
  test('deleteTodo skips todos without id and deletes the others', () async {
    final repository = _FakeTodoRepository();
    final container = ProviderContainer(
      overrides: [todoRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    await container.read(todoListProvider.future);
    final callsBefore = repository.getTodosCalls;
    container.read(todoListProvider.notifier).state = AsyncData([
      TodoItem(
        id: null,
        title: 'no id',
        message: 'm',
        done: false,
        isDeleted: true,
      ),
      TodoItem(
        id: 1,
        title: 'with id',
        message: 'm',
        done: false,
        isDeleted: true,
      ),
    ]);

    await container.read(todoListProvider.notifier).deleteTodo();

    expect(repository.deletedIds, [1]);
    expect(repository.getTodosCalls, callsBefore + 1);
    expect(container.read(todoListProvider).requireValue.map((e) => e.id), [2]);
  });
}
