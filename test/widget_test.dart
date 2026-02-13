import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:remindme/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Initialize Hive for tests
    await Hive.initFlutter();
  });

  testWidgets('App launches and shows Splash screen',
          (WidgetTester tester) async {

        // Build the app
        await tester.pumpWidget(const RemindMeApp());

        // Splash screen text should be visible
        expect(find.text('RemindMe'), findsOneWidget);

        // Wait for splash delay (2 seconds)
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        // Dashboard AppBar title should appear
        expect(find.text('RemindMe'), findsWidgets);
      });
}
