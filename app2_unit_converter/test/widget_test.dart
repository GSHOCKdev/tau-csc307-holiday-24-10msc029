// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_utility/main.dart';

void main() {
  testWidgets('utility app renders both tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const UtilityApp());
    expect(find.text('Student toolkit'), findsOneWidget);
    expect(find.text('Converter'), findsOneWidget);
    expect(find.text('Quick CGPA'), findsOneWidget);
  });

  testWidgets('temperature conversion updates from input',
      (WidgetTester tester) async {
    await tester.pumpWidget(const UtilityApp());

    await tester.enterText(find.byType(TextField).first, '100');
    await tester.pump();

    expect(find.text('212.00 °F'), findsOneWidget);
  });

  testWidgets('course validation rejects negative credit units',
      (WidgetTester tester) async {
    await tester.pumpWidget(const UtilityApp());
    await tester.tap(find.text('Quick CGPA'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'CSC307');
    await tester.enterText(fields.at(1), '-2');
    await tester.tap(find.text('Add course'));
    await tester.pumpAndSettle();

    expect(find.textContaining('credit units'), findsOneWidget);
  });

  testWidgets('weighted GPA updates when a course is removed',
      (WidgetTester tester) async {
    await tester.pumpWidget(const UtilityApp());
    await tester.tap(find.text('Quick CGPA'));
    await tester.pumpAndSettle();

    var fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'CSC307');
    await tester.enterText(fields.at(1), '3');
    await tester.tap(find.text('Add course'));
    await tester.pumpAndSettle();

    await tester.enterText(fields.at(0), 'CSC315');
    await tester.enterText(fields.at(1), '2');
    await tester.tap(find.text('A').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('B').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add course'));
    await tester.pumpAndSettle();

    expect(find.text('4.60'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove course').first);
    await tester.pumpAndSettle();

    expect(find.text('CSC307'), findsNothing);
    expect(find.text('4.00'), findsOneWidget);
  });
}
