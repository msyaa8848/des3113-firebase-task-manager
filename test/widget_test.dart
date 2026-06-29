import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:d109108_task_manager/screens/login_screen.dart';

void main() {
  // Initialize test binding before setting up Firebase Core mocks
  TestWidgetsFlutterBinding.ensureInitialized();

  // Setup mock Firebase Core
  setupFirebaseCoreMocks();

  setUpAll(() async {
    await Firebase.initializeApp();
  });

  testWidgets('Login Screen UI test', (WidgetTester tester) async {
    // Build our login screen in a MaterialApp.
    await tester.pumpWidget(const MaterialApp(
      home: LoginScreen(),
    ));

    // Verify if email and password fields are present
    expect(find.byType(TextFormField), findsNWidgets(2));
    
    // Verify that the login button is present
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
    
    // Verify that the link to register screen is present
    expect(find.text("Don't have an account? Register here"), findsOneWidget);
  });
}
