import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/user_role.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';
import '../state/mendora_controller.dart';
import '../widgets/empty_state_view.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key, required this.controller});

  final MendoraController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (!controller.canAccessAdminPanel) {
          return Scaffold(
            appBar: AppBar(title: const Text('Admin Portal')),
            body: EmptyStateView(
              icon: Icons.gpp_bad_outlined,
              title: 'Access Denied',
              message:
                  'Your current role (${controller.currentRole.label}) does not have permission to view the Admin Portal.',
              actionLabel: 'Go Back',
              onAction: () => Navigator.of(context).pop(),
            ),
          );
        }

        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final role = controller.currentRole;
        final unverifiedCount =
            controller.localRepairs.where((s) => !s.isVerified).length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Admin Console'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Chip(
                  avatar: Icon(
                    Icons.verified_user_rounded,
                    size: 16,
                    color: colors.primary,
                  ),
                  label: Text(role.label),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                // KPI row
                Row(
                  children: [
                    Expanded(
                      child: _AdminKpiCard(
                        label: 'Guides',
                        value: '${controller.recommendations.length}',
                        icon: Icons.menu_book_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _AdminKpiCard(
                        label: 'Local Shops',
                        value: '${controller.localRepairs.length}',
                        icon: Icons.storefront_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _AdminKpiCard(
                        label: 'Unverified',
                        value: '$unverifiedCount',
                        icon: Icons.pending_actions_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Shop Verification Queue',
                    style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      for (var i = 0;
                          i < controller.localRepairs.length;
                          i++) ...[
                        Builder(
                          builder: (_) {
                            final shop = controller.localRepairs[i];
                            return SwitchListTile(
                              value: shop.isVerified,
                              onChanged: role.canVerifyShops
                                  ? (_) =>
                                      controller.toggleShopVerification(shop.id)
                                  : null,
                              secondary: Icon(
                                shop.isVerified
                                    ? Icons.verified_rounded
                                    : Icons.storefront_outlined,
                                color: shop.isVerified
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                              ),
                              title: Text(shop.name),
                              subtitle: Text(
                                '${shop.neighborhood} • ${shop.isVerified ? 'Verified' : 'Pending Review'}',
                              ),
                            );
                          },
                        ),
                        if (i < controller.localRepairs.length - 1)
                          const Divider(),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text('Role Permissions Matrix',
                    style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < UserRole.values.length; i++) ...[
                        Builder(
                          builder: (_) {
                            final r = UserRole.values[i];
                            final active = r == role;
                            return ListTile(
                              leading: Icon(
                                active
                                    ? Icons.check_circle_rounded
                                    : Icons.shield_outlined,
                                color: active
                                    ? AppColors.success
                                    : colors.onSurfaceVariant,
                              ),
                              title: Text(
                                r.label,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: active
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(r.description),
                              trailing: active
                                  ? const Text(
                                      'Active',
                                      style: TextStyle(
                                        color: AppColors.success,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    )
                                  : null,
                            );
                          },
                        ),
                        if (i < UserRole.values.length - 1) const Divider(),
                      ],
                    ],
                  ),
                ),
                if (role.canViewAuditLog) ...[
                  const SizedBox(height: 20),
                  Text('Security Audit Log', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Card(
                    child: controller.auditLog.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(AppSpacing.md),
                            child: Text('No audit events recorded yet.'),
                          )
                        : Column(
                            children: [
                              for (var i = 0;
                                  i < controller.auditLog.length;
                                  i++) ...[
                                Builder(
                                  builder: (_) {
                                    final event = controller.auditLog[i];
                                    return ListTile(
                                      leading: Icon(
                                        event.isWarning
                                            ? Icons.warning_amber_rounded
                                            : Icons.history_rounded,
                                        color: event.isWarning
                                            ? AppColors.danger
                                            : colors.primary,
                                      ),
                                      title: Text(event.action),
                                      subtitle: Text(
                                        '${event.actorEmail} • ${Formatters.relativeDate(event.timestamp)}',
                                      ),
                                    );
                                  },
                                ),
                                if (i < controller.auditLog.length - 1)
                                  const Divider(),
                              ],
                            ],
                          ),
                  ),
                ],
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () async {
                    await controller.signOutUser();
                    if (context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Sign Out of Admin Portal'),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AdminKpiCard extends StatelessWidget {
  const _AdminKpiCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: colors.primary),
            const SizedBox(height: 6),
            Text(value, style: theme.textTheme.titleLarge),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
