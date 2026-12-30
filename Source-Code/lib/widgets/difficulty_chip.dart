import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';

class DifficultyBadge extends StatelessWidget {
  const DifficultyBadge({super.key, required this.difficulty});

  final RepairDifficulty difficulty;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (Color bg, Color fg) = switch (difficulty) {
      RepairDifficulty.easy => (
          isDark ? const Color(0xFF1D3E2D) : AppColors.successSoft,
          isDark ? const Color(0xFF7AD2A3) : AppColors.success,
        ),
      RepairDifficulty.moderate => (
          isDark ? const Color(0xFF423213) : AppColors.warningSoft,
          isDark ? const Color(0xFFF0C26D) : AppColors.warning,
        ),
      RepairDifficulty.advanced => (
          isDark ? const Color(0xFF4B1E1A) : AppColors.dangerSoft,
          isDark ? const Color(0xFFF09188) : AppColors.danger,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        difficulty.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
