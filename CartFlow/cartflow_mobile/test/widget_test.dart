// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:cartflow_mobile/main.dart';

void main() {
  testWidgets('shows Google Drive connection before shop access', (
    tester,
  ) async {
    await tester.pumpWidget(const CartFlowApp());

    expect(find.text('Your shop, in your pocket.'), findsOneWidget);
    expect(find.text('Connect shop Google Drive'), findsOneWidget);
  });
}
