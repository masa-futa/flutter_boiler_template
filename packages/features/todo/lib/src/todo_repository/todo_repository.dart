import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sample_client/sample_client.dart';

part 'todo_repository.g.dart';

@Riverpod(keepAlive: true)
Client client(ClientRef ref) => Client('http://localhost:8080/');

@Riverpod(keepAlive: true)
TodoRepository todoRepository(TodoRepositoryRef ref) =>
    TodoRepository(client: ref.read(clientProvider));

class TodoRepository {
  TodoRepository({required this.client});

  final Client client;

  Future<List<Todo>> getTodos() async {
    return client.todo.getTodos();
  }

  Future<bool> addTodo({
    required String title,
    required String message,
    required bool isDone,
  }) async {
    try {
      await client.todo.add(
        Todo(title: title, message: message, done: isDone),
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> deleteTodo({
    required int id,
  }) async {
    await client.todo.delete(id);
  }
}
