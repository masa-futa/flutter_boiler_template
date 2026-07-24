import 'package:flutter_test/flutter_test.dart';
import 'package:todo/todo.dart';

void main() {
  test('isDeleted defaults to false', () {
    final todo = TodoItem(title: 'title', message: 'message', done: false);

    expect(todo.isDeleted, isFalse);
  });

  test('copyWith updates only the given fields', () {
    final todo = TodoItem(
      id: 1,
      title: 'title',
      message: 'message',
      done: false,
    );

    final updated = todo.copyWith(isDeleted: true);

    expect(updated.isDeleted, isTrue);
    expect(updated.id, 1);
    expect(updated.title, 'title');
    expect(updated.message, 'message');
    expect(updated.done, isFalse);
  });
}
