import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mendora/core/constants/app_constants.dart';
import 'package:mendora/core/theme/app_theme.dart';
import 'package:mendora/core/utils/report_exporter.dart';
import 'package:mendora/data/models/work_record.dart';
import 'package:mendora/screens/diagnostic_screen.dart';
import 'package:mendora/screens/maintenance_reminders_screen.dart';
import 'package:mendora/state/mendora_controller.dart';
import 'package:mendora/widgets/savings_breakdown_card.dart';
import 'package:mendora/widgets/search_suggestions_bar.dart';

void main() {
  test('ReportExporter summarizes completed repairs cleanly', () {
    final records = [
      WorkRecord(
        id: '1',
        topicId: 'mobile',
        title: 'Clean Charging Port',
        status: RepairStatus.completed,
        durationMinutes: 15,
        costSaved: 55,
        updatedAt: DateTime(2026, 12, 30),
      ),
      WorkRecord(
        id: '2',
        topicId: 'plumbing',
        title: 'Fix Faucet',
        status: RepairStatus.inProgress,
        durationMinutes: 35,
        costSaved: 140,
        updatedAt: DateTime(2026, 12, 30),
      ),
    ];

    final summary = ReportExporter.buildWorkSummaryText(records);
    expect(summary, contains('Completed repairs: 1'));
    expect(summary, contains('Clean Charging Port'));
    expect(summary, isNot(contains('Fix Faucet')));
  });

  testWidgets('DiagnosticScreen recommends matching repair guide',
      (tester) async {
    final controller = MendoraController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: DiagnosticScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Phone won’t fast-charge or cable feels loose'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('RECOMMENDED FIX'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('RECOMMENDED FIX'), findsOneWidget);
    expect(find.text('Clean Charging Port & Speaker Mesh'), findsOneWidget);
  });

  testWidgets('MaintenanceRemindersScreen toggles routine checks',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const MaintenanceRemindersScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 of 6 routine checks done'), findsOneWidget);
    await tester.tap(find.text('Inspect vehicle tire pressure & fluids'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 6 routine checks done'), findsOneWidget);
  });

  testWidgets('SearchSuggestionsBar triggers selection callback',
      (tester) async {
    String? picked;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: SearchSuggestionsBar(
            onSelectQuery: (query) => picked = query,
          ),
        ),
      ),
    );
    await tester.tap(find.text('faucet'));
    expect(picked, 'faucet');
  });

  testWidgets('SavingsBreakdownCard renders DIY savings by category',
      (tester) async {
    final controller = MendoraController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: SavingsBreakdownCard(
            controller: controller,
            records: controller.workRecords,
          ),
        ),
      ),
    );
    expect(find.text('DIY Savings Breakdown'), findsOneWidget);
  });
}
