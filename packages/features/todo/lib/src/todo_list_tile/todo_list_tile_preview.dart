import 'package:constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:todo/src/todo_item/todo_item.dart';
import 'package:todo/src/todo_list_tile/todo_list_tile.dart';

@Preview(name: 'TodoListTile - 未完了', group: PreviewGroup.todo)
Widget todoListTilePreviewNotDone() {
  return TodoListTile(
    todo: TodoItem(id: 1, title: 'サンプルタイトル', message: 'サンプルメッセージ', done: false),
    isShowDeleteButton: false,
    onChanged: (value) {},
    onTap: () {},
  );
}

@Preview(name: 'TodoListTile - 削除選択モード', group: PreviewGroup.todo)
Widget todoListTilePreviewSelectable() {
  return TodoListTile(
    todo: TodoItem(id: 1, title: 'サンプルタイトル', message: 'サンプルメッセージ', done: true),
    isShowDeleteButton: true,
    onChanged: (value) {},
    onTap: () {},
  );
}
