import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:campus_connect/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('CampusConnect E2E Integration Test', () {
    testWidgets('Full User Flow: Launch, Onboarding, Register, Nav, Edit Profile, Logout', (WidgetTester tester) async {
      // Set custom screen size to avoid off-screen overflow issues in headless test runs
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      // 1. Launch App
      await tester.pumpWidget(const CampusConnectApp());
      
      // Let splash screen complete its 3-second delay and transition to Onboarding
      await tester.pumpAndSettle(const Duration(seconds: 4));

      // 2. Onboarding Screen Verification
      expect(find.text('Discover Events'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);

      // Tap 'Skip' to navigate to Login
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      // 3. Login Screen Verification
      final emailField = find.byKey(const Key('loginEmailField'));
      final passwordField = find.byKey(const Key('loginPasswordField'));
      final loginBtn = find.byKey(const Key('loginSubmitButton'));
      final registerNavBtn = find.byKey(const Key('loginRegisterButton'));

      expect(emailField, findsOneWidget);
      expect(passwordField, findsOneWidget);
      expect(loginBtn, findsOneWidget);
      expect(registerNavBtn, findsOneWidget);

      // Verify form validation (empty fields)
      await tester.tap(loginBtn);
      await tester.pumpAndSettle();
      expect(find.text('No account found with this email.'), findsOneWidget);

      // 4. Register Flow Navigation
      await tester.tap(registerNavBtn);
      await tester.pumpAndSettle();

      // Register Screen Inputs
      final nameReg = find.byKey(const Key('registerNameField'));
      final idReg = find.byKey(const Key('registerStudentIdField'));
      final emailReg = find.byKey(const Key('registerEmailField'));
      final passReg = find.byKey(const Key('registerPasswordField'));
      final registerSubmitBtn = find.byKey(const Key('registerSubmitButton'));

      expect(nameReg, findsOneWidget);
      expect(idReg, findsOneWidget);
      expect(emailReg, findsOneWidget);
      expect(passReg, findsOneWidget);
      expect(registerSubmitBtn, findsOneWidget);

      // Enter mock values for registration
      await tester.enterText(nameReg, 'DevOps Tester');
      await tester.enterText(idReg, 'TEST1234');
      await tester.enterText(emailReg, 'tester@campus.edu');
      await tester.enterText(passReg, 'password123');
      await tester.pumpAndSettle();

      // Tap Student Role Card (already selected by default, but let's tap to verify)
      await tester.tap(find.byKey(const Key('registerRoleStudentButton')));
      await tester.pumpAndSettle();

      // Submit registration
      await tester.tap(registerSubmitBtn);
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // 5. Dashboard / Home Feed Verification
      expect(find.text('Search events, clubs...'), findsOneWidget); // CampusConnect/Feed header
      
      // 6. Navigation: Navigate to Profile screen using BottomNavigationBar
      final profileTab = find.byIcon(Icons.person_rounded);
      expect(profileTab, findsOneWidget);
      
      await tester.tap(profileTab);
      await tester.pumpAndSettle();

      // Verify profile page loaded and displays user data
      expect(find.text('DevOps Tester'), findsOneWidget);
      expect(find.text('tester@campus.edu'), findsOneWidget);

      // 7. Edit Profile Interaction
      final editBtn = find.byKey(const Key('profileEditButton'));
      expect(editBtn, findsOneWidget);
      await tester.tap(editBtn);
      await tester.pumpAndSettle();

      // Enter a new name in the Edit Profile Screen
      final saveBtn = find.text('Save Changes');
      expect(saveBtn, findsOneWidget);
      
      // Modify Name
      final nameEditField = find.byIcon(Icons.person_outline_rounded);
      expect(nameEditField, findsOneWidget);
      await tester.enterText(nameEditField, 'DevOps Tester Edited');
      await tester.pumpAndSettle();

      // Tap Save
      await tester.tap(saveBtn);
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verify Name is updated back on Profile Screen
      expect(find.text('DevOps Tester Edited'), findsOneWidget);

      // 8. Logout Verification
      final logoutBtn = find.byKey(const Key('profileLogoutButton'));
      expect(logoutBtn, findsOneWidget);
      await tester.tap(logoutBtn);
      await tester.pumpAndSettle();

      // Verify user is redirected back to Login screen
      expect(find.byKey(const Key('loginEmailField')), findsOneWidget);
    });
  });
}
