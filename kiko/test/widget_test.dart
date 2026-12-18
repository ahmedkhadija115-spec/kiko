// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kiko/screens/welcome_page.dart';

void main() {
  testWidgets('KIKO CARE welcome screen renders', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: WelcomePage()),
    );
    await tester.pump();

    expect(find.text('Better care starts\nwith better clarity.'), findsOneWidget);
    expect(find.text('Start your journey'), findsOneWidget);
    expect(find.text('Explore dashboard'), findsOneWidget);
  });
}
