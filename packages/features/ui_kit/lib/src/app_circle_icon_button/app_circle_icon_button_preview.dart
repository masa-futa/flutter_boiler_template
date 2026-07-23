import 'package:constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:ui_kit/src/app_circle_icon_button/app_circle_icon_button.dart';

@Preview(name: 'AppCircleIconButton', group: PreviewGroup.uiKit)
Widget appCircleIconButtonPreview() {
  return AppCircleIconButton(icon: const Icon(Icons.add), onTap: () {});
}
