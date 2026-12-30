import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';

class SearchSuggestionsBar extends StatelessWidget {
  const SearchSuggestionsBar({
    super.key,
    required this.onSelectQuery,
    this.activeQuery = '',
  });

  final ValueChanged<String> onSelectQuery;
  final String activeQuery;

  static const List<String> popularQueries = [
    'faucet',
    'charging port',
    'battery',
    'laptop fan',
    'jump start',
    'outlet',
    'filter',
    'hinge',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final lowerActive = activeQuery.trim().toLowerCase();

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: popularQueries.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final suggestion = popularQueries[index];
          final isSelected = lowerActive == suggestion.toLowerCase();
          return ActionChip(
            avatar: Icon(
              Icons.trending_up_rounded,
              size: 14,
              color: isSelected ? colors.primary : colors.onSurfaceVariant,
            ),
            backgroundColor:
                isSelected ? colors.primaryContainer : colors.surface,
            label: Text(
              suggestion,
              style: theme.textTheme.labelSmall?.copyWith(
                color: isSelected ? colors.primary : colors.onSurface,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            onPressed: () => onSelectQuery(suggestion),
          );
        },
      ),
    );
  }
}
