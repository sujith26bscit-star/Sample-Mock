import 'package:material_ui/material_ui.dart';

class StarRatingBar extends StatelessWidget {
  const StarRatingBar({
    super.key,
    required this.rating,
    required this.onRate,
    this.size = 32,
  });

  final int rating;
  final ValueChanged<int> onRate;
  final double size;

  static String labelFor(int stars) {
    return switch (stars) {
      1 => 'Needs Work',
      2 => 'Fair',
      3 => 'Helpful',
      4 => 'Very Helpful',
      5 => 'Excellent!',
      _ => 'Tap a star to rate',
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var star = 1; star <= 5; star++)
          IconButton(
            tooltip: 'Rate $star ${star == 1 ? 'star' : 'stars'}',
            onPressed: () => onRate(star),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 2),
            icon: Icon(
              star <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
              size: size,
              color: star <= rating
                  ? const Color(0xFFF59E0B)
                  : colors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class RatingSummaryBadge extends StatelessWidget {
  const RatingSummaryBadge({
    super.key,
    required this.rating,
    required this.reviewCount,
    this.onTap,
  });

  final double rating;
  final int reviewCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.star_rounded,
          size: 15,
          color: Color(0xFFF59E0B),
        ),
        const SizedBox(width: 2),
        Text(
          '${rating.toStringAsFixed(1)} ($reviewCount)',
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );

    if (onTap == null) return content;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
        child: content,
      ),
    );
  }
}
