// lib/features/available_requests/data/datasources/available_requests_remote_data_source.dart

import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/service_request_model.dart';

abstract class AvailableRequestsRemoteDataSource {
  Future<List<ServiceRequestModel>> getAvailableRequests({
    required String userId,
    String? serviceType,
    bool? showNewOnly,
    int page = 1, // إضافة التقسيم
    int limit = 10, // إضافة التقسيم
  });
}

class AvailableRequestsRemoteDataSourceImpl
    implements AvailableRequestsRemoteDataSource {
  final Dio dio;

  AvailableRequestsRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<ServiceRequestModel>> getAvailableRequests({
    required String userId,
    String? serviceType,
    bool? showNewOnly,
    int page = 1,
    int limit = 10,
  }) async {
    final Map<String, dynamic> queryParameters = {};

    // الحل 1: إضافة providerId إلى الـ Query Parameters (مطلوبة من الخادم)
    queryParameters['providerId'] = userId;
    // الحل 2: إضافة معاملات التقسيم (مطلوبة من الخادم لحل خطأ 404)
    queryParameters['page'] = page;
    queryParameters['limit'] = limit;

    if (serviceType != null) queryParameters['serviceType'] = serviceType;
    if (showNewOnly != null) queryParameters['showNewOnly'] = showNewOnly;

    try {
      final response = await dio.get(
        '/api/provider/requests/',
        queryParameters: queryParameters,

        // الحل 3: إضافة Header الأمني X-User-Id (لحل خطأ 400)
        options: Options(
          headers: {
            'X-User-Id': userId,
          },
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data as List;
        return data.map((json) => ServiceRequestModel.fromJson(json)).toList();
      } else {
        throw ServerException(message: 'Request failed with status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        throw ServerException(message: e.response!.data.toString());
      }
      throw ServerException(message: 'Network error or unknown issue: ${e.message}');
    } catch (e) {
      throw ServerException(message: 'An unknown error occurred.');
    }
  }
}