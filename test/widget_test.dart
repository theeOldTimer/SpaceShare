import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:munch_flutter_project/main.dart'; // Ensure this matches your project name

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // 1. Build our app
    await tester.pumpWidget(const MyApp());

    // 2. Verify counter starts at 0
    expect(find.text('0'), findsOneWidget);
    
    // 3. Interaction
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump(); // Re-render the UI after the tap

    // 4. Verify counter is now 1
    expect(find.text('1'), findsOneWidget);
  });
}