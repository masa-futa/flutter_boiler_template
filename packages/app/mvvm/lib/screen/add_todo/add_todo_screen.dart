import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:todo/todo.dart';

class AddTodoScreen extends HookConsumerWidget {
  const AddTodoScreen({super.key});

  static String path = 'add_todo';
  static String name = 'add_todo';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titleText = useState('');
    final messageText = useState('');
    final addTodoState = ref.watch(
      addTodoProvider(title: titleText.value, message: messageText.value),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('追加'),
      ),
      body: TodoForm(
        onTitleChanged: (value) {
          titleText.value = value;
        },
        onMessageChanged: (value) {
          messageText.value = value;
        },
        hasError: addTodoState.hasError,
        onSubmit: () {
          ref.invalidate(
            addTodoProvider(title: titleText.value, message: messageText.value),
          );
        },
      ),
    );
  }
}
