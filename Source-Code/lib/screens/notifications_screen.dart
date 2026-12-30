import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';
import '../data/models/app_notification.dart';
import '../state/mendora_controller.dart';
import '../widgets/empty_state_view.dart';
import 'guide_detail_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, required this.controller});

  final MendoraController controller;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _unreadOnly = false;

  (IconData icon, Color color) _metaForType(
    NotificationType type,
    ColorScheme colors,
  ) {
    return switch (type) {
      NotificationType.repairTip => (
          Icons.lightbulb_outline_rounded,
          colors.primary,
        ),
      NotificationType.shopUpdate => (
          Icons.storefront_outlined,
          const Color(0xFF0E7490),
        ),
      NotificationType.community => (
          Icons.forum_outlined,
          const Color(0xFF1D4ED8),
        ),
      NotificationType.milestone => (
          Icons.workspace_premium_outlined,
          AppColors.success,
        ),
      NotificationType.reminder => (
          Icons.alarm_rounded,
          AppColors.warning,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final items = controller.notifications.where((n) {
          if (_unreadOnly && n.isRead) return false;
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
            actions: [
              if (controller.unreadNotificationCount > 0)
                TextButton(
                  onPressed: controller.markAllNotificationsRead,
                  child: const Text('Mark all read'),
                ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: Column(
                    children: [
                      // FCM status banner
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.outline),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              controller.isFirebaseMessagingReady
                                  ? Icons.notifications_active_rounded
                                  : Icons.cloud_queue_rounded,
                              size: 18,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                controller.isFirebaseMessagingReady
                                    ? 'Live push notifications active via Firebase Cloud Messaging (mendora_repairs).'
                                    : 'Firebase Messaging ready • Tap “Test Push” to preview real-time alerts.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onPrimaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: controller.pushNotificationsEnabled
                                  ? controller.simulateIncomingNotification
                                  : null,
                              child: const Text('Test Push'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          ChoiceChip(
                            label: Text(
                              'All (${controller.notifications.length})',
                            ),
                            selected: !_unreadOnly,
                            onSelected: (_) =>
                                setState(() => _unreadOnly = false),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text(
                              'Unread (${controller.unreadNotificationCount})',
                            ),
                            selected: _unreadOnly,
                            onSelected: (_) =>
                                setState(() => _unreadOnly = true),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: items.isEmpty
                      ? EmptyStateView(
                          icon: Icons.notifications_none_rounded,
                          title: _unreadOnly
                              ? 'You’re all caught up!'
                              : 'No notifications yet',
                          message: _unreadOnly
                              ? 'No unread alerts right now.'
                              : 'Repair tips, replies, and local shop updates will appear here in real time.',
                          actionLabel: _unreadOnly ? 'Show All' : null,
                          onAction: _unreadOnly
                              ? () => setState(() => _unreadOnly = false)
                              : null,
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            final meta = _metaForType(item.type, colors);
                            return Dismissible(
                              key: ValueKey(item.id),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) =>
                                  controller.deleteNotification(item.id),
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                decoration: BoxDecoration(
                                  color: AppColors.dangerSoft,
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.md),
                                ),
                                child: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppColors.danger,
                                ),
                              ),
                              child: Card(
                                color: item.isRead
                                    ? null
                                    : colors.primaryContainer
                                        .withValues(alpha: 0.45),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () {
                                    controller.markNotificationRead(item.id);
                                    final guideId = item.targetGuideId;
                                    if (guideId != null) {
                                      final guide = controller
                                          .recommendationById(guideId);
                                      if (guide != null) {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => GuideDetailScreen(
                                              controller: controller,
                                              recommendation: guide,
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: meta.$2
                                                .withValues(alpha: 0.14),
                                            borderRadius:
                                                BorderRadius.circular(11),
                                          ),
                                          child: Icon(
                                            meta.$1,
                                            color: meta.$2,
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      item.title,
                                                      style: theme
                                                          .textTheme.titleSmall
                                                          ?.copyWith(
                                                        fontWeight: item.isRead
                                                            ? FontWeight.w600
                                                            : FontWeight.w800,
                                                      ),
                                                    ),
                                                  ),
                                                  if (!item.isRead)
                                                    Container(
                                                      width: 8,
                                                      height: 8,
                                                      decoration: BoxDecoration(
                                                        color: colors.primary,
                                                        shape: BoxShape.circle,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                item.body,
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                  color: colors.onSurface,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                Formatters.relativeDate(
                                                  item.timestamp,
                                                ),
                                                style: theme
                                                    .textTheme.labelSmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
