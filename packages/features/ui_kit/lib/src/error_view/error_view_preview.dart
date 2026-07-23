import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:ui_kit/src/error_view/error_view.dart';

@Preview(name: 'ErrorView', group: 'ui_kit')
Widget errorViewPreview() {
  return const ErrorView(message: 'サンプルのエラーメッセージです。');
}
