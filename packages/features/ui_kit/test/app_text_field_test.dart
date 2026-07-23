import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets('renders the hint text and reports changes', (tester) async {
    String? changedValue;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppTextField(
            hintText: 'タイトルを記載',
            onChanged: (value) => changedValue = value,
          ),
        ),
      ),
    );

    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.decoration?.hintText, 'タイトルを記載');

    await tester.enterText(find.byType(TextField), 'hello');

    expect(changedValue, 'hello');
  });
}
