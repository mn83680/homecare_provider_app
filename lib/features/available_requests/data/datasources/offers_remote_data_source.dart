import 'package:dio/dio.dart';

abstract class OffersRemoteDataSource {
  Future<Map<String, dynamic>> createOffer({
    required int requestId,
    required int providerId,
    required String price,
    required String availableDate, // yyyy-MM-dd
    required String availableTime,  // HH:mm:ss
    required String estimatedDuration,
    String? materials,
    String? description,
  });

  Future<List<Map<String, dynamic>>> listOffers({int page = 1, int limit = 20});

  // --- 🔽 أضف هذه الدالة الجديدة 🔽 ---
  Future<List<Map<String, dynamic>>> listOffersForRequest({
    required int requestId,
    int page = 1,
    int limit = 20,
  });
// --- 🔼 نهاية الإضافة 🔼 ---
}

class OffersRemoteDataSourceImpl implements OffersRemoteDataSource {
  final Dio _dio;
  OffersRemoteDataSourceImpl(this._dio);

  @override
  Future<Map<String, dynamic>> createOffer({
    required int requestId,
    required int providerId,
    required String price,
    required String availableDate,
    required String availableTime,
    required String estimatedDuration,
    String? materials,
    String? description,
  }) async {
    const path = 'offers/';                    // baseUrl = http://..../api/
    final uri = '$path?requestId=$requestId';  // ✅ مثل الموقع

    final body = {
      // ✅ بعض السيرفرات تطلبه في الـ body أيضًا
      'requestId': requestId,
      'providerId': providerId,
      'price': price,                           // string(decimal)
      'availableDate': availableDate,           // yyyy-MM-dd
      'availableTime': availableTime,           // HH:mm:ss
      'estimatedDuration': estimatedDuration,   // string(decimal)
      if (materials != null && materials.isNotEmpty) 'materials': materials,
      if (description != null && description.isNotEmpty) 'description': description,
    };

    try {
      final res = await _dio.post(uri, data: body);
      return Map<String, dynamic>.from(res.data as Map);
    } on DioException catch (e) {
      // ✅ مرّر رسالة السيرفر الفعلية لتظهر للمستخدم
      final serverMsg = (e.response?.data is Map && (e.response!.data['detail'] != null))
          ? e.response!.data['detail'].toString()
          : e.response?.data?.toString();
      throw DioException(
        requestOptions: e.requestOptions,
        response: e.response,
        type: e.type,
        error: serverMsg ?? e.message,
      );
    }
  }

  @override
  Future<List<Map<String, dynamic>>> listOffers({int page = 1, int limit = 20}) async {
    final res = await _dio.get('offers/', queryParameters: {'page': page, 'limit': limit});
    final data = res.data;
    if (data is List) return data.cast<Map<String, dynamic>>();
    if (data is Map && data['results'] is List) {
      return (data['results'] as List).cast<Map<String, dynamic>>();
    }
    return const [];
  }

  // --- 🔽 أضف هذه الدالة الجديدة 🔽 ---
  @override
  Future<List<Map<String, dynamic>>> listOffersForRequest({
    required int requestId,
    int page = 1,
    int limit = 20,
  }) async {
    // نستخدم المسار الصحيح من ملف الـ API
    const String uri = '/customer/offers/';

    final query = <String, dynamic>{
      'requestId': requestId,
      'page': page,
      'limit': limit,
    };

    try {
      final res = await _dio.get(uri, queryParameters: query);
      final data = res.data;
      if (data is List) return data.cast<Map<String, dynamic>>();
      if (data is Map && data['results'] is List) {
        return (data['results'] as List).cast<Map<String, dynamic>>();
      }
      return const [];
    } on DioException catch (e) {
      final serverMsg = (e.response?.data is Map && (e.response!.data['detail'] != null))
          ? e.response!.data['detail'].toString()
          : e.response?.data?.toString();
      throw DioException(
        requestOptions: e.requestOptions,
        response: e.response,
        type: e.type,
        error: serverMsg ?? e.message,
      );
    }
  }
// --- 🔼 نهاية الإضافة 🔼 ---
}