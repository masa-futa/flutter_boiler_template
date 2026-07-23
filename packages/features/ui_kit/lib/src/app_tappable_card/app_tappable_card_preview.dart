import 'package:constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:ui_kit/src/app_tappable_card/app_tappable_card.dart';

@Preview(name: 'AppTappableCard', group: PreviewGroup.uiKit)
Widget appTappableCardPreview() {
  return AppTappableCard(
    onTap: () {},
    child: const ListTile(
      title: Text('サンプルタイトル'),
      subtitle: Text('サンプルメッセージ'),
    ),
  );
}
