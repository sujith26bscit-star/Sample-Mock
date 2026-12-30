import '../models/repair_recommendation.dart';
import '../models/repair_topic.dart';
import '../models/work_record.dart';
import '../seed/seed_data.dart';

abstract class MendoraRepository {
  List<RepairTopic> fetchTopics();
  List<RepairRecommendation> fetchRecommendations();
  List<WorkRecord> fetchInitialWorkRecords();
}

class InMemoryMendoraRepository implements MendoraRepository {
  const InMemoryMendoraRepository();

  @override
  List<RepairTopic> fetchTopics() => List.unmodifiable(SeedData.topics);

  @override
  List<RepairRecommendation> fetchRecommendations() =>
      List.unmodifiable(SeedData.recommendations);

  @override
  List<WorkRecord> fetchInitialWorkRecords() =>
      List.of(SeedData.initialWorkRecords());
}
