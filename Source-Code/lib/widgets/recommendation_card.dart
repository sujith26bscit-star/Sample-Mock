import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/formatters.dart';
import '../data/models/repair_recommendation.dart';
import '../data/models/repair_topic.dart';
import 'difficulty_chip.dart';
import 'star_rating_bar.dart';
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
    this.isFavorite,
    this.averageRating,
    this.ratingCount,
  });

  final RepairRecommendation recommendation;
  final RepairTopic topic;
  final RepairStatus? status;
  final bool? isFavorite;
  final double? averageRating;
  final int? ratingCount;
  final double stepProgress;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSaved = isFavorite ?? (status == RepairStatus.saved);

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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: topic.accentColor.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Icon(topic.icon, color: topic.accentColor, size: 21),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          topic.name.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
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
                    tooltip: isSaved
                        ? 'Remove from favorites'
                        : 'Save to favorites',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      isSaved
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isSaved
                          ? const Color(0xFFE11D48)
                          : colors.onSurfaceVariant,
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
                          backgroundColor: colors.primaryContainer,
                          color: colors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${(stepProgress * 100).round()}% done',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Divider(color: colors.outlineVariant),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DifficultyBadge(difficulty: recommendation.difficulty),
                  if (recommendation.tags.contains('community'))
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Text(
                        'Community',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: colors.primary,
                        ),
                      ),
                    ),
                  if (averageRating != null && ratingCount != null)
                    RatingSummaryBadge(
                      rating: averageRating!,
                      reviewCount: ratingCount!,
                    ),
                  _MetaPill(
                    icon: Icons.schedule_rounded,
                    label: Formatters.durationMinutes(
                      recommendation.estimatedMinutes,
                    ),
                  ),
                  _MetaPill(
                    icon: Icons.savings_outlined,
                    label:
                        'Save ~${Formatters.currency(recommendation.estimatedSavings)}',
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
        Icon(icon, size: 14, color: colors.primary.withValues(alpha: 0.78)),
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
