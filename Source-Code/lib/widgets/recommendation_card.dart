import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/formatters.dart';
import '../data/models/repair_recommendation.dart';
import '../data/models/repair_topic.dart';
import 'difficulty_chip.dart';
import 'status_badge.dart';

class RecommendationCard extends StatelessWidget {
  const RecommendationCard({
    super.key,
    required this.recommendation,
    required this.topic,
    required this.stepProgress,
    required this.onTap,
    required this.onToggleSave,
    this.status,
  });

  final RepairRecommendation recommendation;
  final RepairTopic topic;
  final RepairStatus? status;
  final double stepProgress;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSaved = status == RepairStatus.saved;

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
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: topic.accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    child: Icon(topic.icon, color: topic.accentColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          topic.name,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: topic.accentColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          recommendation.title,
                          style: theme.textTheme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onToggleSave,
                    tooltip: isSaved ? 'Remove bookmark' : 'Save guide',
                    icon: Icon(
                      isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      color: isSaved ? colors.primary : colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                recommendation.summary,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (stepProgress > 0 && status != RepairStatus.completed) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        child: LinearProgressIndicator(
                          value: stepProgress,
                          minHeight: 6,
                          backgroundColor: colors.surfaceContainerHigh,
                          color: colors.secondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${(stepProgress * 100).round()}% done',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.secondary,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DifficultyBadge(difficulty: recommendation.difficulty),
                  _MetaPill(
                    icon: Icons.schedule_rounded,
                    label: Formatters.durationMinutes(
                      recommendation.estimatedMinutes,
                    ),
                  ),
                  _MetaPill(
                    icon: Icons.savings_outlined,
                    label: 'Save ~${Formatters.currency(recommendation.estimatedSavings)}',
                  ),
                  if (status != null) StatusBadge(status: status!, compact: true),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: colors.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
