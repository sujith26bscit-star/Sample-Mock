import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/formatters.dart';
import '../state/mendora_controller.dart';
import '../widgets/profile_avatar.dart';
import 'admin_dashboard_screen.dart';
import 'admin_login_screen.dart';
import 'edit_profile_screen.dart';
import 'favorites_screen.dart';
import 'learning_hub_screen.dart';
import 'login_screen.dart';
import 'maintenance_reminders_screen.dart';
import 'notifications_screen.dart';
import 'onboarding_screen.dart';
import 'progress_tracker_screen.dart';
import 'register_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.controller});

  final MendoraController controller;

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset Progress?'),
        content: const Text(
          'This restores Mendora’s default sample guides and work log history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      controller.resetProgress();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Progress reset to starter data.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final user = controller.userProfile;

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text('Profile & Settings', style: theme.textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: theme.brightness == Brightness.dark
                        ? const [Color(0xFF12367A), Color(0xFF0C224C)]
                        : [colors.primary, const Color(0xFF0F3D99)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        ProfileAvatar(
                          initials: user?.initials ?? 'M',
                          avatarPath: user?.avatarPath,
                          avatarUrl: user?.avatarUrl,
                          avatarPresetId: user?.avatarPresetId,
                          radius: 28,
                          showEditBadge: true,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => EditProfileScreen(
                                  controller: controller,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.name ?? 'Home Maintainer',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                user != null
                                    ? '${user.email}${user.phone.isNotEmpty ? ' • ${user.phone}' : ''}'
                                    : '${controller.experienceLevel.label} level • Offline-ready',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.82),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (user != null && user.location.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.location_on_outlined,
                                        size: 13,
                                        color:
                                            Colors.white.withValues(alpha: 0.8),
                                      ),
                                      const SizedBox(width: 3),
                                      Expanded(
                                        child: Text(
                                          user.location,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: Colors.white
                                                .withValues(alpha: 0.82),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => EditProfileScreen(
                                  controller: controller,
                                ),
                              ),
                            );
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF0F3D99),
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadii.pill),
                            ),
                          ),
                          child: const Text('Edit'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (user != null && user.bio.isNotEmpty) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          user.bio,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _ProfileStat(
                            value: '${controller.completedCount}',
                            label: 'Fixes Done',
                          ),
                          _ProfileStat(
                            value: Formatters.durationMinutes(
                              controller.totalMinutesLogged,
                            ),
                            label: 'Time Logged',
                          ),
                          _ProfileStat(
                            value: Formatters.currency(
                              controller.totalCostSaved,
                            ),
                            label: 'Est. Saved',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Experience Level', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < ExperienceLevel.values.length; i++) ...[
                      Builder(
                        builder: (_) {
                          final level = ExperienceLevel.values[i];
                          final isSelected =
                              controller.experienceLevel == level;
                          return ListTile(
                            leading: Icon(
                              isSelected
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_off_rounded,
                              color: isSelected
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                            ),
                            title: Text(level.label),
                            subtitle: Text(level.description),
                            onTap: () => controller.setExperienceLevel(level),
                          );
                        },
                      ),
                      if (i < ExperienceLevel.values.length - 1)
                        const Divider(),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Firebase Cloud Sync', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _ServicePill(
                            label: 'Auth',
                            connected: controller.isFirebaseReady,
                          ),
                          _ServicePill(
                            label: 'Firestore',
                            connected: controller.isFirestoreReady,
                          ),
                          _ServicePill(
                            label: 'Storage',
                            connected: controller.isFirebaseStorageReady,
                          ),
                          _ServicePill(
                            label: 'Messaging',
                            connected: controller.isFirebaseMessagingReady,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              controller.isFirestoreReady
                                  ? (controller.lastCloudSyncAt != null
                                      ? 'Last synced ${Formatters.relativeDate(controller.lastCloudSyncAt!)}'
                                      : 'Connected — ready to sync')
                                  : 'Add google-services.json to enable live cloud sync.',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: controller.isSyncingCloud
                                ? null
                                : () async {
                                    final ok =
                                        await controller.syncAllToCloud();
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            ok
                                                ? 'All Mendora data synced to Firebase.'
                                                : 'Offline demo mode active (connect Firebase for cloud sync).',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                            icon: controller.isSyncingCloud
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.cloud_sync_outlined, size: 17),
                            label: const Text('Sync Now'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Preferences', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      value: controller.isDarkMode,
                      onChanged: controller.toggleDarkMode,
                      secondary: const Icon(Icons.dark_mode_outlined),
                      title: const Text('Dark Mode'),
                      subtitle: const Text(
                        'Comfortable low-glare theme for basements & closets',
                      ),
                    ),
                    const Divider(),
                    SwitchListTile(
                      value: controller.pushNotificationsEnabled,
                      onChanged: controller.togglePushNotifications,
                      secondary: const Icon(Icons.notifications_active_outlined),
                      title: const Text('Push Notifications'),
                      subtitle: const Text(
                        'Receive real-time Firebase alerts for tips & replies',
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(
                        Icons.notifications_outlined,
                        color: colors.primary,
                      ),
                      title: const Text('Notifications Inbox'),
                      subtitle: Text(
                        '${controller.unreadNotificationCount} unread alerts',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                NotificationsScreen(controller: controller),
                          ),
                        );
                      },
                    ),
                    const Divider(),
                    SwitchListTile(
                      value: controller.safetyRemindersEnabled,
                      onChanged: controller.toggleSafetyReminders,
                      secondary: const Icon(Icons.health_and_safety_outlined),
                      title: const Text('Safety Reminders'),
                      subtitle: const Text(
                        'Show safety precautions banner on repair guides',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.workspace_premium_outlined,
                        color: colors.primary,
                      ),
                      title: const Text('Learning & Progress Tracker'),
                      subtitle: Text(
                        '${controller.skillRankSummary.rank} • ${controller.totalXp} XP • ${controller.completedTopicCount}/${controller.topics.length} topics active',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ProgressTrackerScreen(controller: controller),
                          ),
                        );
                      },
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(
                        Icons.event_repeat_rounded,
                        color: colors.primary,
                      ),
                      title: const Text('Maintenance Schedule'),
                      subtitle: const Text(
                        'Monthly & seasonal upkeep checklist',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                const MaintenanceRemindersScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(
                        Icons.school_outlined,
                        color: colors.primary,
                      ),
                      title: const Text('Tutorials & Learning Hub'),
                      subtitle: Text(
                        '${controller.totalCompletedLessons}/${controller.totalAvailableLessons} lessons completed',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                LearningHubScreen(controller: controller),
                          ),
                        );
                      },
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(
                        Icons.favorite_outline_rounded,
                        color: Color(0xFFE11D48),
                      ),
                      title: const Text('Saved Favorites'),
                      subtitle: Text(
                        '${controller.favoriteGuides.length} guides • ${controller.favoriteShops.length} local shops',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                FavoritesScreen(controller: controller),
                          ),
                        );
                      },
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(
                        Icons.manage_accounts_outlined,
                        color: colors.primary,
                      ),
                      title: const Text('Edit Profile'),
                      subtitle: const Text(
                        'Update photo, name, phone, location, and bio',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => EditProfileScreen(
                              controller: controller,
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(),
                    if (user == null) ...[
                      ListTile(
                        leading: Icon(
                          Icons.login_rounded,
                          color: colors.primary,
                        ),
                        title: const Text('Sign In'),
                        subtitle: Text(
                          controller.isFirebaseReady
                              ? 'Sign in with Firebase Authentication'
                              : 'Sign in with your Mendora account',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => LoginScreen(
                                controller: controller,
                                isModal: true,
                              ),
                            ),
                          );
                        },
                      ),
                      const Divider(),
                      ListTile(
                        leading: Icon(
                          Icons.person_add_alt_1_rounded,
                          color: colors.primary,
                        ),
                        title: const Text('Create Account'),
                        subtitle: const Text(
                          'Register with your name, email, and phone',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => RegisterScreen(
                                controller: controller,
                                isModal: true,
                              ),
                            ),
                          );
                        },
                      ),
                    ] else
                      ListTile(
                        leading: Icon(
                          Icons.logout_rounded,
                          color: colors.primary,
                        ),
                        title: const Text('Sign Out'),
                        subtitle: Text('Signed in as ${user.email}'),
                        onTap: () async {
                          await controller.signOutUser();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Signed out of your Mendora account.',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    const Divider(),
                    ListTile(
                      leading: Icon(
                        Icons.admin_panel_settings_outlined,
                        color: colors.primary,
                      ),
                      title: const Text('Admin Portal'),
                      subtitle: Text(
                        controller.canAccessAdminPanel
                            ? 'Signed in as ${controller.currentRole.label}'
                            : 'Role-based access • 2-factor admin login',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => controller.canAccessAdminPanel
                                ? AdminDashboardScreen(controller: controller)
                                : AdminLoginScreen(controller: controller),
                          ),
                        );
                      },
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(
                        Icons.slideshow_rounded,
                        color: colors.primary,
                      ),
                      title: const Text('Replay App Tour'),
                      subtitle: const Text(
                        'View the 3-screen introduction to Mendora features',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => OnboardingScreen(
                              controller: controller,
                              isReplay: true,
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(
                        Icons.restart_alt_rounded,
                        color: colors.error,
                      ),
                      title: const Text('Reset Demo Progress'),
                      subtitle: const Text(
                        'Restore default guides and sample work records',
                      ),
                      onTap: () => _confirmReset(context),
                    ),
                    const Divider(),
                    const ListTile(
                      leading: Icon(Icons.info_outline_rounded),
                      title: Text(AppConstants.appName),
                      subtitle: Text(
                        'Version ${AppConstants.appVersion} • ${AppConstants.appTagline}',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ServicePill extends StatelessWidget {
  const _ServicePill({required this.label, required this.connected});

  final String label;
  final bool connected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: connected ? const Color(0xFFECFDF3) : colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(
          color: connected
              ? const Color(0xFF067647).withValues(alpha: 0.3)
              : colors.outline,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            connected ? Icons.check_circle_rounded : Icons.cloud_queue_rounded,
            size: 13,
            color: connected ? const Color(0xFF067647) : colors.primary,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: connected ? const Color(0xFF067647) : colors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.white.withValues(alpha: 0.78),
          ),
        ),
      ],
    );
  }
}
