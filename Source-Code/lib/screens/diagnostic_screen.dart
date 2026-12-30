import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../state/mendora_controller.dart';
import 'guide_detail_screen.dart';

class _SymptomOption {
  const _SymptomOption({
    required this.label,
    required this.topicId,
    required this.guideId,
    required this.icon,
    required this.hint,
  });

  final String label;
  final String topicId;
  final String guideId;
  final IconData icon;
  final String hint;
}

class DiagnosticScreen extends StatefulWidget {
  const DiagnosticScreen({super.key, required this.controller});

  final MendoraController controller;

  @override
  State<DiagnosticScreen> createState() => _DiagnosticScreenState();
}

class _DiagnosticScreenState extends State<DiagnosticScreen> {
  static const List<_SymptomOption> _symptoms = [
    _SymptomOption(
      label: 'Phone won’t fast-charge or cable feels loose',
      topicId: 'mobile',
      guideId: 'rec-mobile-charging-port',
      icon: Icons.usb_rounded,
      hint: 'Most likely compacted pocket lint inside the charging port.',
    ),
    _SymptomOption(
      label: 'Phone battery drains quickly while idle',
      topicId: 'mobile',
      guideId: 'rec-mobile-battery',
      icon: Icons.battery_alert_rounded,
      hint: 'Audit background sync and high-wake apps first.',
    ),
    _SymptomOption(
      label: 'Laptop runs hot with loud spinning fan',
      topicId: 'laptop',
      guideId: 'rec-laptop-overheat',
      icon: Icons.thermostat_rounded,
      hint: 'Dust buildup often blocks exhaust fins and causes throttling.',
    ),
    _SymptomOption(
      label: 'Car clicks and fails to crank when starting',
      topicId: 'vehicle',
      guideId: 'rec-vehicle-jumpstart',
      icon: Icons.car_crash_outlined,
      hint: 'Follow the exact safe positive-to-ground jump-start sequence.',
    ),
    _SymptomOption(
      label: 'Wall outlet suddenly lost power',
      topicId: 'electrical',
      guideId: 'rec-gfci-reset',
      icon: Icons.electrical_services_rounded,
      hint: 'Check upstream GFCI RESET buttons before flipping breakers.',
    ),
    _SymptomOption(
      label: 'Kitchen faucet drips after closing handle',
      topicId: 'plumbing',
      guideId: 'rec-leaky-faucet',
      icon: Icons.water_drop_outlined,
      hint: 'Typically caused by a worn valve cartridge or O-ring seal.',
    ),
  ];

  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selected =
        _selectedIndex != null ? _symptoms[_selectedIndex!] : null;
    final matchedGuide = selected != null
        ? widget.controller.recommendationById(selected.guideId)
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Quick Diagnostics')),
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
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SYMPTOM FINDER',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'What issue are you noticing?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < _symptoms.length; i++) ...[
              Builder(
                builder: (_) {
                  final item = _symptoms[i];
                  final isSelected = _selectedIndex == i;
                  return Card(
                    color: isSelected ? colors.primaryContainer : null,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => setState(() => _selectedIndex = i),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? colors.primary
                                    : colors.primaryContainer,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(
                                item.icon,
                                size: 20,
                                color:
                                    isSelected ? Colors.white : colors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.label,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_off_rounded,
                              color: isSelected
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
            ],
            if (selected != null && matchedGuide != null) ...[
              const SizedBox(height: 8),
              Card(
                color: AppColors.successSoft,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'RECOMMENDED FIX',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.success,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        matchedGuide.title,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        selected.hint,
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => GuideDetailScreen(
                                  controller: widget.controller,
                                  recommendation: matchedGuide,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Open Step-by-Step Guide'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
