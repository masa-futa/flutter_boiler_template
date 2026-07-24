import 'package:constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:todo/src/todo_form/todo_form.dart';

@Preview(name: 'TodoForm', group: PreviewGroup.todo)
Widget todoFormPreview() {
  return TodoForm(
    onTitleChanged: (value) {},
    onMessageChanged: (value) {},
    hasError: false,
    onSubmit: () {},
  );
}

@Preview(name: 'TodoForm - エラー', group: PreviewGroup.todo)
Widget todoFormErrorPreview() {
  return TodoForm(
    onTitleChanged: (value) {},
    onMessageChanged: (value) {},
    hasError: true,
    onSubmit: () {},
  );
}
