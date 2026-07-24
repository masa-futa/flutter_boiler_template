import 'package:freezed_annotation/freezed_annotation.dart';

part 'todo_item.freezed.dart';

@freezed
class TodoItem with _$TodoItem {
  factory TodoItem({
    int? id,
    required String title,
    required String message,
    required bool done,
    @Default(false) bool isDeleted,
  }) = _TodoItem;
}
