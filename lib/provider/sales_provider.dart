import 'package:flock_pilot/core/api/sales_api.dart';
import 'package:flock_pilot/data/sales_repository.dart';
import 'package:flock_pilot/provider/auth_provider.dart';
import 'package:flock_pilot/provider/farm_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final salesApiProvider = Provider<SalesApi>((ref) {
  return SalesApi(ref.read(dioProvider));
});

final salesRepositoryProvider = Provider<SalesRepository>((ref) {
  return SalesRepository(ref.read(salesApiProvider));
});

final salesControllerProvider =
    StateNotifierProvider<SalesController, AsyncValue<void>>((ref) {
      return SalesController(ref.read(salesRepositoryProvider), ref);
    });

class SalesController extends StateNotifier<AsyncValue<void>> {
  final SalesRepository _repo;
  final Ref ref;

  SalesController(this._repo, this.ref) : super(const AsyncValue.data(null));

  Future<void> createSale(Map<String, dynamic> payload) async {
    state = const AsyncValue.loading();

    try {
      final farm = ref.read(farmProvider).farm;
      if (farm == null) {
        throw Exception('No farm selected');
      }

      await _repo.createSale(farmId: farm.id, payload: payload);
      await ref.read(farmProvider.notifier).loadFarm(farm.id);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}
