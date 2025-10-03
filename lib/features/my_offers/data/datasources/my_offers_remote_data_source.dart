import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/offer_model.dart';

abstract class MyOffersRemoteDataSource {
  Future<List<OfferModel>> fetchMyOffers({String? status});
}

class MyOffersRemoteDataSourceImpl implements MyOffersRemoteDataSource {
  final Dio dio;

  MyOffersRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<OfferModel>> fetchMyOffers({String? status}) async {
    // ❗️ هذا هو المسار الذي سنستخدمه بناءً على الوثائق
    // يمكنك تغييره إلى /provider/offers/ إذا كان هذا هو المسار الصحيح لديك
    const endpoint = '/api/provider/offers/';

    final queryParameters = <String, dynamic>{};
    if (status != null && status != 'all') {
      queryParameters['status'] = status;
    }

    try {
      final response = await dio.get(endpoint, queryParameters: queryParameters);

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> offersJson = response.data as List;
        return offersJson.map((json) => OfferModel.fromJson(json)).toList();
      } else {
        throw ServerException(message: 'Failed to fetch offers');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network Error');
    } catch (e) {
      throw ServerException(message: 'An unexpected error occurred');
    }
  }
}