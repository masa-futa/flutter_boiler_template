import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets('renders the given child and handles tap', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: AppTappableCard(
          onTap: () => tapped = true,
          child: const Text('title'),
        ),
      ),
    );

    expect(find.text('title'), findsOneWidget);

    await tester.tap(find.byType(AppTappableCard));
    await tester.pump();

    expect(tapped, isTrue);
  });
}
