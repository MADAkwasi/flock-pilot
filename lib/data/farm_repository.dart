import 'package:flock_pilot/core/api/farm_api.dart';
import 'package:flock_pilot/shared/models/farm_model.dart';

class FarmRepository {
  final FarmApi api;

  FarmRepository(this.api);

  Future<FarmModel> createFarm({
    required String name,
    String? location,
    String? description,
    String? farmType,
  }) {
    return api.createFarm(
      name: name,
      location: location,
      description: description,
      farmType: farmType,
    );
  }

  Future<FarmModel> getFarm(String farmId) async {
    return api.getFarm(farmId);
  }
}
