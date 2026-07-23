import 'package:constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:ui_kit/src/error_view/error_view.dart';

@Preview(name: 'ErrorView', group: PreviewGroup.uiKit)
Widget errorViewPreview() {
  return const ErrorView(message: 'サンプルのエラーメッセージです。');
}
