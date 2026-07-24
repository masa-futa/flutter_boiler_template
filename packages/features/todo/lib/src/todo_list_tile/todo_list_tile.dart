import 'package:flutter/material.dart';
import 'package:todo/src/todo_item/todo_item.dart';
import 'package:ui_kit/ui_kit.dart';

class TodoListTile extends StatelessWidget {
  const TodoListTile({
    super.key,
    required this.todo,
    required this.isShowDeleteButton,
    required this.onChanged,
    required this.onTap,
  });

  final TodoItem todo;
  final bool isShowDeleteButton;
  final ValueChanged<bool> onChanged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppTappableCard(
      onTap: onTap,
      child: ListTile(
        title: Text(todo.title),
        subtitle: Text(todo.message),
        trailing: todo.done ? const Icon(Icons.done) : null,
        leading: isShowDeleteButton
            ? Checkbox(
                value: todo.isDeleted,
                onChanged: (value) => onChanged(value ?? todo.isDeleted),
              )
            : null,
      ),
    );
  }
}
