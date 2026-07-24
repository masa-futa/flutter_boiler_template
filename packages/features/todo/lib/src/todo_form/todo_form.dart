import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:ui_kit/ui_kit.dart';

class TodoForm extends StatelessWidget {
  const TodoForm({
    super.key,
    required this.onTitleChanged,
    required this.onMessageChanged,
    required this.hasError,
    required this.onSubmit,
  });

  final ValueChanged<String> onTitleChanged;
  final ValueChanged<String> onMessageChanged;
  final bool hasError;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        AppTextField(
          hintText: 'タイトルを記載',
          onChanged: onTitleChanged,
        ),
        const Gap(16),
        AppTextField(
          hintText: 'メッセージを記載',
          onChanged: onMessageChanged,
        ),
        if (hasError) ...{
          const Gap(12),
          const ErrorView(message: 'エラーが発生しました。'),
        },
        const Gap(32),
        ElevatedButton(
          onPressed: onSubmit,
          style: ElevatedButton.styleFrom(minimumSize: const Size(80, 40)),
          child: const Text('追加'),
        ),
      ],
    );
  }
}
