import 'package:flock_pilot/data/farm_repository.dart';
import 'package:flock_pilot/shared/models/farm_model.dart';
import 'package:flock_pilot/state/farm_state.dart';
import 'package:flutter_riverpod/legacy.dart';

class FarmNotifier extends StateNotifier<FarmState> {
  final FarmRepository _repo;

  FarmNotifier(this._repo) : super(FarmState());

  Future<FarmModel> createFarm({
    required String name,
    String? location,
    String? description,
    String? farmType,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final farm = await _repo.createFarm(
        name: name,
        location: location,
        description: description,
        farmType: farmType,
      );
      state = state.copyWith(isLoading: false, farm: farm, error: null);
      return farm;
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error.toString());
      rethrow;
    }
  }

  Future<void> loadFarm(String farmId) async {
    state = state.copyWith(isLoading: true);

    try {
      final farm = await _repo.getFarm(farmId);

      state = state.copyWith(isLoading: false, farm: farm);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void clearFarm() {
    state = FarmState(farm: null, isLoading: false, error: null);
  }
}
