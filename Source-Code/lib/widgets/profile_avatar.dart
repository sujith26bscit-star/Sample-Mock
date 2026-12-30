import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

class AvatarPreset {
  const AvatarPreset({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;

  static const List<AvatarPreset> all = [
    AvatarPreset(
      id: 'tools',
      label: 'Builder',
      icon: Icons.handyman_rounded,
      color: AppColors.royalBlue,
    ),
    AvatarPreset(
      id: 'home',
      label: 'Homeowner',
      icon: Icons.home_repair_service_rounded,
      color: AppColors.deepNavy,
    ),
    AvatarPreset(
      id: 'bolt',
      label: 'Electrical',
      icon: Icons.bolt_rounded,
      color: Color(0xFF0E7490),
    ),
    AvatarPreset(
      id: 'water',
      label: 'Plumbing',
      icon: Icons.water_drop_rounded,
      color: Color(0xFF1D4ED8),
    ),
    AvatarPreset(
      id: 'air',
      label: 'HVAC',
      icon: Icons.air_rounded,
      color: Color(0xFF0B63CE),
    ),
    AvatarPreset(
      id: 'star',
      label: 'Pro Fixer',
      icon: Icons.verified_rounded,
      color: Color(0xFF334E88),
    ),
  ];

  static AvatarPreset? byId(String? id) {
    if (id == null) return null;
    for (final preset in all) {
      if (preset.id == id) return preset;
    }
    return null;
  }
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.initials,
    this.avatarPath,
    this.avatarUrl,
    this.avatarPresetId,
    this.radius = 28,
    this.showEditBadge = false,
    this.onTap,
    this.borderColor,
  });

  final String initials;
  final String? avatarPath;
  final String? avatarUrl;
  final String? avatarPresetId;
  final double radius;
  final bool showEditBadge;
  final VoidCallback? onTap;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final diameter = radius * 2;
    final preset = AvatarPreset.byId(avatarPresetId);
    final hasValidUrl = avatarUrl != null && avatarUrl!.trim().isNotEmpty;
    final hasValidPath = avatarPath != null && avatarPath!.trim().isNotEmpty;

    Widget avatarContent;
    if (hasValidUrl) {
      avatarContent = ClipOval(
        child: Image.network(
          avatarUrl!,
          width: diameter,
          height: diameter,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallbackContent(colors, preset),
        ),
      );
    } else if (hasValidPath) {
      avatarContent = ClipOval(
        child: Image.file(
          File(avatarPath!),
          width: diameter,
          height: diameter,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallbackContent(colors, preset),
        ),
      );
    } else {
      avatarContent = _fallbackContent(colors, preset);
    }

    final circle = Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: preset != null ? preset.color : Colors.white,
        border: Border.all(
          color: borderColor ?? Colors.white,
          width: radius >= 36 ? 3 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepNavy.withValues(alpha: 0.14),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: avatarContent,
    );

    final Widget interactive = Stack(
      clipBehavior: Clip.none,
      children: [
        circle,
        if (showEditBadge)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: radius * 0.66,
              height: radius * 0.66,
              decoration: BoxDecoration(
                color: colors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.2),
              ),
              child: Icon(
                Icons.camera_alt_rounded,
                size: radius * 0.34,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );

    if (onTap == null) return interactive;
    return GestureDetector(onTap: onTap, child: interactive);
  }

  Widget _fallbackContent(ColorScheme colors, AvatarPreset? preset) {
    if (preset != null) {
      return Icon(
        preset.icon,
        color: Colors.white,
        size: radius * 0.92,
      );
    }
    return Text(
      initials,
      style: TextStyle(
        color: AppColors.royalBlue,
        fontSize: radius * 0.72,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}
