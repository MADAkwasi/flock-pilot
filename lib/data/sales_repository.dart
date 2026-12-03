import 'package:flock_pilot/core/api/sales_api.dart';

class SalesRepository {
  final SalesApi api;

  SalesRepository(this.api);

  Future<void> createSale({
    required String farmId,
    required Map<String, dynamic> payload,
  }) {
    return api.createSale(farmId: farmId, payload: payload);
  }

  Future<void> updateSale({
    required String farmId,
    required String saleId,
    required Map<String, dynamic> payload,
  }) {
    return api.updateSale(farmId: farmId, saleId: saleId, payload: payload);
  }

  Future<void> deleteSale({
    required String farmId,
    required String saleId,
  }) {
    return api.deleteSale(farmId: farmId, saleId: saleId);
  }
}
