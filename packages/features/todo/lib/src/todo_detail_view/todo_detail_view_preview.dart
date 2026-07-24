import 'package:constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:todo/src/todo_detail_view/todo_detail_view.dart';

@Preview(name: 'TodoDetailView', group: PreviewGroup.todo)
Widget todoDetailViewPreview() {
  return const TodoDetailView(
    title: 'サンプルタイトル',
    message: 'サンプルメッセージ',
    isDone: false,
  );
}
