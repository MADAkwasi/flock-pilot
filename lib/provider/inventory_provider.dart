import 'package:flock_pilot/core/api/inventory_api.dart';
import 'package:flock_pilot/provider/auth_provider.dart';
import 'package:flock_pilot/shared/models/inventory_item_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final inventoryApiProvider = Provider<InventoryApi>((ref) {
  return InventoryApi(ref.read(dioProvider));
});

final farmInventoriesProvider = FutureProvider.family<List<InventoryModel>, String>(
  (ref, farmId) => ref.read(inventoryApiProvider).getFarmInventories(farmId),
);

final archivedInventoriesProvider =
    FutureProvider.family<List<InventoryModel>, String>(
      (ref, farmId) => ref
          .read(inventoryApiProvider)
          .getArchivedFarmInventories(farmId),
    );

final inventoryItemProvider = FutureProvider.family<InventoryItemModel,
    ({String farmId, String itemId})>((ref, params) {
  return ref
      .read(inventoryApiProvider)
      .getInventoryItem(params.farmId, params.itemId);
});
