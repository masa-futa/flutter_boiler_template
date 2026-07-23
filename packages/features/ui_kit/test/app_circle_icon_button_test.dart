import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets('renders the given icon and handles tap', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: AppCircleIconButton(
          icon: const Icon(Icons.add),
          onTap: () => tapped = true,
        ),
      ),
    );

    expect(find.byIcon(Icons.add), findsOneWidget);

    await tester.tap(find.byType(AppCircleIconButton));
    await tester.pump();

    expect(tapped, isTrue);
  });
}
