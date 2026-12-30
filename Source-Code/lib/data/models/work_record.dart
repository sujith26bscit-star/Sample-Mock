import '../../core/constants/app_constants.dart';

class WorkRecord {
  const WorkRecord({
    required this.id,
    this.recommendationId,
    required this.topicId,
    required this.title,
    required this.status,
    required this.durationMinutes,
    required this.costSaved,
    required this.updatedAt,
    this.notes = '',
    this.isCustom = false,
  });

  final String id;
  final String? recommendationId;
  final String topicId;
  final String title;
  final RepairStatus status;
  final int durationMinutes;
  final double costSaved;
  final DateTime updatedAt;
  final String notes;
  final bool isCustom;

  WorkRecord copyWith({
    String? id,
    String? recommendationId,
    String? topicId,
    String? title,
    RepairStatus? status,
    int? durationMinutes,
    double? costSaved,
    DateTime? updatedAt,
    String? notes,
    bool? isCustom,
  }) {
    return WorkRecord(
      id: id ?? this.id,
      recommendationId: recommendationId ?? this.recommendationId,
      topicId: topicId ?? this.topicId,
      title: title ?? this.title,
      status: status ?? this.status,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      costSaved: costSaved ?? this.costSaved,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
      isCustom: isCustom ?? this.isCustom,
    );
  }
}
