import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:career_ai/screens/dashboard/dashboard_screen.dart';

void main() {
  testWidgets('DashboardScreen renders without exceptions', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardScreen(),
      ),
    );
    expect(find.byType(DashboardScreen), findsOneWidget);
  });
}
