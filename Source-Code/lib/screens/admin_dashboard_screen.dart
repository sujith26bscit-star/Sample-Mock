import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/user_role.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';
import '../state/mendora_controller.dart';
import '../widgets/empty_state_view.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key, required this.controller});

  final MendoraController controller;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _userSearchController = TextEditingController();

  @override
  void dispose() {
    _userSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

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

        final colors = Theme.of(context).colorScheme;

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Admin Dashboard'),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Chip(
                    avatar: Icon(
                      Icons.verified_user_rounded,
                      size: 16,
                      color: colors.primary,
                    ),
                    label: Text(controller.currentRole.label),
                  ),
                ),
              ],
              bottom: TabBar(
                labelColor: colors.primary,
                unselectedLabelColor: colors.onSurfaceVariant,
                indicatorColor: colors.primary,
                indicatorWeight: 3,
                tabs: [
                  const Tab(text: 'Overview'),
                  Tab(text: 'Users (${controller.totalUsersCount})'),
                  Tab(
                    text:
                        'Catalog (${controller.recommendations.length + controller.localRepairs.length})',
                  ),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _OverviewTab(controller: controller),
                _UsersTab(
                  controller: controller,
                  searchController: _userSearchController,
                  onSearchChanged: () => setState(() {}),
                ),
                _CatalogTab(controller: controller),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.controller});

  final MendoraController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final role = controller.currentRole;
    final categoryStats = controller.recommendationsByCategory;
    final maxCategoryGuides = categoryStats.fold<int>(
      1,
      (prev, item) => item.guides > prev ? item.guides : prev,
    );
    final difficultyMap = controller.recommendationsByDifficulty;
    final totalGuides = controller.recommendations.length;
    final totalShops = controller.localRepairs.length;
    final verifiedRatio =
        totalShops == 0 ? 0.0 : controller.verifiedShopsCount / totalShops;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        // Executive platform health banner
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.royalBlue, AppColors.deepNavy],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PLATFORM ANALYTICS',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.78),
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${controller.activeUsersCount} Active Members • $totalGuides Guides',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _BannerMetric(
                      label: 'Avg Rating',
                      value: controller.averageGuideRatingAll.toStringAsFixed(1),
                    ),
                    _BannerMetric(
                      label: 'Likes',
                      value: '${controller.totalCommunityLikes}',
                    ),
                    _BannerMetric(
                      label: 'Comments',
                      value: '${controller.totalCommunityComments}',
                    ),
                    _BannerMetric(
                      label: 'Verified',
                      value: '${(verifiedRatio * 100).round()}%',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // 2x2 KPI grid
        Row(
          children: [
            Expanded(
              child: _AdminKpiCard(
                label: 'Total Users',
                value: '${controller.totalUsersCount}',
                subtitle: '${controller.suspendedUsersCount} suspended',
                icon: Icons.people_outline_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _AdminKpiCard(
                label: 'Staff Accounts',
                value: '${controller.moderatorAndAdminCount}',
                subtitle: 'Admins & moderators',
                icon: Icons.admin_panel_settings_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _AdminKpiCard(
                label: 'Verified Shops',
                value: '${controller.verifiedShopsCount}/$totalShops',
                subtitle: '${controller.unverifiedShopsCount} pending',
                icon: Icons.storefront_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _AdminKpiCard(
                label: 'Learning Tracks',
                value: '${controller.tutorials.length}',
                subtitle: '${controller.totalAvailableLessons} lessons',
                icon: Icons.school_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        // Recommendations by Category horizontal bar chart
        Text('Recommendations by Category', style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                for (var i = 0; i < categoryStats.length; i++) ...[
                  Builder(
                    builder: (_) {
                      final stat = categoryStats[i];
                      final ratio = stat.guides / maxCategoryGuides;
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: i < categoryStats.length - 1 ? 12 : 0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  stat.label,
                                  style: theme.textTheme.labelMedium,
                                ),
                                Text(
                                  '${stat.guides} guides • ${stat.shops} shops',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(AppRadii.pill),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 7,
                                backgroundColor: colors.primaryContainer,
                                color: colors.primary,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        // Difficulty distribution bar
        Text('Guide Difficulty Breakdown', style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  child: SizedBox(
                    height: 12,
                    child: Row(
                      children: [
                        for (final entry in difficultyMap.entries)
                          if (entry.value > 0)
                            Expanded(
                              flex: entry.value,
                              child: Container(
                                color: switch (entry.key) {
                                  RepairDifficulty.easy => AppColors.success,
                                  RepairDifficulty.moderate =>
                                    AppColors.royalBlue,
                                  RepairDifficulty.advanced => AppColors.warning,
                                },
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    for (final entry in difficultyMap.entries)
                      _LegendItem(
                        color: switch (entry.key) {
                          RepairDifficulty.easy => AppColors.success,
                          RepairDifficulty.moderate => AppColors.royalBlue,
                          RepairDifficulty.advanced => AppColors.warning,
                        },
                        label: '${entry.key.label}: ${entry.value}',
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (role.canViewAuditLog) ...[
          const SizedBox(height: 20),
          Text('Security Audit Log', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          Card(
            child: controller.auditLog.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Text('No audit events recorded yet.'),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < controller.auditLog.length; i++) ...[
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
                        if (i < controller.auditLog.length - 1) const Divider(),
                      ],
                    ],
                  ),
          ),
        ],
        const SizedBox(height: 18),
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
    );
  }
}

class _UsersTab extends StatelessWidget {
  const _UsersTab({
    required this.controller,
    required this.searchController,
    required this.onSearchChanged,
  });

  final MendoraController controller;
  final TextEditingController searchController;
  final VoidCallback onSearchChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final query = searchController.text.trim().toLowerCase();
    final users = controller.managedUsers.where((u) {
      if (query.isEmpty) return true;
      return u.name.toLowerCase().contains(query) ||
          u.email.toLowerCase().contains(query) ||
          u.role.label.toLowerCase().contains(query);
    }).toList();
    final canManage = controller.currentRole.canManageCatalog;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        TextField(
          controller: searchController,
          onChanged: (_) => onSearchChanged(),
          decoration: InputDecoration(
            hintText: 'Search users by name, email, or role...',
            prefixIcon: Icon(Icons.search_rounded, color: colors.primary),
            suffixIcon: query.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      searchController.clear();
                      onSearchChanged();
                    },
                    icon: const Icon(Icons.close_rounded),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 12),
        for (final user in users) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: user.isActive
                            ? colors.primaryContainer
                            : AppColors.dangerSoft,
                        child: Text(
                          user.name.isNotEmpty ? user.name[0] : 'M',
                          style: TextStyle(
                            color: user.isActive
                                ? colors.primary
                                : AppColors.danger,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.name, style: theme.textTheme.titleSmall),
                            Text(user.email, style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: user.isActive
                              ? AppColors.successSoft
                              : AppColors.dangerSoft,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Text(
                          user.isActive ? 'Active' : 'Suspended',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: user.isActive
                                ? AppColors.success
                                : AppColors.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        '${user.fixesCompleted} fixes • Joined ${user.joinedLabel}',
                        style: theme.textTheme.bodySmall,
                      ),
                      const Spacer(),
                      if (canManage) ...[
                        DropdownButton<UserRole>(
                          value: user.role,
                          underline: const SizedBox.shrink(),
                          isDense: true,
                          items: [
                            for (final r in UserRole.values)
                              DropdownMenuItem(value: r, child: Text(r.label)),
                          ],
                          onChanged: (nextRole) {
                            if (nextRole != null) {
                              controller.updateManagedUserRole(
                                user.id,
                                nextRole,
                              );
                            }
                          },
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () =>
                              controller.toggleManagedUserActive(user.id),
                          child: Text(user.isActive ? 'Suspend' : 'Activate'),
                        ),
                      ] else
                        Text(
                          user.role.label,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _CatalogTab extends StatelessWidget {
  const _CatalogTab({required this.controller});

  final MendoraController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final role = controller.currentRole;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text('Shop Verification Queue', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < controller.localRepairs.length; i++) ...[
                Builder(
                  builder: (_) {
                    final shop = controller.localRepairs[i];
                    return SwitchListTile(
                      value: shop.isVerified,
                      onChanged: role.canVerifyShops
                          ? (_) => controller.toggleShopVerification(shop.id)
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
                        '${shop.neighborhood} • ${shop.rating.toStringAsFixed(1)}★ • ${shop.isVerified ? 'Verified' : 'Pending'}',
                      ),
                    );
                  },
                ),
                if (i < controller.localRepairs.length - 1) const Divider(),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Repair Guides Catalog (${controller.recommendations.length})',
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < controller.recommendations.length; i++) ...[
                Builder(
                  builder: (_) {
                    final rec = controller.recommendations[i];
                    final topic = controller.topicById(rec.topicId);
                    final avg = controller.guideAverageRating(rec.id);
                    final likes = controller.guideLikeCount(rec.id);
                    return ListTile(
                      leading: Icon(topic.icon, color: colors.primary),
                      title: Text(
                        rec.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${topic.name} • ${avg.toStringAsFixed(1)}★ • $likes likes',
                      ),
                      trailing: role.canManageCatalog
                          ? IconButton(
                              tooltip: 'Remove guide',
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: AppColors.danger,
                              ),
                              onPressed: () =>
                                  controller.removeGuideFromCatalog(rec.id),
                            )
                          : null,
                    );
                  },
                ),
                if (i < controller.recommendations.length - 1) const Divider(),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _BannerMetric extends StatelessWidget {
  const _BannerMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _AdminKpiCard extends StatelessWidget {
  const _AdminKpiCard({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
  });

  final String label;
  final String value;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 17, color: colors.primary),
            ),
            const SizedBox(height: 8),
            Text(value, style: theme.textTheme.titleLarge),
            Text(label, style: theme.textTheme.labelMedium),
            Text(subtitle, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
