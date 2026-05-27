import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:driver/main.dart';

void main() {
  testWidgets('Login screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Gomarket()));

    expect(find.text('Login with mobile number'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });
}
