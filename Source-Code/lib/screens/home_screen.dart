import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../state/mendora_controller.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/progress_summary_card.dart';
import '../widgets/recommendation_card.dart';
import 'guide_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenWorkLog,
    required this.onOpenTopics,
  });

  final MendoraController controller;
  final VoidCallback onOpenWorkLog;
  final VoidCallback onOpenTopics;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
        final recommendations = controller.filteredRecommendations;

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
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: colors.primary,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: colors.primary.withValues(alpha: 0.22),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.build_circle_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppConstants.appName,
                                  style: theme.textTheme.headlineSmall,
                                ),
                                Text(
                                  'Professional repair assistant',
                                  style: theme.textTheme.bodySmall,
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
                              borderRadius: BorderRadius.circular(AppRadii.pill),
                              border: Border.all(
                                color: colors.outline,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified_outlined,
                                  size: 14,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${controller.recommendations.length} guides',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ProgressSummaryCard(
                        completedCount: controller.completedCount,
                        inProgressCount: controller.inProgressCount,
                        totalMinutesLogged: controller.totalMinutesLogged,
                        totalCostSaved: controller.totalCostSaved,
                        completionRate: controller.completionRate,
                        onViewLog: widget.onOpenWorkLog,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        controller: _searchController,
                        onChanged: controller.setSearchQuery,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Search faucet, outlet, door, filter...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: controller.searchQuery.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Clear search',
                                  onPressed: () {
                                    _searchController.clear();
                                    controller.setSearchQuery('');
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: const Text('All'),
                              selected: controller.difficultyFilter == null,
                              onSelected: (_) =>
                                  controller.setDifficultyFilter(null),
                            ),
                            const SizedBox(width: 8),
                            for (final difficulty in RepairDifficulty.values) ...[
                              ChoiceChip(
                                label: Text(difficulty.label),
                                selected:
                                    controller.difficultyFilter == difficulty,
                                onSelected: (_) =>
                                    controller.setDifficultyFilter(difficulty),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recommended for You',
                            style: theme.textTheme.titleLarge,
                          ),
                          TextButton(
                            onPressed: widget.onOpenTopics,
                            child: const Text('Browse Topics'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (recommendations.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: 'No matching repairs',
                    message:
                        'Try a broader keyword or clear your difficulty filter.',
                    actionLabel: 'Reset Filters',
                    onAction: () {
                      _searchController.clear();
                      controller.clearFilters();
                    },
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    AppSpacing.lg,
                  ),
                  sliver: SliverList.separated(
                    itemCount: recommendations.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final rec = recommendations[index];
                      final topic = controller.topicById(rec.topicId);
                      return RecommendationCard(
                        recommendation: rec,
                        topic: topic,
                        status: controller.statusForRecommendation(rec.id),
                        stepProgress: controller.stepProgressFor(rec),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => GuideDetailScreen(
                                controller: controller,
                                recommendation: rec,
                              ),
                            ),
                          );
                        },
                        onToggleSave: () =>
                            controller.toggleSaveRecommendation(rec),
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
