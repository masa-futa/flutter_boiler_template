import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets('renders the given text', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SectionHeader(text: 'タイトル'),
      ),
    );

    expect(find.text('タイトル'), findsOneWidget);
  });
}
