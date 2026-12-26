import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app2_unit_converter/main.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(const CampusToolsApp());
    await tester.pumpAndSettle();
  }

  Finder filledButton(String label) => find.widgetWithText(FilledButton, label);

  group('Course model', () {
    test('maps grades to grade points', () {
      expect(Course('CSC 307', 3, 'A').points, 5);
      expect(Course('MTH 301', 2, 'B').points, 4);
      expect(Course('GST 302', 2, 'C').points, 3);
      expect(Course('BIO 101', 1, 'D').points, 2);
      expect(Course('GST 101', 1, 'E').points, 1);
      expect(Course('PHY 101', 1, 'F').points, 0);
    });
  });

  group('Unit converter', () {
    testWidgets('shows both tabs and the converter screen', (tester) async {
      await pumpApp(tester);

      expect(find.text('Campus tools'), findsOneWidget);
      expect(find.text('Convert'), findsWidgets);
      expect(find.text('CGPA'), findsOneWidget);
      expect(find.text('Convert a value'), findsOneWidget);
      expect(find.text('Categories included'), findsOneWidget);
    });

    testWidgets('converts 100 °C to 212 °F', (tester) async {
      await pumpApp(tester);

      await tester.enterText(find.byType(TextField), '100');
      await tester.tap(filledButton('Convert'));
      await tester.pump();

      expect(find.text('212.00 °F'), findsOneWidget);
    });

    testWidgets('rejects empty and non-numeric input', (tester) async {
      await pumpApp(tester);

      await tester.enterText(find.byType(TextField), '');
      await tester.tap(filledButton('Convert'));
      await tester.pump();
      expect(find.text('Enter a valid number to convert.'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'abc');
      await tester.tap(filledButton('Convert'));
      await tester.pump();
      expect(find.text('Enter a valid number to convert.'), findsOneWidget);
    });

    testWidgets('switches category and converts length', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.text('Temperature'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Length').last);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '1');
      await tester.tap(filledButton('Convert'));
      await tester.pump();

      // 1 m expressed in the default target unit (ft): 1 / 0.3048
      expect(find.text('3.28 ft'), findsOneWidget);
    });
  });

  group('CGPA calculator', () {
    testWidgets('shows the empty state and a zero GPA', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.text('CGPA'));
      await tester.pumpAndSettle();

      expect(find.text('Your course list is empty'), findsOneWidget);
      expect(find.text('Calculated GPA'), findsOneWidget);
      expect(find.text('0.00'), findsOneWidget);
    });

    testWidgets('validates the add-course form fields', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('CGPA'));
      await tester.pumpAndSettle();

      await tester.tap(filledButton('Add course'));
      await tester.pumpAndSettle();

      await tester.tap(filledButton('Add'));
      await tester.pump();

      expect(find.text('Enter a course code'), findsOneWidget);
      expect(find.textContaining('credit units'), findsWidgets);

      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Your course list is empty'), findsOneWidget);
    });

    testWidgets('adds a course, computes GPA, then removes it', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('CGPA'));
      await tester.pumpAndSettle();

      await tester.tap(filledButton('Add course'));
      await tester.pumpAndSettle();

      final codeField = find.ancestor(
        of: find.text('Course code'),
        matching: find.byType(TextFormField),
      );
      final unitsField = find.ancestor(
        of: find.text('Credit units'),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(codeField, 'csc307');
      await tester.enterText(unitsField, '3');

      await tester.tap(filledButton('Add'));
      await tester.pumpAndSettle();

      expect(find.text('CSC307'), findsOneWidget);
      expect(find.text('3 credit units \u00b7 Grade A'), findsOneWidget);
      expect(find.text('5.00'), findsOneWidget);

      final courseTile = find.ancestor(
        of: find.text('CSC307'),
        matching: find.byType(ListTile),
      );
      await tester.tap(
        find.descendant(of: courseTile, matching: find.byType(IconButton)),
      );
      await tester.pumpAndSettle();

      expect(find.text('CSC307'), findsNothing);
      expect(find.text('Your course list is empty'), findsOneWidget);
      expect(find.text('0.00'), findsOneWidget);
    });
  });
}
