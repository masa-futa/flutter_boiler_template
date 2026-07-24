import 'package:flutter/material.dart';
import 'package:todo/todo.dart';

class TodoDetailScreen extends StatelessWidget {
  const TodoDetailScreen({
    super.key,
    required this.title,
    required this.message,
    required this.isDone,
  });

  static String path = 'todo_detail';
  static String name = 'todo_detail';

  final String title;
  final String message;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: TodoDetailView(title: title, message: message, isDone: isDone),
    );
  }
}
