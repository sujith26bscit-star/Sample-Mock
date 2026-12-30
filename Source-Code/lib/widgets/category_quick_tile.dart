import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../data/models/repair_topic.dart';

class CategoryQuickTile extends StatelessWidget {
  const CategoryQuickTile({
    super.key,
    required this.topic,
    required this.guideCount,
    required this.completedCount,
    required this.onTap,
  });

  final RepairTopic topic;
  final int guideCount;
  final int completedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final progress = guideCount == 0 ? 0.0 : completedCount / guideCount;

    return SizedBox(
      width: 122,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: topic.accentColor.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Icon(topic.icon, color: topic.accentColor, size: 20),
                ),
                const Spacer(),
                Text(
                  topic.name,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '$guideCount ${guideCount == 1 ? 'guide' : 'guides'}',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 4,
                    backgroundColor: colors.primaryContainer,
                    color: topic.accentColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
