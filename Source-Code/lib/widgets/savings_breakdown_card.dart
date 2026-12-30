import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/formatters.dart';
import '../data/models/work_record.dart';
import '../state/mendora_controller.dart';

class SavingsBreakdownCard extends StatelessWidget {
  const SavingsBreakdownCard({
    super.key,
    required this.controller,
    required this.records,
  });

  final MendoraController controller;
  final List<WorkRecord> records;

  @override
  Widget build(BuildContext context) {
    final completed = records
        .where((r) => r.status == RepairStatus.completed && r.costSaved > 0)
        .toList();
    if (completed.isEmpty) return const SizedBox.shrink();

    final totalsByTopic = <String, double>{};
    for (final record in completed) {
      totalsByTopic[record.topicId] =
          (totalsByTopic[record.topicId] ?? 0) + record.costSaved;
    }

    final entries = totalsByTopic.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxSaved = entries.first.value;
    final totalSaved = entries.fold<double>(0, (sum, e) => sum + e.value);

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'DIY Savings Breakdown',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${Formatters.currency(totalSaved)} total',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < entries.length; i++) ...[
              Builder(
                builder: (_) {
                  final topic = controller.topicById(entries[i].key);
                  final ratio = entries[i].value / maxSaved;
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: i < entries.length - 1 ? 10 : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(topic.name, style: theme.textTheme.bodySmall),
                            Text(
                              Formatters.currency(entries[i].value),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 6,
                            backgroundColor: colors.primaryContainer,
                            color: topic.accentColor,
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
    );
  }
}
