// test/widget_test.dart
// AgroFL smoke test — verifies the app boots without crashing.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

// ── Import your real entry-point widget ──────────────────────────────────────
// Replace 'AgroFlApp' below with whatever your root widget is called in main.dart.
// Example:  class AgroFlApp extends StatelessWidget { ... }
// If your root widget is still called 'MyApp', rename it in main.dart as well.
import 'package:agrofl_new/main.dart';          // must match your package name

void main() {
  // ── Basic smoke test ────────────────────────────────────────────────────────
  testWidgets('App launches without errors', (WidgetTester tester) async {
    // Pump the real root widget.
    // If it needs Provider/GetIt setup, wrap it here.
    await tester.pumpWidget(const AgroFlApp());   // ← change to your root widget name

    // Just verify the widget tree built successfully (no exceptions thrown).
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}