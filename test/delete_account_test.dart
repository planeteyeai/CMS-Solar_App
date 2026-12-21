import 'package:cms_site_manager/config/api_config.dart';
import 'package:cms_site_manager/models/user_profile.dart';
import 'package:cms_site_manager/screens/settings_screen.dart';
import 'package:cms_site_manager/services/auth_service.dart';
import 'package:cms_site_manager/theme/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ApiConfig has correct deactivateAccountUrl matching backend spec', () {
    expect(ApiConfig.deactivateAccountUrl, endsWith('/api/accounts/me/deactivate/'));
  });

  testWidgets('SettingsTab renders Danger Zone and Delete Account button',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final themeController = await ThemeController.load();
    final auth = AuthService();

    final testProfile = UserProfile(
      id: 42,
      username: 'site.eng',
      email: 'engineer@example.com',
      firstName: 'Ravi',
      lastName: 'Patil',
      highestRole: 'SITE_ENGINEER',
      groups: const ['Site Engineers'],
      isStaff: false,
      isSuperuser: false,
      assignedProject: const ProjectAssignment(
        id: 3,
        projectName: 'Solar Power Project - Pimpalgaon',
        status: 'active',
        isActive: true,
      ),
      assignedProjects: const [
        ProjectAssignment(
          id: 3,
          projectName: 'Solar Power Project - Pimpalgaon',
          status: 'active',
          isActive: true,
        ),
      ],
    );

    auth.setProfileForTesting(testProfile);

    // Set a tall screen size for testing
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeController>.value(value: themeController),
          ChangeNotifierProvider<AuthService>.value(value: auth),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: SettingsTab(showHeader: true),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Profile Info
    expect(find.text('Ravi Patil'), findsNWidgets(2));
    expect(find.text('@site.eng'), findsOneWidget);
    expect(find.text('Account Information'), findsOneWidget);

    // Verify Danger Zone
    // ElevatedButton.icon is a private subclass on some Flutter versions.
    final deleteBtnFinder = find.ancestor(
      of: find.text('DELETE ACCOUNT'),
      matching: find.byWidgetPredicate((w) => w is ElevatedButton),
    );
    await tester.scrollUntilVisible(
      deleteBtnFinder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Danger Zone'), findsOneWidget);
    expect(find.text('Delete Account'), findsOneWidget);
    expect(deleteBtnFinder, findsOneWidget);

    // Tap DELETE ACCOUNT button to open confirmation dialog
    await tester.tap(deleteBtnFinder);
    await tester.pumpAndSettle();

    // Verify Dialog contents
    expect(find.text('Type DELETE to confirm account deactivation.'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);

    // The confirm action should initially be disabled until "DELETE" is entered
    final dialogDeleteBtn = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.widgetWithText(ElevatedButton, 'DELETE ACCOUNT'),
    );
    expect(dialogDeleteBtn, findsOneWidget);
    final ElevatedButton btn = tester.widget(dialogDeleteBtn);
    expect(btn.onPressed, isNull);

    // Enter partial text - should still be disabled
    await tester.enterText(find.byType(TextField), 'DEL');
    await tester.pump();
    final ElevatedButton btnPartial = tester.widget(dialogDeleteBtn);
    expect(btnPartial.onPressed, isNull);

    // Enter "DELETE" - button becomes enabled
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pump();
    final ElevatedButton btnEnabled = tester.widget(dialogDeleteBtn);
    expect(btnEnabled.onPressed, isNotNull);

    // Cancel dismisses dialog
    await tester.tap(find.text('CANCEL'));
    await tester.pumpAndSettle();
    expect(find.text('Type DELETE to confirm account deactivation.'), findsNothing);

    // Test Edit Profile dialog
    final editProfileBtn = find.text('Edit profile');
    await tester.scrollUntilVisible(
      editProfileBtn,
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(editProfileBtn, findsOneWidget);

    await tester.tap(editProfileBtn);
    await tester.pumpAndSettle();

    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('SAVE CHANGES'), findsOneWidget);

    // Cancel dismisses edit dialog
    await tester.tap(find.text('CANCEL'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Profile'), findsNothing);
  });
}
