import '../../core/constants/app_constants.dart';
import 'repair_step.dart';

class RepairRecommendation {
  const RepairRecommendation({
    required this.id,
    required this.topicId,
    required this.title,
    required this.summary,
    required this.difficulty,
    required this.safetyLevel,
    required this.estimatedMinutes,
    required this.estimatedSavings,
    required this.priorityScore,
    required this.safetyNotes,
    required this.tools,
    required this.materials,
    required this.steps,
    required this.tags,
  });

  final String id;
  final String topicId;
  final String title;
  final String summary;
  final RepairDifficulty difficulty;
  final SafetyLevel safetyLevel;
  final int estimatedMinutes;
  final double estimatedSavings;
  final int priorityScore;
  final List<String> safetyNotes;
  final List<String> tools;
  final List<String> materials;
  final List<RepairStep> steps;
  final List<String> tags;
}
