import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/formatters.dart';

class ProgressSummaryCard extends StatelessWidget {
  const ProgressSummaryCard({
    super.key,
    required this.completedCount,
    required this.inProgressCount,
    required this.totalMinutesLogged,
    required this.totalCostSaved,
    required this.completionRate,
    required this.onViewLog,
  });

  final int completedCount;
  final int inProgressCount;
  final int totalMinutesLogged;
  final double totalCostSaved;
  final double completionRate;
  final VoidCallback onViewLog;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final pct = (completionRate * 100).round();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md + 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colors.primary,
            Color.lerp(colors.primary, Colors.black, 0.16)!,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Repair Progress',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onPrimary.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$completedCount Completed • $inProgressCount Active',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colors.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onViewLog,
                style: TextButton.styleFrom(
                  foregroundColor: colors.onPrimary,
                  backgroundColor: colors.onPrimary.withValues(alpha: 0.16),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
                child: const Text('Work Log'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: LinearProgressIndicator(
              value: completionRate,
              minHeight: 8,
              backgroundColor: colors.onPrimary.withValues(alpha: 0.2),
              color: colors.onPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$pct% of tracked work finished',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onPrimary.withValues(alpha: 0.86),
                ),
              ),
              Text(
                '${Formatters.durationMinutes(totalMinutesLogged)} logged • ${Formatters.currency(totalCostSaved)} saved',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
