import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:comfygo/app.dart';
import 'package:comfygo/core/utils/validators.dart';

void main() {
  test('validators return friendly messages', () {
    expect(Validators.email(''), isNotNull);
    expect(Validators.email('not-an-email'), isNotNull);
    expect(Validators.email('alex@example.com'), isNull);

    expect(Validators.password('short'), isNotNull);
    expect(Validators.password('onlyletters'), isNotNull);
    expect(Validators.password('travel2026'), isNull);

    expect(Validators.confirmPassword('abc', 'abd'), isNotNull);
    expect(Validators.confirmPassword('abc', 'abc'), isNull);

    expect(Validators.tripTitle(' '), isNotNull);
    expect(Validators.tripTitle('Kyoto in autumn'), isNull);
  });

  testWidgets('signed-out launch lands on the login screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(ComfyGoApp(preferences: preferences));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);

    final context = tester.element(find.text('Welcome back'));
    expect(Theme.of(context).brightness, Brightness.light);
  });
}
