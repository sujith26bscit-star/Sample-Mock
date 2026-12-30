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
          isDark ? const Color(0xFF1D3E2D) : AppColors.successSoft,
          isDark ? const Color(0xFF7AD2A3) : AppColors.success,
          Icons.check_circle_rounded,
        ),
      RepairStatus.inProgress => (
          isDark ? const Color(0xFF422713) : AppColors.copperSoft,
          isDark ? const Color(0xFFEDAA72) : AppColors.copper,
          Icons.timelapse_rounded,
        ),
      RepairStatus.saved => (
          isDark ? const Color(0xFF1E4442) : AppColors.mintMist,
          isDark ? const Color(0xFF7ACBC6) : AppColors.slateTeal,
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
