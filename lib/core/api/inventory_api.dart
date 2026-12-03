import 'package:dio/dio.dart';
import 'package:flock_pilot/core/api/api_exception.dart';
import 'package:flock_pilot/shared/models/inventory_item_model.dart';

class InventoryApi {
  final Dio dio;

  InventoryApi(this.dio);

  Future<List<InventoryModel>> getFarmInventories(String farmId) async {
    try {
      final res = await dio.get('/inventory-items/$farmId');
      _requireSuccess(res, 'Failed to fetch inventory data');
      final data = res.data is Map ? res.data['data'] ?? res.data : res.data;
      final inventoryItems = data is List
          ? data
          : data is Map
          ? data['inventoryItems'] ?? data['items'] ?? data['inventoryItem']
          : null;
      final itemList = inventoryItems is List
          ? inventoryItems
          : inventoryItems is Map
          ? [inventoryItems]
          : const [];

      return itemList
          .whereType<Map>()
          .map(
            (json) => InventoryModel.fromJson(Map<String, dynamic>.from(json)),
          )
          .toList();
    } on DioException catch (e) {
      throw ApiException(
        message: _errorMessage(e) ?? 'Failed to fetch inventory data',
      );
    }
  }

  Future<InventoryItemModel> getInventoryItem(
    String farmId,
    String itemId,
  ) async {
    try {
      final res = await dio.get('/inventory-items/$farmId/item/$itemId');
      _requireSuccess(res, 'Failed to fetch inventory item data');
      final itemJson = _findInventoryItem(res.data, itemId);
      if (itemJson == null) {
        throw ApiException(
          message: 'The inventory item was missing from the server response',
        );
      }
      return InventoryItemModel.fromJson(itemJson);
    } on DioException catch (e) {
      throw ApiException(
        message: _errorMessage(e) ?? 'Failed to fetch inventory item data',
      );
    }
  }

  Future<void> updateInventoryItem({
    required String farmId,
    required String itemId,
    required Map<String, dynamic> payload,
  }) async {
    final response = await dio.patch(
      '/inventory-items/$farmId/item/$itemId',
      data: payload,
    );
    _requireSuccess(response, 'Failed to update inventory item');
  }

  Future<void> adjustInventoryStock({
    required String farmId,
    required String itemId,
    required double quantity,
  }) async {
    final response = await dio.patch(
      '/inventory-items/$farmId/item/$itemId',
      data: {'currentStock': quantity},
    );
    _requireSuccess(response, 'Failed to adjust inventory stock');
  }

  Future<void> deleteInventoryItem({
    required String farmId,
    required String itemId,
  }) async {
    final response = await dio.delete('/inventory-items/$farmId/item/$itemId');
    _requireSuccess(response, 'Failed to delete inventory item');
  }

  void _requireSuccess(Response<dynamic> response, String fallbackMessage) {
    final status = response.statusCode ?? 0;
    if (status >= 200 && status < 300) return;
    final data = response.data;
    final message = data is Map ? data['message']?.toString() : null;
    throw ApiException(message: message ?? fallbackMessage);
  }

  Map<String, dynamic>? _findInventoryItem(dynamic value, String itemId) {
    if (value is List) {
      for (final entry in value) {
        final match = _findInventoryItem(entry, itemId);
        if (match != null) return match;
      }
      return null;
    }
    if (value is! Map) return null;

    final map = Map<String, dynamic>.from(value);
    if (map['id']?.toString() == itemId) {
      return map;
    }

    for (final key in const ['data', 'inventoryItem', 'item']) {
      if (map.containsKey(key)) {
        final match = _findInventoryItem(map[key], itemId);
        if (match != null) return match;
      }
    }
    return null;
  }

  String? _errorMessage(DioException error) {
    final data = error.response?.data;
    return data is Map ? data['message']?.toString() : null;
  }

  //   Future<double> getInventoryStock(String farmId, String itemId) async{
  //  final res = await dio.get('/inventory-items/$farmId/item/$itemId/get-stock');
  //  final {'stock': stock} = res.data;
  //   }
}
