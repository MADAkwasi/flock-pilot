import 'package:dio/dio.dart';
import 'package:flock_pilot/core/api/api_exception.dart';
import 'package:flock_pilot/shared/models/farm_model.dart';

class FarmApi {
  final Dio dio;

  FarmApi(this.dio);

  Future<FarmModel> createFarm({
    required String name,
    String? location,
    String? description,
    String? farmType,
  }) async {
    try {
      final response = await dio.post(
        '/farms',
        data: {
          'name': name,
          if (location != null && location.trim().isNotEmpty)
            'location': location.trim(),
          if (description != null && description.trim().isNotEmpty)
            'description': description.trim(),
          'farmType': ?farmType,
        },
      );
      final status = response.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw ApiException(
          message: response.data is Map
              ? response.data['message']?.toString() ?? 'Failed to create farm'
              : 'Failed to create farm',
        );
      }
      final data = response.data is Map ? response.data['data'] : null;
      final farmJson = data is Map ? data['farm'] ?? data : null;
      if (farmJson is! Map) {
        throw ApiException(message: 'Farm was missing from the response');
      }
      return FarmModel.fromJson(Map<String, dynamic>.from(farmJson));
    } on DioException catch (error) {
      throw ApiException(
        message: error.response?.data is Map
            ? error.response?.data['message']?.toString() ??
                  'Failed to create farm'
            : 'Failed to create farm',
      );
    }
  }

  Future<FarmModel> getFarm(String farmId) async {
    try {
      final res = await dio.get('/farms/$farmId');

      final data = res.data['data'];

      final farmJson = data['farm'] ?? data;

      final farm = FarmModel.fromJson(farmJson);

      return farm;
    } on DioException catch (e) {
      throw ApiException(
        message: e.response?.data['message'] ?? 'Failed to fetch farm data',
      );
    }
  }
}
