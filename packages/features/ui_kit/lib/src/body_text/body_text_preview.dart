import 'package:constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:ui_kit/src/body_text/body_text.dart';

@Preview(name: 'BodyText', group: PreviewGroup.uiKit)
Widget bodyTextPreview() {
  return const BodyText(text: 'サンプルの本文テキストです。');
}
