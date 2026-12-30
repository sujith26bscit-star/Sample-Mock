import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../data/models/repair_tutorial.dart';
import '../state/mendora_controller.dart';
import '../widgets/difficulty_chip.dart';

class TutorialDetailScreen extends StatefulWidget {
  const TutorialDetailScreen({
    super.key,
    required this.controller,
    required this.tutorial,
  });

  final MendoraController controller;
  final RepairTutorial tutorial;

  @override
  State<TutorialDetailScreen> createState() => _TutorialDetailScreenState();
}

class _TutorialDetailScreenState extends State<TutorialDetailScreen> {
  final Map<int, int> _selectedAnswers = {};

  void _selectAnswer(int questionIndex, int optionIndex) {
    setState(() {
      _selectedAnswers[questionIndex] = optionIndex;
    });

    if (_selectedAnswers.length == widget.tutorial.quiz.length) {
      var correct = 0;
      for (var i = 0; i < widget.tutorial.quiz.length; i++) {
        if (_selectedAnswers[i] == widget.tutorial.quiz[i].correctIndex) {
          correct += 1;
        }
      }
      widget.controller.recordQuizScore(widget.tutorial.id, correct);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final tutorial = widget.tutorial;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final topic = controller.topicById(tutorial.topicId);
        final progress = controller.tutorialProgress(tutorial);
        final savedQuizScore = controller.quizScoreForTutorial(tutorial.id);

        return Scaffold(
          appBar: AppBar(title: Text(topic.name)),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(tutorial.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 6),
              Text(
                tutorial.subtitle,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DifficultyBadge(difficulty: tutorial.difficulty),
                  Chip(
                    avatar: const Icon(Icons.menu_book_outlined, size: 16),
                    label: Text('${tutorial.lessons.length} lessons'),
                  ),
                  Chip(
                    avatar: const Icon(Icons.schedule_rounded, size: 16),
                    label: Text('${tutorial.totalMinutes} min'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Track Progress', style: theme.textTheme.titleSmall),
                  Text(
                    '${(progress * 100).round()}%',
                    style: theme.textTheme.labelLarge,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.pill),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  backgroundColor: colors.primaryContainer,
                  color: progress >= 1.0 ? AppColors.success : colors.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text('Tools Covered', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final tool in tutorial.toolsCovered)
                    Chip(
                      avatar: Icon(
                        Icons.handyman_outlined,
                        size: 16,
                        color: colors.primary,
                      ),
                      label: Text(tool),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Lessons', style: theme.textTheme.titleLarge),
              const SizedBox(height: 10),
              for (var i = 0; i < tutorial.lessons.length; i++) ...[
                Builder(
                  builder: (_) {
                    final lesson = tutorial.lessons[i];
                    final isDone =
                        controller.isLessonCompleted(tutorial.id, lesson.id);
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: ExpansionTile(
                        initiallyExpanded: i == 0,
                        leading: Checkbox(
                          value: isDone,
                          onChanged: (_) =>
                              controller.toggleLesson(tutorial.id, lesson.id),
                        ),
                        title: Text(
                          lesson.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            decoration: isDone
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                        subtitle: Text('${lesson.durationMinutes} min read'),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          0,
                          AppSpacing.md,
                          AppSpacing.md,
                        ),
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              lesson.summary,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          for (final takeaway in lesson.keyTakeaways)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 17,
                                    color: colors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      takeaway,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],
              if (tutorial.quiz.isNotEmpty) ...[
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Quick Knowledge Check',
                        style: theme.textTheme.titleLarge),
                    if (savedQuizScore != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.successSoft,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Text(
                          'Score: $savedQuizScore/${tutorial.quiz.length}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                for (var q = 0; q < tutorial.quiz.length; q++) ...[
                  Builder(
                    builder: (_) {
                      final question = tutorial.quiz[q];
                      final picked = _selectedAnswers[q];
                      final isAnswered = picked != null;
                      final isCorrect = picked == question.correctIndex;
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Q${q + 1}. ${question.question}',
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 10),
                              for (var o = 0;
                                  o < question.options.length;
                                  o++) ...[
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    onTap: () => _selectAnswer(q, o),
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: picked == o
                                            ? (o == question.correctIndex
                                                ? AppColors.successSoft
                                                : AppColors.dangerSoft)
                                            : colors.surfaceContainerLow,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: picked == o
                                              ? (o == question.correctIndex
                                                  ? AppColors.success
                                                  : AppColors.danger)
                                              : colors.outline,
                                        ),
                                      ),
                                      child: Text(
                                        question.options[o],
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                              if (isAnswered) ...[
                                const SizedBox(height: 6),
                                Text(
                                  '${isCorrect ? 'Correct! ' : 'Not quite. '}${question.explanation}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: isCorrect
                                        ? AppColors.success
                                        : AppColors.danger,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}
