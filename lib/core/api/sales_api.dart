import 'package:dio/dio.dart';
import 'package:flock_pilot/core/api/api_exception.dart';

class SalesApi {
  final Dio dio;

  SalesApi(this.dio);

  Future<void> createSale({
    required String farmId,
    required Map<String, dynamic> payload,
  }) async {
    try {
      await dio.post('/sales/$farmId', data: payload);
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'Failed to create sale';
      throw ApiException(message: message);
    }
  }

  Future<void> updateSale({
    required String farmId,
    required String saleId,
    required Map<String, dynamic> payload,
  }) async {
    final response = await dio.patch(
      '/sales/$farmId/sale/$saleId',
      data: payload,
    );

    if (response.statusCode != 200) {
      throw ApiException(
        message: response.data['message'] ?? 'Failed to update sale',
      );
    }
  }

  Future<void> deleteSale({
    required String farmId,
    required String saleId,
  }) async {
    final response = await dio.delete('/sales/$farmId/sale/$saleId');

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw ApiException(
        message: response.data['message'] ?? 'Failed to delete sale',
      );
    }
  }
}
