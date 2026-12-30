import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../data/models/repair_topic.dart';
import '../state/mendora_controller.dart';
import '../widgets/recommendation_card.dart';
import 'guide_detail_screen.dart';

class TopicDetailScreen extends StatelessWidget {
  const TopicDetailScreen({
    super.key,
    required this.controller,
    required this.topic,
  });

  final MendoraController controller;
  final RepairTopic topic;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final guides = controller.recommendationsForTopic(topic.id);

        return Scaffold(
          appBar: AppBar(title: Text(topic.name)),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: topic.accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(
                    color: topic.accentColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(topic.icon, color: topic.accentColor, size: 28),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            topic.subtitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: topic.accentColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(topic.overview, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        color: colors.secondary,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Key Safety Tip',
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              topic.safetyTip,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Essential Toolkit', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final tool in topic.essentialTools)
                    Chip(
                      avatar: Icon(
                        Icons.handyman_outlined,
                        size: 16,
                        color: topic.accentColor,
                      ),
                      label: Text(tool),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Common Symptoms', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final symptom in topic.commonSymptoms)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 18,
                        color: topic.accentColor,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(symptom, style: theme.textTheme.bodyMedium),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Step-by-Step Guides (${guides.length})',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              for (final guide in guides) ...[
                RecommendationCard(
                  recommendation: guide,
                  topic: topic,
                  status: controller.statusForRecommendation(guide.id),
                  isFavorite: controller.isGuideFavorite(guide.id),
                  averageRating: controller.guideAverageRating(guide.id),
                  ratingCount: controller.guideRatingCount(guide.id),
                  stepProgress: controller.stepProgressFor(guide),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => GuideDetailScreen(
                          controller: controller,
                          recommendation: guide,
                        ),
                      ),
                    );
                  },
                  onToggleSave: () =>
                      controller.toggleSaveRecommendation(guide),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        );
      },
    );
  }
}
