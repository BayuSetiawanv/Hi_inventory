// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:honoris_app/presentation/pages/dashboard_page.dart';
import 'package:honoris_app/core/theme/app_theme.dart';
import 'package:honoris_app/core/constants/app_strings.dart';

void main() {
  testWidgets('Dashboard page loads successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          title: AppStrings.appName,
          theme: AppTheme.lightTheme,
          home: const DashboardPage(),
        ),
      ),
    );

    // Verify that our dashboard loads with the correct content
    expect(find.text('Honoris Inventory'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Welcome to Honoris Inventory System'), findsOneWidget);
    expect(find.byIcon(Icons.dashboard), findsOneWidget);
  });
}
