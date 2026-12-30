import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/formatters.dart';
import '../state/mendora_controller.dart';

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

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text('Profile & Settings', style: theme.textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: colors.primaryContainer,
                            child: Icon(
                              Icons.handyman_rounded,
                              color: colors.primary,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Home Maintainer',
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  '${controller.experienceLevel.label} level • Offline-ready',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      const Divider(),
                      const SizedBox(height: 12),
                      Row(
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
                    ],
                  ),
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

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(value, style: theme.textTheme.titleLarge),
        const SizedBox(height: 2),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
