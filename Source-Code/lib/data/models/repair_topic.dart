import 'package:material_ui/material_ui.dart';

class RepairTopic {
  const RepairTopic({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.overview,
    required this.icon,
    required this.accentColor,
    required this.safetyTip,
    required this.essentialTools,
    required this.commonSymptoms,
  });

  final String id;
  final String name;
  final String subtitle;
  final String overview;
  final IconData icon;
  final Color accentColor;
  final String safetyTip;
  final List<String> essentialTools;
  final List<String> commonSymptoms;
}
