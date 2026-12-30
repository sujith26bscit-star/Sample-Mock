import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../state/mendora_controller.dart';
import '../widgets/difficulty_chip.dart';
import 'progress_tracker_screen.dart';
import 'tutorial_detail_screen.dart';

class LearningHubScreen extends StatefulWidget {
  const LearningHubScreen({super.key, required this.controller});

  final MendoraController controller;

  @override
  State<LearningHubScreen> createState() => _LearningHubScreenState();
}

class _LearningHubScreenState extends State<LearningHubScreen> {
  String? _selectedTopicId;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final tutorials = controller.tutorials.where((t) {
          if (_selectedTopicId == null) return true;
          return t.topicId == _selectedTopicId;
        }).toList();

        final totalLessons = controller.totalAvailableLessons;
        final completedLessons = controller.totalCompletedLessons;
        final overallProgress =
            totalLessons == 0 ? 0.0 : completedLessons / totalLessons;

        return Scaffold(
          appBar: AppBar(title: const Text('Tutorials & Learning')),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                // Executive blue learning progress hero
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
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.school_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MENDORA LEARNING HUB',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    letterSpacing: 0.9,
                                  ),
                                ),
                                Text(
                                  '$completedLessons of $totalLessons lessons completed',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        child: LinearProgressIndicator(
                          value: overallProgress,
                          minHeight: 7,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${controller.completedTutorialsCount}/${controller.tutorials.length} tracks mastered • Interactive lessons & safety quizzes',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.84),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ProgressTrackerScreen(
                                controller: controller,
                              ),
                            ),
                          );
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.deepNavy,
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                        ),
                        icon: const Icon(Icons.insights_rounded, size: 16),
                        label: Text(
                          'View Full Progress (${controller.totalXp} XP)',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('All Tracks'),
                        selected: _selectedTopicId == null,
                        onSelected: (_) =>
                            setState(() => _selectedTopicId = null),
                      ),
                      const SizedBox(width: 8),
                      for (final topic in controller.topics.take(5)) ...[
                        ChoiceChip(
                          label: Text(topic.name),
                          selected: _selectedTopicId == topic.id,
                          onSelected: (_) => setState(
                            () => _selectedTopicId =
                                _selectedTopicId == topic.id ? null : topic.id,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                for (final tutorial in tutorials) ...[
                  Builder(
                    builder: (_) {
                      final topic = controller.topicById(tutorial.topicId);
                      final progress = controller.tutorialProgress(tutorial);
                      final quizScore =
                          controller.quizScoreForTutorial(tutorial.id);
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => TutorialDetailScreen(
                                  controller: controller,
                                  tutorial: tutorial,
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: colors.primaryContainer,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        topic.icon,
                                        color: topic.accentColor,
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
                                            topic.name.toUpperCase(),
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: colors.primary,
                                              letterSpacing: 0.6,
                                            ),
                                          ),
                                          Text(
                                            tutorial.title,
                                            style: theme.textTheme.titleMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: colors.primary,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  tutorial.subtitle,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    DifficultyBadge(
                                      difficulty: tutorial.difficulty,
                                    ),
                                    Text(
                                      '${tutorial.lessons.length} lessons • ${tutorial.totalMinutes} min',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                    if (quizScore != null)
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
                                        child: Text(
                                          'Quiz $quizScore/${tutorial.quiz.length}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.success,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.pill),
                                  child: LinearProgressIndicator(
                                    value: progress,
                                    minHeight: 5,
                                    backgroundColor: colors.primaryContainer,
                                    color: progress >= 1.0
                                        ? AppColors.success
                                        : colors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
