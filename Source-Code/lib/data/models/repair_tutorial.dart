import '../../core/constants/app_constants.dart';

class TutorialQuizQuestion {
  const TutorialQuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class TutorialLesson {
  const TutorialLesson({
    required this.id,
    required this.title,
    required this.summary,
    required this.durationMinutes,
    required this.keyTakeaways,
  });

  final String id;
  final String title;
  final String summary;
  final int durationMinutes;
  final List<String> keyTakeaways;
}

class RepairTutorial {
  const RepairTutorial({
    required this.id,
    required this.topicId,
    required this.title,
    required this.subtitle,
    required this.difficulty,
    required this.toolsCovered,
    required this.lessons,
    required this.quiz,
  });

  final String id;
  final String topicId;
  final String title;
  final String subtitle;
  final RepairDifficulty difficulty;
  final List<String> toolsCovered;
  final List<TutorialLesson> lessons;
  final List<TutorialQuizQuestion> quiz;

  int get totalMinutes =>
      lessons.fold(0, (sum, lesson) => sum + lesson.durationMinutes);
}
