import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../data/models/repair_recommendation.dart';
import '../state/mendora_controller.dart';
import '../widgets/category_quick_tile.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/mendora_logo.dart';
import '../widgets/progress_summary_card.dart';
import '../widgets/recommendation_card.dart';
import '../widgets/search_suggestions_bar.dart';
import 'add_work_sheet.dart';
import 'favorites_screen.dart';
import 'guide_detail_screen.dart';
import 'local_repairs_screen.dart';
import 'notifications_screen.dart';
import 'submit_recommendation_screen.dart';
import 'topic_detail_screen.dart';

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

  String _greeting(MendoraController controller) {
    final hour = DateTime.now().hour;
    final salutation = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    final name = controller.userProfile?.name.trim() ?? '';
    if (name.isEmpty) return salutation;
    final firstName = name.split(RegExp(r'\s+')).first;
    return '$salutation, $firstName';
  }

  RepairRecommendation? _activeRecommendation(MendoraController controller) {
    for (final rec in controller.recommendations) {
      if (controller.statusForRecommendation(rec.id) ==
          RepairStatus.inProgress) {
        return rec;
      }
    }
    return null;
  }

  void _openGuide(RepairRecommendation rec) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GuideDetailScreen(
          controller: widget.controller,
          recommendation: rec,
        ),
      ),
    );
  }

  void _openLogRepairSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => AddWorkSheet(controller: widget.controller),
    );
  }

  void _openLocalRepairs() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LocalRepairsScreen(controller: widget.controller),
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
        final topics = controller.topics;
        final recommendations = controller.filteredRecommendations;
        final filteredShops = controller.filteredLocalRepairs;
        final activeGuide = _activeRecommendation(controller);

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
                      // Dashboard header
                      Row(
                        children: [
                          const MendoraLogoMark(
                            size: 42,
                            inverted: true,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _greeting(controller),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  AppConstants.appName,
                                  style: theme.textTheme.headlineSmall,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Notifications',
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => NotificationsScreen(
                                    controller: controller,
                                  ),
                                ),
                              );
                            },
                            icon: Badge(
                              isLabelVisible:
                                  controller.unreadNotificationCount > 0,
                              label: Text(
                                '${controller.unreadNotificationCount}',
                              ),
                              child: Icon(
                                Icons.notifications_outlined,
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          InkWell(
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => FavoritesScreen(
                                    controller: controller,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.pill),
                                border: Border.all(color: colors.outline),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    controller.totalFavoritesCount > 0
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 14,
                                    color: controller.totalFavoritesCount > 0
                                        ? const Color(0xFFE11D48)
                                        : colors.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${controller.totalFavoritesCount} saved',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      // Executive overview hero card
                      ProgressSummaryCard(
                        completedCount: controller.completedCount,
                        inProgressCount: controller.inProgressCount,
                        totalMinutesLogged: controller.totalMinutesLogged,
                        totalCostSaved: controller.totalCostSaved,
                        completionRate: controller.completionRate,
                        onViewLog: widget.onOpenWorkLog,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      // Search bar
                      TextField(
                        controller: _searchController,
                        onChanged: controller.setSearchQuery,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Search faucet, outlet, door, filter...',
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: colors.primary,
                          ),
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
                      const SizedBox(height: 10),
                      SearchSuggestionsBar(
                        activeQuery: controller.searchQuery,
                        onSelectQuery: (query) {
                          _searchController.text = query;
                          controller.setSearchQuery(query);
                        },
                      ),
                      const SizedBox(height: 14),
                      // Quick actions row
                      Row(
                        children: [
                          Expanded(
                            child: _QuickActionButton(
                              icon: Icons.add_task_rounded,
                              label: 'Log a Repair',
                              subtitle: 'Track finished work',
                              onTap: _openLogRepairSheet,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _QuickActionButton(
                              icon: Icons.storefront_rounded,
                              label: 'Local Shops',
                              subtitle: 'Firebase shop picks',
                              onTap: _openLocalRepairs,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Categories carousel
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Browse Categories',
                            style: theme.textTheme.titleLarge,
                          ),
                          TextButton(
                            onPressed: widget.onOpenTopics,
                            child: const Text('See All'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 122,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: topics.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final topic = topics[index];
                            final guides =
                                controller.recommendationsForTopic(topic.id);
                            final done = guides
                                .where(
                                  (g) =>
                                      controller.statusForRecommendation(g.id) ==
                                      RepairStatus.completed,
                                )
                                .length;
                            return CategoryQuickTile(
                              topic: topic,
                              guideCount: guides.length,
                              completedCount: done,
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
                      // Continue active repair spotlight
                      if (activeGuide != null &&
                          controller.searchQuery.isEmpty) ...[
                        const SizedBox(height: 18),
                        _ActiveRepairSpotlight(
                          title: activeGuide.title,
                          topicName:
                              controller.topicById(activeGuide.topicId).name,
                          doneSteps:
                              controller.completedStepsFor(activeGuide.id).length,
                          totalSteps: activeGuide.steps.length,
                          progress: controller.stepProgressFor(activeGuide),
                          onContinue: () => _openGuide(activeGuide),
                        ),
                      ],
                      // Local repair shops preview (Firebase / Firestore)
                      if (filteredShops.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Local Repair Shops',
                                    style: theme.textTheme.titleLarge,
                                  ),
                                  Text(
                                    'Near ${controller.currentLocation.label}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: _openLocalRepairs,
                              child: const Text('Explore All'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 112,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: filteredShops.take(4).length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, index) {
                              final shop = filteredShops[index];
                              return SizedBox(
                                width: 224,
                                child: Card(
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: _openLocalRepairs,
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  shop.name,
                                                  style: theme
                                                      .textTheme.titleSmall,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const Icon(
                                                Icons.verified_rounded,
                                                size: 15,
                                                color: Color(0xFF155EEF),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            shop.specialty,
                                            style: theme.textTheme.bodySmall,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const Spacer(),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.star_rounded,
                                                size: 15,
                                                color: Color(0xFFF59E0B),
                                              ),
                                              const SizedBox(width: 3),
                                              Text(
                                                '${shop.rating.toStringAsFixed(1)} • ${shop.distanceKm.toStringAsFixed(1)} km',
                                                style: theme
                                                    .textTheme.labelSmall
                                                    ?.copyWith(
                                                  color: colors.onSurface,
                                                ),
                                              ),
                                              const Spacer(),
                                              Text(
                                                shop.isOpenNow
                                                    ? 'Open'
                                                    : 'Closed',
                                                style: theme
                                                    .textTheme.labelSmall
                                                    ?.copyWith(
                                                  color: shop.isOpenNow
                                                      ? colors.tertiary
                                                      : colors.onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      // Recommendations header + difficulty filter pills
                      Row(
                        children: [
                          Text(
                            'Recommended for You',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius:
                                  BorderRadius.circular(AppRadii.pill),
                            ),
                            child: Text(
                              '${recommendations.length}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => SubmitRecommendationScreen(
                                    controller: controller,
                                    initialMode: RecommendationSubmitMode.guide,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.add_rounded, size: 16),
                            label: const Text('Submit'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Category filter chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: const Text('All Categories'),
                              selected: controller.categoryFilter == null,
                              onSelected: (_) =>
                                  controller.setCategoryFilter(null),
                            ),
                            const SizedBox(width: 8),
                            for (final topic in topics) ...[
                              ChoiceChip(
                                avatar: Icon(
                                  topic.icon,
                                  size: 16,
                                  color: controller.categoryFilter == topic.id
                                      ? colors.primary
                                      : colors.onSurfaceVariant,
                                ),
                                label: Text(topic.name),
                                selected:
                                    controller.categoryFilter == topic.id,
                                onSelected: (_) =>
                                    controller.setCategoryFilter(
                                  controller.categoryFilter == topic.id
                                      ? null
                                      : topic.id,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Difficulty filter chips + Clear All
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: const Text('All Levels'),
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
                                    controller.setDifficultyFilter(
                                  controller.difficultyFilter == difficulty
                                      ? null
                                      : difficulty,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            if (controller.hasActiveFilters)
                              ActionChip(
                                avatar: Icon(
                                  Icons.filter_alt_off_outlined,
                                  size: 16,
                                  color: colors.primary,
                                ),
                                label: const Text('Clear Filters'),
                                onPressed: () {
                                  _searchController.clear();
                                  controller.clearFilters();
                                },
                              ),
                          ],
                        ),
                      ),
                      if (controller.hasActiveFilters) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Showing ${recommendations.length} matching '
                          '${recommendations.length == 1 ? 'guide' : 'guides'}'
                          '${controller.categoryFilter != null ? ' in ${controller.topicById(controller.categoryFilter!).name}' : ''}'
                          '${controller.difficultyFilter != null ? ' • ${controller.difficultyFilter!.label}' : ''}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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
                    AppSpacing.sm,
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
                        isFavorite: controller.isGuideFavorite(rec.id),
                        averageRating: controller.guideAverageRating(rec.id),
                        ratingCount: controller.guideRatingCount(rec.id),
                        stepProgress: controller.stepProgressFor(rec),
                        onTap: () => _openGuide(rec),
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

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: colors.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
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

class _ActiveRepairSpotlight extends StatelessWidget {
  const _ActiveRepairSpotlight({
    required this.title,
    required this.topicName,
    required this.doneSteps,
    required this.totalSteps,
    required this.progress,
    required this.onContinue,
  });

  final String title;
  final String topicName;
  final int doneSteps;
  final int totalSteps;
  final double progress;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.primary.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.timelapse_rounded, size: 16, color: colors.primary),
              const SizedBox(width: 6),
              Text(
                'CONTINUE • ${topicName.toUpperCase()}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
              const Spacer(),
              Text(
                '$doneSteps/$totalSteps steps',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: colors.surface,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: onContinue,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
                child: const Text('Resume'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
