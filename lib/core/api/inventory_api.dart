import 'package:dio/dio.dart';
import 'package:flock_pilot/core/api/api_exception.dart';
import 'package:flock_pilot/shared/models/inventory_item_model.dart';

class InventoryApi {
  final Dio dio;

  InventoryApi(this.dio);

  Future<List<InventoryModel>> getFarmInventories(String farmId) async {
    return _getInventoryList(farmId, archived: false);
  }

  Future<List<InventoryModel>> getArchivedFarmInventories(
    String farmId,
  ) async {
    return _getInventoryList(farmId, archived: true);
  }

  Future<List<InventoryModel>> _getInventoryList(
    String farmId, {
    required bool archived,
  }) async {
    try {
      final path = archived
          ? '/inventory-items/$farmId/archived'
          : '/inventory-items/$farmId';
      final res = await dio.get(path);
      _requireSuccess(res, 'Failed to fetch inventory data');
      final data = res.data is Map ? res.data['data'] ?? res.data : res.data;
      final inventoryItems = data is List
          ? data
          : data is Map
          ? data['inventoryItems'] ??
                data['archivedInventoryItems'] ??
                data['archivedItems'] ??
                data['items'] ??
                data['inventoryItem']
          : null;
      final itemList = inventoryItems is List
          ? inventoryItems
          : inventoryItems is Map
          ? [inventoryItems]
          : const [];

      final items = itemList
          .whereType<Map>()
          .map((json) => Map<String, dynamic>.from(json))
          .toList();
      return Future.wait(
        items.map((json) async {
          final item = InventoryModel.fromJson(json);
          final stock = await _readInventoryStock(
            farmId,
            item.id,
            fallback: item.currentStock,
          );
          return InventoryModel(
            id: item.id,
            farmId: item.farmId,
            name: item.name,
            category: item.category,
            unit: item.unit,
            reorderLevel: item.reorderLevel,
            costPerUnit: item.costPerUnit,
            currentStock: stock,
          );
        }),
      );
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
      final item = InventoryItemModel.fromJson(itemJson);
      final stock = await _readInventoryStock(
        farmId,
        itemId,
        fallback: item.currentStock,
      );
      return InventoryItemModel(
        id: item.id,
        farmId: item.farmId,
        name: item.name,
        category: item.category,
        unit: item.unit,
        reorderLevel: item.reorderLevel,
        costPerUnit: item.costPerUnit,
        currentStock: stock,
        createdAt: item.createdAt,
        feedLog: item.feedLog,
        expense: item.expense,
        transactions: item.transactions,
      );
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
    required double newQuantity,
    String? reason,
  }) async {
    final response = await dio.post(
      '/inventory-items/$farmId/item/$itemId/adjust-stock',
      data: {
        'newQuantity': newQuantity,
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
    );
    _requireSuccess(response, 'Failed to adjust inventory stock');
  }

  Future<void> clearInventoryStock({
    required String farmId,
    required String itemId,
    String? reason,
  }) async {
    final response = await dio.post(
      '/inventory-items/$farmId/item/$itemId/clear-stock',
      data: {
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
    );
    _requireSuccess(response, 'Failed to clear inventory stock');
  }

  Future<void> archiveInventoryItem({
    required String farmId,
    required String itemId,
  }) async {
    final response = await dio.patch(
      '/inventory-items/$farmId/item/$itemId/archive',
    );
    _requireSuccess(response, 'Failed to archive inventory item');
  }

  Future<void> restoreInventoryItem({
    required String farmId,
    required String itemId,
  }) async {
    final response = await dio.patch(
      '/inventory-items/$farmId/item/$itemId/restore',
    );
    _requireSuccess(response, 'Failed to restore inventory item');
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

  Future<double> getInventoryStock(String farmId, String itemId) async {
    try {
      final res = await dio.get(
        '/inventory-items/$farmId/item/$itemId/get-stock',
      );
      _requireSuccess(res, 'Failed to fetch inventory stock');
      final data = res.data;
      final payload = data is Map ? data['data'] ?? data : data;
      final stock = payload is Map ? payload['stock'] : null;
      if (stock is num) return stock.toDouble();
      final parsedStock = double.tryParse(stock?.toString() ?? '');
      if (parsedStock != null) return parsedStock;
      throw ApiException(
        message: 'The stock value was missing from the response',
      );
    } on DioException catch (e) {
      throw ApiException(
        message: _errorMessage(e) ?? 'Failed to fetch inventory stock',
      );
    }
  }

  Future<double?> _readInventoryStock(
    String farmId,
    String itemId, {
    required double? fallback,
  }) async {
    try {
      return await getInventoryStock(farmId, itemId);
    } on ApiException {
      return fallback;
    }
  }
}
