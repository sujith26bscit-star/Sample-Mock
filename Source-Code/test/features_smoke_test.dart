import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mendora/core/theme/app_theme.dart';
import 'package:mendora/data/services/auth_service.dart';
import 'package:mendora/screens/admin_dashboard_screen.dart';
import 'package:mendora/screens/admin_login_screen.dart';
import 'package:mendora/screens/favorites_screen.dart';
import 'package:mendora/screens/forgot_password_screen.dart';
import 'package:mendora/screens/guide_detail_screen.dart';
import 'package:mendora/screens/learning_hub_screen.dart';
import 'package:mendora/screens/local_repairs_screen.dart';
import 'package:mendora/screens/notifications_screen.dart';
import 'package:mendora/screens/progress_tracker_screen.dart';
import 'package:mendora/screens/submit_recommendation_screen.dart';
import 'package:mendora/state/mendora_controller.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: child,
  );
}

void main() {
  testWidgets('GuideDetailScreen supports likes, rating, and comments',
      (tester) async {
    final controller = MendoraController();
    addTearDown(controller.dispose);
    final guide = controller.recommendationById('rec-mobile-charging-port')!;

    await tester.pumpWidget(
      _wrap(GuideDetailScreen(controller: controller, recommendation: guide)),
    );

    expect(find.text(guide.title), findsOneWidget);
    final initialLikes = controller.guideLikeCount(guide.id);
    await tester.tap(find.byIcon(Icons.thumb_up_outlined).first);
    await tester.pump();
    expect(controller.guideLikeCount(guide.id), initialLikes + 1);

    await tester.scrollUntilVisible(
      find.byTooltip('Rate 5 stars'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byTooltip('Rate 5 stars'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Rate 5 stars'));
    await tester.pump();
    expect(controller.userGuideRating(guide.id), 5);
  });

  testWidgets('LocalRepairsScreen supports location, radius, and sorting',
      (tester) async {
    final controller = MendoraController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(LocalRepairsScreen(controller: controller)));
    await tester.pumpAndSettle();

    expect(find.text('Local Repair Shops'), findsOneWidget);
    expect(find.text('Downtown'), findsOneWidget);
    await tester.tap(find.text('Top Rated'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Within 3 km'));
    await tester.pumpAndSettle();
    expect(controller.searchRadiusKm, 3.0);
  });

  testWidgets('FavoritesScreen switches cleanly between Guides and Shops',
      (tester) async {
    final controller = MendoraController();
    addTearDown(controller.dispose);
    controller.toggleFavoriteShop(controller.localRepairs.first.id);

    await tester.pumpWidget(_wrap(FavoritesScreen(controller: controller)));
    await tester.pumpAndSettle();

    expect(find.text('Saved Favorites'), findsOneWidget);
    await tester.tap(find.text('Local Shops (1)'));
    await tester.pumpAndSettle();
    expect(find.text(controller.localRepairs.first.name), findsOneWidget);
  });

  testWidgets('NotificationsScreen tests live alert and mark-all-read',
      (tester) async {
    final controller = MendoraController();
    addTearDown(controller.dispose);
    final beforeUnread = controller.unreadNotificationCount;

    await tester.pumpWidget(_wrap(NotificationsScreen(controller: controller)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Test Push'));
    await tester.pumpAndSettle();
    expect(controller.unreadNotificationCount, beforeUnread + 1);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(controller.unreadNotificationCount, 0);
  });

  testWidgets('LearningHubScreen and ProgressTrackerScreen render cleanly',
      (tester) async {
    final controller = MendoraController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(LearningHubScreen(controller: controller)));
    await tester.pumpAndSettle();
    expect(find.text('MENDORA LEARNING HUB'), findsOneWidget);

    await tester.pumpWidget(
      _wrap(ProgressTrackerScreen(controller: controller)),
    );
    await tester.pumpAndSettle();
    expect(find.text('SKILL RANK'), findsOneWidget);
    expect(find.text('Topic Mastery Breakdown'), findsOneWidget);
  });

  testWidgets('SubmitRecommendationScreen toggles shop and guide forms',
      (tester) async {
    final controller = MendoraController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _wrap(SubmitRecommendationScreen(controller: controller)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Recommend a Trusted Shop'), findsOneWidget);

    await tester.tap(find.text('DIY Guide'));
    await tester.pumpAndSettle();
    expect(find.text('Share a DIY Repair Guide'), findsOneWidget);
  });

  testWidgets('ForgotPasswordScreen renders email verification stepper',
      (tester) async {
    final controller = MendoraController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _wrap(ForgotPasswordScreen(controller: controller)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Forgot Your Password?'), findsOneWidget);
    expect(find.text('1. Email'), findsOneWidget);
    expect(find.text('2. Verify'), findsOneWidget);
    expect(find.text('3. Reset'), findsOneWidget);
  });

  testWidgets('AdminLoginScreen grants access to tabbed AdminDashboardScreen',
      (tester) async {
    final controller = MendoraController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(AdminLoginScreen(controller: controller)));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Fill Demo Admin Credentials'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Fill Demo Admin Credentials'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Verify & Enter Admin Portal'),
      -100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Verify & Enter Admin Portal'));
    await tester.pumpAndSettle();

    expect(find.text('Admin Dashboard'), findsOneWidget);
    expect(find.text('PLATFORM ANALYTICS'), findsOneWidget);

    await tester.tap(find.text('Users (${controller.totalUsersCount})'));
    await tester.pumpAndSettle();
    expect(find.text(FirebaseAuthService.demoAdminEmail), findsOneWidget);
  });

  testWidgets('AdminDashboardScreen blocks non-admin members', (tester) async {
    final memberController = MendoraController();
    addTearDown(memberController.dispose);

    await tester.pumpWidget(
      _wrap(AdminDashboardScreen(controller: memberController)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Access Denied'), findsOneWidget);
  });
}
