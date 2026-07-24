import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

class TodoDetailView extends StatelessWidget {
  const TodoDetailView({
    super.key,
    required this.title,
    required this.message,
    required this.isDone,
  });

  final String title;
  final String message;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(text: 'タイトル'),
          const SizedBox(height: 8),
          BodyText(text: title),
          const AppDivider(),
          const SizedBox(height: 16),
          const SectionHeader(text: 'メッセージ'),
          const SizedBox(height: 8),
          BodyText(text: message),
          const AppDivider(),
          const SizedBox(height: 16),
          const SectionHeader(text: '完了有無'),
          const SizedBox(height: 8),
          BodyText(text: isDone ? '完了' : '未完了'),
        ],
      ),
    );
  }
}
