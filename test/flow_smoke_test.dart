import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:comfygo/app.dart';

void main() {
  testWidgets('sign up, reach home and validate trip form', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(ComfyGoApp(preferences: preferences));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Alex Morgan');
    await tester.enterText(fields.at(1), 'alex@example.com');
    await tester.enterText(fields.at(2), 'travel2026');
    await tester.enterText(fields.at(3), 'travel2026');
    await tester.pump();

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Explore'), findsWidgets);
    expect(find.textContaining('Alex'), findsWidgets);

    await tester.tap(find.text('Trips'));
    await tester.pumpAndSettle();
    expect(find.text('No trips planned yet'), findsOneWidget);

    await tester.tap(find.byTooltip('Create a trip'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Kyoto in autumn');
    await tester.tap(find.text('Create trip'));
    await tester.pumpAndSettle();

    expect(find.text('Choose where you are going'), findsOneWidget);
    expect(find.text('Pick your travel dates'), findsOneWidget);
  });
}
