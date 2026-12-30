import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../state/mendora_controller.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/topic_card.dart';
import 'diagnostic_screen.dart';
import 'learning_hub_screen.dart';
import 'topic_detail_screen.dart';

class TopicsScreen extends StatefulWidget {
  const TopicsScreen({super.key, required this.controller});

  final MendoraController controller;

  @override
  State<TopicsScreen> createState() => _TopicsScreenState();
}

class _TopicsScreenState extends State<TopicsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final query = _searchController.text.trim().toLowerCase();
        final topics = controller.topics.where((topic) {
          if (query.isEmpty) return true;
          return topic.name.toLowerCase().contains(query) ||
              topic.subtitle.toLowerCase().contains(query) ||
              topic.overview.toLowerCase().contains(query) ||
              topic.commonSymptoms.any((s) => s.toLowerCase().contains(query)) ||
              topic.essentialTools.any((t) => t.toLowerCase().contains(query));
        }).toList();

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
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Learning Hub banner
                      Card(
                        color: colors.primaryContainer,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => LearningHubScreen(
                                  controller: controller,
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: colors.primary,
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: const Icon(
                                    Icons.school_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Tutorials & Learning Hub',
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          color: colors.onPrimaryContainer,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '${controller.tutorials.length} tracks • ${controller.totalCompletedLessons}/${controller.totalAvailableLessons} lessons done',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 16,
                                  color: colors.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          leading: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.troubleshoot_rounded,
                              color: colors.primary,
                            ),
                          ),
                          title: const Text('Quick Diagnostic Finder'),
                          subtitle: const Text(
                            'Pick a symptom to jump straight to the right repair guide',
                          ),
                          trailing: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: colors.primary,
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    DiagnosticScreen(controller: controller),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Search categories, symptoms, or tools...',
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: colors.primary,
                          ),
                          suffixIcon: query.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Clear search',
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                )
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (topics.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyStateView(
                    icon: Icons.category_outlined,
                    title: 'No matching categories',
                    message:
                        'Try searching for mobile, laptop, vehicle, electrical, or plumbing.',
                    actionLabel: 'Clear Search',
                    onAction: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.94,
                    ),
                    itemCount: topics.length,
                    itemBuilder: (context, index) {
                      final topic = topics[index];
                      final guides =
                          controller.recommendationsForTopic(topic.id);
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
