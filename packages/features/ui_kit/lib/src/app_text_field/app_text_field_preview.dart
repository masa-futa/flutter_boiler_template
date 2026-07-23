import 'package:constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:ui_kit/src/app_text_field/app_text_field.dart';

@Preview(name: 'AppTextField', group: PreviewGroup.uiKit)
Widget appTextFieldPreview() {
  return AppTextField(hintText: 'タイトルを記載', onChanged: (value) {});
}
