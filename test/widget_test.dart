// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:mobiles_examen/main.dart';

void main() {
  testWidgets('BottomNavigationBar navigation smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MobilesExamenApp());

    // Verify that the Home page is loaded and contains the greeting.
    expect(find.text('Hola, Bienvenido 👋'), findsOneWidget);
  });
}
