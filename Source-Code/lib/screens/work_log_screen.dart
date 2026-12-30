import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/formatters.dart';
import '../core/utils/report_exporter.dart';
import '../data/models/work_record.dart';
import '../state/mendora_controller.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/savings_breakdown_card.dart';
import '../widgets/status_badge.dart';
import 'add_work_sheet.dart';
import 'guide_detail_screen.dart';

class WorkLogScreen extends StatefulWidget {
  const WorkLogScreen({super.key, required this.controller});

  final MendoraController controller;

  @override
  State<WorkLogScreen> createState() => _WorkLogScreenState();
}

class _WorkLogScreenState extends State<WorkLogScreen> {
  RepairStatus? _statusFilter;

  Future<void> _openAddSheet({WorkRecord? existing}) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => AddWorkSheet(
        controller: widget.controller,
        existing: existing,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final records = controller.workRecords.where((record) {
          if (_statusFilter == null) return true;
          return record.status == _statusFilter;
        }).toList();

        return Scaffold(
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.sm,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Work Log',
                              style: theme.textTheme.headlineSmall,
                            ),
                            TextButton.icon(
                              onPressed: () async {
                                final text = ReportExporter.buildWorkSummaryText(
                                  controller.workRecords,
                                );
                                await Clipboard.setData(
                                  ClipboardData(text: text),
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Copied work log summary to clipboard.',
                                      ),
                                    ),
                                  );
                                }
                              },
                              icon: const Icon(Icons.copy_rounded, size: 16),
                              label: const Text('Export'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Track completed fixes, active projects, and saved guides.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: _StatMiniTile(
                                label: 'Completed',
                                value: '${controller.completedCount}',
                                icon: Icons.check_circle_outline_rounded,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatMiniTile(
                                label: 'In Progress',
                                value: '${controller.inProgressCount}',
                                icon: Icons.timelapse_rounded,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatMiniTile(
                                label: 'Saved',
                                value: Formatters.currency(
                                  controller.totalCostSaved,
                                ),
                                icon: Icons.savings_outlined,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SavingsBreakdownCard(
                          controller: controller,
                          records: controller.workRecords,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ChoiceChip(
                                label: const Text('All'),
                                selected: _statusFilter == null,
                                onSelected: (_) =>
                                    setState(() => _statusFilter = null),
                              ),
                              const SizedBox(width: 8),
                              for (final status in RepairStatus.values) ...[
                                ChoiceChip(
                                  label: Text(status.label),
                                  selected: _statusFilter == status,
                                  onSelected: (_) =>
                                      setState(() => _statusFilter = status),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (records.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyStateView(
                      icon: Icons.assignment_outlined,
                      title: 'No work items here',
                      message:
                          'Log a custom repair or start a guide from Home to track progress.',
                      actionLabel: 'Log Repair',
                      onAction: () => _openAddSheet(),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      96,
                    ),
                    sliver: SliverList.separated(
                      itemCount: records.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final record = records[index];
                        final topic = controller.topicById(record.topicId);
                        return _WorkRecordCard(
                          record: record,
                          topicName: topic.name,
                          topicIcon: topic.icon,
                          topicColor: topic.accentColor,
                          onTap: () {
                            final recId = record.recommendationId;
                            final linked = recId != null
                                ? controller.recommendationById(recId)
                                : null;
                            if (linked != null) {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => GuideDetailScreen(
                                    controller: controller,
                                    recommendation: linked,
                                  ),
                                ),
                              );
                            } else {
                              _openAddSheet(existing: record);
                            }
                          },
                          onEdit: () => _openAddSheet(existing: record),
                          onStatusChanged: (status) =>
                              controller.updateWorkStatus(record.id, status),
                          onDelete: () {
                            controller.deleteWorkRecord(record.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Removed "${record.title}".'),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddSheet(),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Log Repair'),
          ),
        );
      },
    );
  }
}

class _StatMiniTile extends StatelessWidget {
  const _StatMiniTile({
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 17, color: colors.primary),
            ),
            const SizedBox(height: 8),
            Text(value, style: theme.textTheme.titleMedium),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _WorkRecordCard extends StatelessWidget {
  const _WorkRecordCard({
    required this.record,
    required this.topicName,
    required this.topicIcon,
    required this.topicColor,
    required this.onTap,
    required this.onEdit,
    required this.onStatusChanged,
    required this.onDelete,
  });

  final WorkRecord record;
  final String topicName;
  final IconData topicIcon;
  final Color topicColor;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final ValueChanged<RepairStatus> onStatusChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: topicColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    child: Icon(topicIcon, color: topicColor, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$topicName • ${Formatters.relativeDate(record.updatedAt)}',
                          style: theme.textTheme.labelSmall,
                        ),
                        Text(
                          record.title,
                          style: theme.textTheme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Work actions',
                    onSelected: (value) {
                      if (value == 'edit') {
                        onEdit();
                      } else if (value == 'delete') {
                        onDelete();
                      } else if (value == 'complete') {
                        onStatusChanged(RepairStatus.completed);
                      } else if (value == 'progress') {
                        onStatusChanged(RepairStatus.inProgress);
                      }
                    },
                    itemBuilder: (_) => [
                      if (record.status != RepairStatus.completed)
                        const PopupMenuItem(
                          value: 'complete',
                          child: Text('Mark Completed'),
                        ),
                      if (record.status != RepairStatus.inProgress)
                        const PopupMenuItem(
                          value: 'progress',
                          child: Text('Move to In Progress'),
                        ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit Details'),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                    ],
                  ),
                ],
              ),
              if (record.notes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  record.notes,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusBadge(status: record.status, compact: true),
                  Text(
                    Formatters.durationMinutes(record.durationMinutes),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (record.costSaved > 0)
                    Text(
                      'Saved ${Formatters.currency(record.costSaved)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
