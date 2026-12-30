import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';

class MaintenanceReminderItem {
  const MaintenanceReminderItem({
    required this.id,
    required this.title,
    required this.cadence,
    required this.category,
    this.isDone = false,
  });

  final String id;
  final String title;
  final String cadence;
  final String category;
  final bool isDone;

  MaintenanceReminderItem copyWith({bool? isDone}) => MaintenanceReminderItem(
        id: id,
        title: title,
        cadence: cadence,
        category: category,
        isDone: isDone ?? this.isDone,
      );
}

class MaintenanceRemindersScreen extends StatefulWidget {
  const MaintenanceRemindersScreen({super.key});

  @override
  State<MaintenanceRemindersScreen> createState() =>
      _MaintenanceRemindersScreenState();
}

class _MaintenanceRemindersScreenState
    extends State<MaintenanceRemindersScreen> {
  final List<MaintenanceReminderItem> _items = [
    const MaintenanceReminderItem(
      id: 'rem-1',
      title: 'Inspect vehicle tire pressure & fluids',
      cadence: 'Every month',
      category: 'Vehicle',
    ),
    const MaintenanceReminderItem(
      id: 'rem-2',
      title: 'Clean mobile USB-C port & speaker grille',
      cadence: 'Every 2 months',
      category: 'Mobile',
    ),
    const MaintenanceReminderItem(
      id: 'rem-3',
      title: 'Replace HVAC pleated return air filter',
      cadence: 'Every 90 days',
      category: 'HVAC',
      isDone: true,
    ),
    const MaintenanceReminderItem(
      id: 'rem-4',
      title: 'Vacuum laptop vents & inspect fan noise',
      cadence: 'Every 6 months',
      category: 'Laptop',
    ),
    const MaintenanceReminderItem(
      id: 'rem-5',
      title: 'Test GFCI outlets & smoke alarm batteries',
      cadence: 'Every 6 months',
      category: 'Electrical',
    ),
    const MaintenanceReminderItem(
      id: 'rem-6',
      title: 'Inspect under-sink shut-off valves for drips',
      cadence: 'Every 6 months',
      category: 'Plumbing',
    ),
  ];

  void _toggle(int index) {
    setState(() {
      final current = _items[index];
      _items[index] = current.copyWith(isDone: !current.isDone);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final doneCount = _items.where((i) => i.isDone).length;
    final progress = _items.isEmpty ? 0.0 : doneCount / _items.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Maintenance Schedule')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.royalBlue, AppColors.deepNavy],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PREVENTIVE CARE',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$doneCount of ${_items.length} routine checks done',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 7,
                      backgroundColor: Colors.white.withValues(alpha: 0.22),
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < _items.length; i++) ...[
              Card(
                child: CheckboxListTile(
                  value: _items[i].isDone,
                  onChanged: (_) => _toggle(i),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    _items[i].title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      decoration: _items[i].isDone
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  subtitle: Text('${_items[i].category} • ${_items[i].cadence}'),
                  secondary: Icon(
                    Icons.event_repeat_rounded,
                    color: _items[i].isDone
                        ? AppColors.success
                        : colors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}
