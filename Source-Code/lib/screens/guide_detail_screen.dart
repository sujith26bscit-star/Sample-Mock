import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';
import '../data/models/repair_recommendation.dart';
import '../state/mendora_controller.dart';
import '../widgets/comments_section.dart';
import '../widgets/difficulty_chip.dart';
import '../widgets/star_rating_bar.dart';
import '../widgets/status_badge.dart';

class GuideDetailScreen extends StatelessWidget {
  const GuideDetailScreen({
    super.key,
    required this.controller,
    required this.recommendation,
  });

  final MendoraController controller;
  final RepairRecommendation recommendation;

  Future<void> _showCompleteDialog(BuildContext context) async {
    final durationController = TextEditingController(
      text: recommendation.estimatedMinutes.toString(),
    );
    final notesController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Mark Repair Complete'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: durationController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Time spent (minutes)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Replacement parts, observations, follow-ups...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Save Completed'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final parsedMinutes =
          int.tryParse(durationController.text.trim()) ??
              recommendation.estimatedMinutes;
      controller.completeRepair(
        recommendation,
        durationMinutes: parsedMinutes.clamp(1, 999),
        notes: notesController.text,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logged "${recommendation.title}" as completed.'),
          ),
        );
      }
    }

    durationController.dispose();
    notesController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;
        final topic = controller.topicById(recommendation.topicId);
        final status = controller.statusForRecommendation(recommendation.id);
        final isSaved = controller.isGuideFavorite(recommendation.id);
        final isLiked = controller.isGuideLiked(recommendation.id);
        final likeCount = controller.guideLikeCount(recommendation.id);
        final checkedTools = controller.checkedToolsFor(recommendation.id);
        final doneSteps = controller.completedStepsFor(recommendation.id);
        final progress = controller.stepProgressFor(recommendation);

        return Scaffold(
          appBar: AppBar(
            title: Text(topic.name),
            actions: [
              TextButton.icon(
                onPressed: () => controller.toggleLikeGuide(recommendation.id),
                icon: Icon(
                  isLiked ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
                  size: 18,
                  color: isLiked ? colors.primary : colors.onSurfaceVariant,
                ),
                label: Text(
                  '$likeCount',
                  style: TextStyle(
                    color: isLiked ? colors.primary : colors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip:
                    isSaved ? 'Remove from favorites' : 'Save to favorites',
                onPressed: () =>
                    controller.toggleSaveRecommendation(recommendation),
                icon: Icon(
                  isSaved
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isSaved ? const Color(0xFFE11D48) : null,
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              104,
            ),
            children: [
              Text(
                recommendation.title,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                recommendation.summary,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DifficultyBadge(difficulty: recommendation.difficulty),
                  Chip(
                    avatar: const Icon(Icons.schedule_rounded, size: 16),
                    label: Text(
                      Formatters.durationMinutes(
                        recommendation.estimatedMinutes,
                      ),
                    ),
                  ),
                  Chip(
                    avatar: const Icon(Icons.savings_outlined, size: 16),
                    label: Text(
                      'Save ~${Formatters.currency(recommendation.estimatedSavings)}',
                    ),
                  ),
                  if (status != null) StatusBadge(status: status),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (controller.safetyRemindersEnabled &&
                  recommendation.safetyNotes.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF423213)
                        : AppColors.warningSoft,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    border: Border.all(
                      color: (isDark
                              ? const Color(0xFFF0C26D)
                              : AppColors.warning)
                          .withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.health_and_safety_outlined,
                            size: 20,
                            color: isDark
                                ? const Color(0xFFF0C26D)
                                : AppColors.warning,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Safety Precautions (${recommendation.safetyLevel.label})',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: isDark
                                  ? const Color(0xFFF0C26D)
                                  : AppColors.warning,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (final note in recommendation.safetyNotes)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '• $note',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      if (recommendation.safetyLevel == SafetyLevel.high) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.priority_high_rounded,
                              size: 16,
                              color: AppColors.danger,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'High-risk repair: stop and contact a licensed pro if unsure.',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.danger,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              Text('Tools Checklist', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < recommendation.tools.length; i++) ...[
                      CheckboxListTile(
                        value: checkedTools.contains(recommendation.tools[i]),
                        onChanged: (_) => controller.toggleTool(
                          recommendation.id,
                          recommendation.tools[i],
                        ),
                        title: Text(recommendation.tools[i]),
                        controlAffinity: ListTileControlAffinity.leading,
                        dense: true,
                      ),
                      if (i < recommendation.tools.length - 1) const Divider(),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Materials Needed', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final material in recommendation.materials)
                    Chip(label: Text(material)),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Step-by-Step Guide', style: theme.textTheme.titleLarge),
                  Text(
                    '${doneSteps.length}/${recommendation.steps.length}',
                    style: theme.textTheme.labelLarge,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.pill),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  backgroundColor: colors.surfaceContainerHigh,
                  color: status == RepairStatus.completed
                      ? colors.tertiary
                      : colors.primary,
                ),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < recommendation.steps.length; i++) ...[
                _StepCard(
                  index: i + 1,
                  title: recommendation.steps[i].title,
                  instruction: recommendation.steps[i].instruction,
                  tip: recommendation.steps[i].tip,
                  estimatedMinutes: recommendation.steps[i].estimatedMinutes,
                  isDone: doneSteps.contains(recommendation.steps[i].id),
                  onToggle: () => controller.toggleStep(
                    recommendation,
                    recommendation.steps[i].id,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: AppSpacing.lg),
              _GuideRatingCard(
                controller: controller,
                guideId: recommendation.id,
              ),
              const SizedBox(height: AppSpacing.lg),
              CommentsSection(
                controller: controller,
                guideId: recommendation.id,
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(top: BorderSide(color: colors.outline)),
              ),
              child: Row(
                children: [
                  if (status != RepairStatus.inProgress &&
                      status != RepairStatus.completed) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          controller.startRepair(recommendation);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Repair added to In Progress.'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Start'),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: status == RepairStatus.completed
                          ? null
                          : () => _showCompleteDialog(context),
                      icon: Icon(
                        status == RepairStatus.completed
                            ? Icons.check_circle_rounded
                            : Icons.task_alt_rounded,
                      ),
                      label: Text(
                        status == RepairStatus.completed
                            ? 'Completed'
                            : 'Mark Complete',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GuideRatingCard extends StatelessWidget {
  const _GuideRatingCard({
    required this.controller,
    required this.guideId,
  });

  final MendoraController controller;
  final String guideId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final avg = controller.guideAverageRating(guideId);
    final count = controller.guideRatingCount(guideId);
    final myStars = controller.userGuideRating(guideId) ?? 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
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
                        'Rate This Guide',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        StarRatingBar.labelFor(myStars),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: myStars > 0
                              ? colors.primary
                              : colors.onSurfaceVariant,
                          fontWeight:
                              myStars > 0 ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: RatingSummaryBadge(
                    rating: avg,
                    reviewCount: count,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StarRatingBar(
                  rating: myStars,
                  onRate: (stars) {
                    controller.rateGuide(guideId, stars);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Thanks! You rated this guide $stars/5.',
                        ),
                      ),
                    );
                  },
                ),
                if (myStars > 0)
                  TextButton(
                    onPressed: () => controller.clearGuideRating(guideId),
                    child: const Text('Clear'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.index,
    required this.title,
    required this.instruction,
    required this.estimatedMinutes,
    required this.isDone,
    required this.onToggle,
    this.tip,
  });

  final int index;
  final String title;
  final String instruction;
  final String? tip;
  final int estimatedMinutes;
  final bool isDone;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      color: isDone ? colors.primaryContainer.withValues(alpha: 0.45) : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isDone ? colors.primary : colors.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: isDone
                    ? Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: colors.onPrimary,
                      )
                    : Text(
                        '$index',
                        style: theme.textTheme.labelMedium,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              decoration: isDone
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                        ),
                        Text(
                          '${estimatedMinutes}m',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      instruction,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    if (tip != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lightbulb_outline_rounded,
                            size: 16,
                            color: colors.secondary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              tip!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.secondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
