import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mendora/app.dart';
import 'package:mendora/state/mendora_controller.dart';

void main() {
  testWidgets('Mendora launches from splash into core tabs', (tester) async {
    final controller = MendoraController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(MendoraApp(controller: controller));

    // Splash renders branding and logo mark
    expect(find.text('Mendora'), findsOneWidget);
    expect(find.text('Smart repair guidance. Track every fix.'), findsOneWidget);
    expect(find.text('Preparing repair guides...'), findsOneWidget);

    // Advance past animated splash navigation timer into onboarding
    await tester.pump(const Duration(milliseconds: 2400));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    // Verify all 3 onboarding screens
    expect(find.text('DISCOVER'), findsOneWidget);
    expect(find.text('Smart Repair\nRecommendations'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('LEARN'), findsOneWidget);
    expect(find.text('Topic-Specific\nStep Guidance'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('TRACK'), findsOneWidget);
    expect(find.text('Track Every\nCompleted Fix'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(controller.hasCompletedOnboarding, isTrue);

    // Login screen renders Firebase-ready sign-in form
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Email Address'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Password'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Use Demo Account'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Use Demo Account'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Sign In'),
      -100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(controller.isRegistered, isTrue);
    expect(controller.userProfile?.email, 'demo@mendora.app');

    // Home dashboard visible with overview, categories, and recommendations
    expect(find.text('REPAIR OVERVIEW'), findsOneWidget);
    expect(find.text('Browse Categories'), findsOneWidget);
    expect(find.text('Recommended for You'), findsOneWidget);

    // Navigate to Topics tab
    await tester.tap(find.text('Topics'));
    await tester.pumpAndSettle();
    expect(find.text('Repair Topics'), findsOneWidget);
    expect(find.text('Mobile'), findsOneWidget);
    expect(find.text('Laptop'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Plumbing'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Plumbing'));
    await tester.pumpAndSettle();

    // Open Plumbing topic detail
    await tester.tap(find.text('Plumbing'));
    await tester.pumpAndSettle();
    expect(find.text('Essential Toolkit'), findsOneWidget);

    // Navigate back to shell and open Work Log
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Work Log').last);
    await tester.pumpAndSettle();
    expect(find.text('Log Repair'), findsOneWidget);

    // Open Profile and verify dark mode toggle updates controller
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile & Settings'), findsOneWidget);
    expect(controller.isDarkMode, isFalse);

    await tester.scrollUntilVisible(
      find.text('Dark Mode'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Dark Mode'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SwitchListTile, 'Dark Mode'));
    await tester.pumpAndSettle();
    expect(controller.isDarkMode, isTrue);
  });
}
