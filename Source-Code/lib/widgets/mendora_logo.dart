import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

/// Custom vector brand mark for Mendora.
/// Combines a structured geometric "M" monogram with a clean repair notch
/// inside a crisp rounded container.
class MendoraLogoMark extends StatelessWidget {
  const MendoraLogoMark({
    super.key,
    this.size = 92,
    this.inverted = false,
    this.showShadow = true,
  });

  /// Outer width and height of the logo container.
  final double size;

  /// When `false` (default): white container with blue monogram (for blue backgrounds).
  /// When `true`: royal blue container with white monogram (for white backgrounds).
  final bool inverted;

  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.28;
    final bgColor = inverted ? AppColors.royalBlue : Colors.white;
    final primaryStroke = inverted ? Colors.white : AppColors.royalBlue;
    final accentStroke = inverted ? const Color(0xFF84CAFF) : AppColors.skyBlue;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(radius),
        gradient: inverted
            ? const LinearGradient(
                colors: [AppColors.royalBlue, AppColors.deepNavy],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: (inverted ? AppColors.royalBlue : Colors.black)
                      .withValues(alpha: inverted ? 0.26 : 0.18),
                  blurRadius: size * 0.28,
                  offset: Offset(0, size * 0.12),
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: _MendoraMarkPainter(
          primaryColor: primaryStroke,
          accentColor: accentStroke,
        ),
      ),
    );
  }
}

class _MendoraMarkPainter extends CustomPainter {
  const _MendoraMarkPainter({
    required this.primaryColor,
    required this.accentColor,
  });

  final Color primaryColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final strokeWidth = w * 0.115;

    final mPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    // Clean architectural "M" monogram with crisp center drop.
    final path = Path()
      ..moveTo(w * 0.23, h * 0.72)
      ..lineTo(w * 0.23, h * 0.30)
      ..lineTo(w * 0.50, h * 0.56)
      ..lineTo(w * 0.77, h * 0.30)
      ..lineTo(w * 0.77, h * 0.72);

    canvas.drawPath(path, mPaint);

    // Subtle precision spark / completion dot nested above the center valley.
    final dotPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawCircle(Offset(w * 0.50, h * 0.26), w * 0.068, dotPaint);

    // Minimalist horizontal baseline bar anchoring the mark.
    final basePaint = Paint()
      ..color = accentColor.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    canvas.drawLine(
      Offset(w * 0.36, h * 0.78),
      Offset(w * 0.64, h * 0.78),
      basePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MendoraMarkPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor;
  }
}
