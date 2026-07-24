import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:todo/src/todo_item/todo_item.dart';
import 'package:todo/src/todo_repository/todo_repository.dart';

part 'todo_list_provider.g.dart';

@riverpod
class TodoList extends _$TodoList {
  TodoList();

  @override
  Future<List<TodoItem>> build() async {
    return getTodos();
  }

  Future<List<TodoItem>> getTodos() async {
    final todos = await ref.read(todoRepositoryProvider).getTodos();
    return Future.wait(
      todos
          .map(
            (e) async => TodoItem(
              id: e.id,
              title: e.title,
              message: e.message,
              done: e.done,
            ),
          )
          .toList(),
    );
  }

  void changedTodo({required int id, required bool isDeleted}) {
    final todos = state.requireValue.map(
      (e) {
        if (e.id == id) {
          return e.copyWith(isDeleted: isDeleted);
        }
        return e;
      },
    ).toList();
    state = AsyncData(todos);
  }

  Future<void> deleteTodo() async {
    await Future.wait(
      state.requireValue.map(
        (e) async {
          if (e.isDeleted) {
            await ref.read(todoRepositoryProvider).deleteTodo(id: e.id!);
          }
        },
      ),
    );
    final todos = await getTodos();
    state = AsyncData(todos);
  }
}
