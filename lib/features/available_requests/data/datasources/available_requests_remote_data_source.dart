import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/service_request_model.dart';

abstract class AvailableRequestsRemoteDataSource {
  Future<List<ServiceRequestModel>> getAvailableRequests({
    required int userId,           // نستخدمه كـ providerId في الكويري
    String? serviceType,
    bool? showNewOnly,             // لن نرسلها إلا إذا كانت true
    int page = 1,
    int limit = 10,
  });
}

class AvailableRequestsRemoteDataSourceImpl
    implements AvailableRequestsRemoteDataSource {
  final Dio _dio;
  AvailableRequestsRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<List<ServiceRequestModel>> getAvailableRequests({
    required int userId,
    String? serviceType,
    bool? showNewOnly,
    int page = 1,
    int limit = 10,
  }) async {
    // يجب أن يطابق المسار لوج السيرفر لديك
    const String uri = '/provider/requests/';

    final query = <String, dynamic>{
      'providerId': userId,
      'page': page,
      'limit': limit,
      // serviceType: لا نرسلها إن كانت null/فارغة
      if (serviceType != null && serviceType.isNotEmpty) 'serviceType': serviceType,
      // showNewOnly: لا نرسلها إلا إذا كانت true (مطابقة لسلوك الموقع)
      if (showNewOnly == true) 'showNewOnly': true,
    };

    try {
      final response = await _dio.get(uri, queryParameters: query);

      final data = response.data;
      List list;

      if (data is List) {
        list = data;
      } else if (data is Map && data['results'] is List) {
        list = data['results'] as List;
      } else if (data is Map && data['data'] is List) {
        list = data['data'] as List;
      } else {
        throw ServerException(message: 'Unexpected response shape from $uri');
      }

      return list
          .map((e) => ServiceRequestModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } on DioException catch (e) {
      final msg = e.response?.data?.toString() ?? e.message ?? 'Network error';
      throw ServerException(message: msg);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
