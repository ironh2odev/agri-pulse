// Basic widget test for AgriPulse
// For comprehensive testing, add tests for:
// - Pest library loading
// - Report creation
// - Offline sync queue
// - Location permissions

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:agri_pulse/main.dart';

void main() {
  testWidgets('AgriPulse app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: AgriPulseApp()));

    // Verify that app launches and shows home screen
    await tester.pumpAndSettle();
    expect(find.text('AgriPulse'), findsOneWidget);
    expect(find.text('Welcome to AgriPulse'), findsOneWidget);
  });
}
