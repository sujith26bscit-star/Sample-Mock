abstract final class AppConstants {
  static const String appName = 'Mendora';
  static const String appTagline = 'Smart repair guidance. Track every fix.';
  static const String appVersion = '1.0.0';
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class AppRadii {
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 24;
  static const double pill = 999;
}

enum RepairDifficulty {
  easy('Easy'),
  moderate('Moderate'),
  advanced('Advanced');

  const RepairDifficulty(this.label);
  final String label;
}

enum RepairStatus {
  saved('Saved'),
  inProgress('In Progress'),
  completed('Completed');

  const RepairStatus(this.label);
  final String label;
}

enum ExperienceLevel {
  beginner('Beginner', 'Show extra safety cues and starter guides first.'),
  intermediate('Intermediate', 'Balance quick fixes and moderate projects.'),
  pro('Pro', 'Surface advanced diagnostics and full repairs.');

  const ExperienceLevel(this.label, this.description);
  final String label;
  final String description;
}

enum SafetyLevel {
  low('Low Risk'),
  caution('Use Caution'),
  high('High Caution');

  const SafetyLevel(this.label);
  final String label;
}
