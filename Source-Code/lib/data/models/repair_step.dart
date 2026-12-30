class RepairStep {
  const RepairStep({
    required this.id,
    required this.title,
    required this.instruction,
    this.tip,
    this.estimatedMinutes = 5,
  });

  final String id;
  final String title;
  final String instruction;
  final String? tip;
  final int estimatedMinutes;
}
