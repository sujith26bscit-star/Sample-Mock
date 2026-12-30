import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../state/mendora_controller.dart';
import '../widgets/topic_card.dart';
import 'topic_detail_screen.dart';

class TopicsScreen extends StatelessWidget {
  const TopicsScreen({super.key, required this.controller});

  final MendoraController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final topics = controller.topics;

        return SafeArea(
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
                      Text('Repair Topics', style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      Text(
                        'Topic-specific toolkits, safety guidance, and step-by-step manuals.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(AppSpacing.md),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.94,
                  ),
                  itemCount: topics.length,
                  itemBuilder: (context, index) {
                    final topic = topics[index];
                    final guides = controller.recommendationsForTopic(topic.id);
                    final completed = guides
                        .where(
                          (g) =>
                              controller.statusForRecommendation(g.id) ==
                              RepairStatus.completed,
                        )
                        .length;
                    return TopicCard(
                      topic: topic,
                      guideCount: guides.length,
                      completedCount: completed,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => TopicDetailScreen(
                              controller: controller,
                              topic: topic,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
