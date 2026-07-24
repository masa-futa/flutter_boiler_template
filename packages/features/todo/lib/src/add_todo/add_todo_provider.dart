import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:todo/src/todo_repository/todo_repository.dart';

part 'add_todo_provider.g.dart';

@riverpod
class AddTodo extends _$AddTodo {
  AddTodo();

  @override
  Future<void> build({
    required String title,
    required String message,
  }) async {
    if (state.hasValue) {
      final isSuccess = await _addTodo(
        title: title,
        message: message,
      );
      if (!isSuccess) {
        throw Exception();
      }
    }
  }

  Future<bool> _addTodo({
    required String title,
    required String message,
  }) async {
    return await ref.read(todoRepositoryProvider).addTodo(
          title: title,
          message: message,
          isDone: false,
        );
  }
}
