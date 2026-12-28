// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:holiday_expense_tracker/main.dart';

void main() {
  testWidgets('budget app renders summary', (WidgetTester tester) async {
    await tester.pumpWidget(const BudgetApp());
    expect(find.text('Pocket budget'), findsOneWidget);
    expect(find.text('Income'), findsOneWidget);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Balance'), findsOneWidget);
  });
}
