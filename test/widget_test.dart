import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:campus_connect/main.dart'; // make sure this path is correct
import 'package:campus_connect/screens/splash_screen.dart'; // <-- add this

void main() {
  // Initialize Firebase with dummy options for the test environment
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'test',
        appId: 'test',
        messagingSenderId: 'test',
        projectId: 'test',
        storageBucket: 'test',
      ),
    );
  });

  testWidgets('App builds and shows splash screen', (WidgetTester tester) async {
    // Use the correct widget name from main.dart
    await tester.pumpWidget(const CampusConnectApp());

    // Verify that the SplashScreen is displayed
    expect(find.byType(SplashScreen), findsOneWidget);
  });
}
