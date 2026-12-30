import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';
import '../state/mendora_controller.dart';
import 'topic_detail_screen.dart';

class ProgressTrackerScreen extends StatelessWidget {
  const ProgressTrackerScreen({super.key, required this.controller});

  final MendoraController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final rank = controller.skillRankSummary;
        final completedWork = controller.workRecords
            .where((w) => w.status == RepairStatus.completed)
            .toList();

        final badges = [
          (
            label: 'First Fix',
            icon: Icons.build_circle_outlined,
            unlocked: controller.completedCount >= 1,
          ),
          (
            label: 'Fast Learner',
            icon: Icons.school_outlined,
            unlocked: controller.totalCompletedLessons >= 1,
          ),
          (
            label: 'Quiz Ace',
            icon: Icons.quiz_outlined,
            unlocked: controller.totalQuizPoints >= 1,
          ),
          (
            label: 'Multi-Topic',
            icon: Icons.layers_outlined,
            unlocked: controller.completedTopicCount >= 2,
          ),
          (
            label: 'Money Saver',
            icon: Icons.savings_outlined,
            unlocked: controller.totalCostSaved >= 100,
          ),
        ];

        return Scaffold(
          appBar: AppBar(title: const Text('Learning & Progress')),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                // Executive XP & Skill Rank banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.royalBlue, AppColors.deepNavy],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.workspace_premium_rounded,
                              color: AppColors.royalBlue,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'SKILL RANK',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.78),
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                Text(
                                  rank.rank,
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius:
                                  BorderRadius.circular(AppRadii.pill),
                            ),
                            child: Text(
                              '${controller.totalXp} XP',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        child: LinearProgressIndicator(
                          value: rank.progress,
                          minHeight: 7,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        rank.nextRank == 'Max Rank'
                            ? 'Maximum skill tier reached!'
                            : '${rank.xpIntoRank}/${rank.rankTarget} XP toward ${rank.nextRank}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _TrackerStat(
                              value:
                                  '${controller.completedTopicCount}/${controller.topics.length}',
                              label: 'Topics Active',
                            ),
                            _TrackerStat(
                              value:
                                  '${controller.totalCompletedLessons}/${controller.totalAvailableLessons}',
                              label: 'Lessons Done',
                            ),
                            _TrackerStat(
                              value: '${controller.completedCount}',
                              label: 'Fixes Done',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text('Milestones', style: theme.textTheme.titleLarge),
                const SizedBox(height: 10),
                SizedBox(
                  height: 86,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: badges.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final badge = badges[index];
                      return Container(
                        width: 98,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: badge.unlocked
                              ? colors.primaryContainer
                              : colors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: badge.unlocked
                                ? colors.primary.withValues(alpha: 0.35)
                                : colors.outline,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              badge.icon,
                              size: 24,
                              color: badge.unlocked
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              badge.label,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: badge.unlocked
                                    ? colors.onPrimaryContainer
                                    : colors.onSurfaceVariant,
                                fontWeight: badge.unlocked
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 22),
                Text('Topic Mastery Breakdown',
                    style: theme.textTheme.titleLarge),
                const SizedBox(height: 10),
                for (final topic in controller.topics) ...[
                  Builder(
                    builder: (_) {
                      final m = controller.topicMastery(topic.id);
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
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
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: colors.primaryContainer,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        topic.icon,
                                        color: topic.accentColor,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            topic.name,
                                            style: theme.textTheme.titleSmall,
                                          ),
                                          Text(
                                            'Guides ${m.guidesDone}/${m.guidesTotal}'
                                            '${m.lessonsTotal > 0 ? ' • Lessons ${m.lessonsDone}/${m.lessonsTotal}' : ''}',
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (m.isMastered)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.successSoft,
                                          borderRadius: BorderRadius.circular(
                                            AppRadii.pill,
                                          ),
                                        ),
                                        child: const Text(
                                          'Mastered',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.success,
                                          ),
                                        ),
                                      )
                                    else
                                      Text(
                                        '${(m.progress * 100).round()}%',
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(color: colors.primary),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.pill),
                                  child: LinearProgressIndicator(
                                    value: m.progress,
                                    minHeight: 6,
                                    backgroundColor: colors.primaryContainer,
                                    color: m.isMastered
                                        ? AppColors.success
                                        : topic.accentColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                ],
                if (completedWork.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text('Recent Completed Work',
                      style: theme.textTheme.titleLarge),
                  const SizedBox(height: 10),
                  Card(
                    child: Column(
                      children: [
                        for (var i = 0; i < completedWork.length; i++) ...[
                          ListTile(
                            leading: const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.success,
                            ),
                            title: Text(completedWork[i].title),
                            subtitle: Text(
                              '${controller.topicById(completedWork[i].topicId).name} • '
                              '${Formatters.relativeDate(completedWork[i].updatedAt)} • '
                              '${Formatters.durationMinutes(completedWork[i].durationMinutes)}',
                            ),
                            trailing: Text(
                              '+40 XP',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (i < completedWork.length - 1) const Divider(),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TrackerStat extends StatelessWidget {
  const _TrackerStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
