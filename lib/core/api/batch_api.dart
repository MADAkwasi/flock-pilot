import 'package:dio/dio.dart';
import 'package:flock_pilot/core/api/api_exception.dart';

class BatchApi {
  final Dio dio;

  BatchApi(this.dio);

  Future<Map<String, dynamic>> createBatch({
    required String farmId,
    required String name,
    required String flockType,
    required int initialCount,
    required DateTime startDate,
    String? breed,
    String? source,
  }) async {
    try {
      final response = await dio.post(
        '/flocks/$farmId',
        data: {
          'name': name,
          'flockType': flockType,
          'initialCount': initialCount,
          'startDate': startDate.toIso8601String(),
          if (breed != null && breed.trim().isNotEmpty) 'breed': breed.trim(),
          if (source != null && source.trim().isNotEmpty) 'source': source.trim(),
        },
      );
      final status = response.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw ApiException(
          message: response.data is Map
              ? response.data['message']?.toString() ?? 'Failed to create batch'
              : 'Failed to create batch',
        );
      }
      final data = response.data is Map ? response.data['data'] : null;
      final flock = data is Map ? data['flock'] ?? data : null;
      if (flock is! Map) {
        throw ApiException(message: 'Batch was missing from the response');
      }
      return Map<String, dynamic>.from(flock);
    } on DioException catch (error) {
      throw ApiException(
        message: error.response?.data is Map
            ? error.response?.data['message']?.toString() ??
                  'Failed to create batch'
            : 'Failed to create batch',
      );
    }
  }

  Future<Map<String, dynamic>> getBatch({
    required String farmId,
    required String batchId,
  }) async {
    final res = await dio.get('/flocks/$farmId/flock/$batchId');
    return res.data['data']['flock'];
  }
}
