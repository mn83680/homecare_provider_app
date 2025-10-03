import 'package:dio/dio.dart';
// تم حذف الاستيرادات غير المستخدمة:
// import '../../../../core/auth_client.dart';
// import '../../../../core/local_storage_service.dart';
import '../models/technical_profile_model.dart';
import '../models/user_account_model.dart';

abstract class ProviderSettingsRemoteDataSource {
  Future<UserAccountModel> getAccountDetails(String userId);
  Future<TechnicalProfileModel> getTechnicalProfile(String userId);
  Future<UserAccountModel> updateAccountDetails(String userId, Map<String, dynamic> data);
  Future<TechnicalProfileModel> updateTechnicalProfile(String userId, Map<String, dynamic> data);
  Future<void> deleteAccount(String userId);
}

class ProviderSettingsRemoteDataSourceImpl implements ProviderSettingsRemoteDataSource {
  final Dio _dio;

  ProviderSettingsRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  String _handleDioError(DioException e, String defaultMessage) {
    if (e.response != null) {
      // حاول استخراج رسالة الخطأ من استجابة الخادم
      final errorMessage = e.response!.data is Map
          ? e.response!.data['message'] ?? e.response!.data['detail']
          : null;
      return errorMessage?.toString() ?? '$defaultMessage: Status ${e.response!.statusCode}';
    } else if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.sendTimeout || e.type == DioExceptionType.receiveTimeout || e.type == DioExceptionType.connectionError) {
      return 'Connection problem. Check your internet or server address.';
    }
    return defaultMessage;
  }

  @override
  Future<UserAccountModel> getAccountDetails(String userId) async {
    try {
      final response = await _dio.get('/users/me/$userId/');
      return UserAccountModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_handleDioError(e, 'Failed to get account details due to a network error'));
    } catch (e) {
      throw Exception('Failed to get account details: $e');
    }
  }

  @override
  Future<TechnicalProfileModel> getTechnicalProfile(String userId) async {
    try {
      final response = await _dio.get('/users/tech-profiles/by-user/$userId/');
      if (response.data is List && response.data.isNotEmpty) {
        return TechnicalProfileModel.fromJson(response.data[0]);
      } else {
        // إذا لم يكن هناك ملف تقني موجود، قم بإرجاع ملف افتراضي
        return const TechnicalProfileModel(
          bio: '',
          yearsInBusiness: 0,
          employeeCount: 1,
          serviceCategories: [],
          serviceRegions: [],
          availability: {},
        );
      }
    } on DioException catch (e) {
      throw Exception(_handleDioError(e, 'Failed to get technical profile due to a network error'));
    } catch (e) {
      throw Exception('Failed to get technical profile: $e');
    }
  }

  @override
  Future<UserAccountModel> updateAccountDetails(String userId, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('/users/account/$userId/update/', data: data);
      return UserAccountModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_handleDioError(e, 'Failed to update account details due to a network error'));
    } catch (e) {
      throw Exception('Failed to update account details: $e');
    }
  }

  @override
  Future<TechnicalProfileModel> updateTechnicalProfile(String userId, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('/users/tech-profiles/$userId/update/', data: data);
      return TechnicalProfileModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_handleDioError(e, 'Failed to update technical profile due to a network error'));
    } catch (e) {
      throw Exception('Failed to update technical profile: $e');
    }
  }

  @override
  Future<void> deleteAccount(String userId) async {
    try {
      await _dio.delete('/users/account/$userId/delete/');
    } on DioException catch (e) {
      throw Exception(_handleDioError(e, 'Failed to delete account due to a network error'));
    } catch (e) {
      throw Exception('Failed to delete account: $e');
    }
  }
}
