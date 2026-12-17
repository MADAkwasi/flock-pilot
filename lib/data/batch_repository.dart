import 'package:flock_pilot/core/api/batch_api.dart';
import 'package:flock_pilot/shared/models/flock_model.dart';

class BatchRepository {
  final BatchApi api;

  BatchRepository(this.api);

  Future<FlockModel> createBatch({
    required String farmId,
    required String name,
    required String flockType,
    required int initialCount,
    required DateTime startDate,
    String? breed,
    String? source,
  }) async {
    final data = await api.createBatch(
      farmId: farmId,
      name: name,
      flockType: flockType,
      initialCount: initialCount,
      startDate: startDate,
      breed: breed,
      source: source,
    );
    return FlockModel.fromJson(data);
  }

  Future<FlockModel> getBatch({
    required String farmId,
    required String batchId,
  }) async {
    final data = await api.getBatch(farmId: farmId, batchId: batchId);
    return FlockModel.fromJson(data);
  }
}
