import '../../core/constants/app_constants.dart';
import '../../data/models/work_record.dart';
import 'formatters.dart';

abstract final class ReportExporter {
  static String buildWorkSummaryText(List<WorkRecord> records) {
    final completed =
        records.where((r) => r.status == RepairStatus.completed).toList();
    final totalMinutes =
        completed.fold<int>(0, (sum, r) => sum + r.durationMinutes);
    final totalSaved =
        completed.fold<double>(0, (sum, r) => sum + r.costSaved);

    final buffer = StringBuffer()
      ..writeln('Mendora Repair Work Summary')
      ..writeln('===========================')
      ..writeln('Completed repairs: ${completed.length}')
      ..writeln('Total time logged: ${Formatters.durationMinutes(totalMinutes)}')
      ..writeln('Estimated DIY savings: ${Formatters.currency(totalSaved)}')
      ..writeln('');

    for (final record in completed) {
      buffer.writeln(
        '- ${record.title} '
        '(${Formatters.durationMinutes(record.durationMinutes)}, '
        'saved ${Formatters.currency(record.costSaved)})',
      );
    }
    return buffer.toString().trimRight();
  }
}
