import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets('renders a progress indicator', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoadingView(),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
