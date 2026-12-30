import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, this.compact = false});

  final RepairStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final (Color bg, Color fg, IconData icon) = switch (status) {
      RepairStatus.completed => (
          isDark ? const Color(0xFF0D3B26) : AppColors.successSoft,
          isDark ? const Color(0xFF6CE9A6) : AppColors.success,
          Icons.check_circle_rounded,
        ),
      RepairStatus.inProgress => (
          isDark ? const Color(0xFF17355E) : AppColors.iceBlue,
          isDark ? const Color(0xFF84CAFF) : AppColors.royalBlue,
          Icons.timelapse_rounded,
        ),
      RepairStatus.saved => (
          isDark ? const Color(0xFF182640) : AppColors.surfaceSubtle,
          isDark ? const Color(0xFF93A7C6) : AppColors.deepNavy,
          Icons.bookmark_rounded,
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(
          color: fg.withValues(alpha: isDark ? 0.28 : 0.16),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 12 : 14, color: fg),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
