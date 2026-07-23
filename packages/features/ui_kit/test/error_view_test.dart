import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets('renders the given message', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ErrorView(message: 'something went wrong'),
      ),
    );

    expect(find.text('Error'), findsOneWidget);
    expect(find.text('something went wrong'), findsOneWidget);
  });
}
