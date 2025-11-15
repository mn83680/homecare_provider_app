// lib/features/provider_rating/data/datasources/rating_remote_data_source.dart
import 'package:dio/dio.dart';

import '../models/provider_aggregate_model.dart';
import '../models/review_model.dart';
import '../../../../core/rating_api_client.dart';

abstract class RatingRemoteDataSource {
  Future<List<ReviewModel>> getProviderReviews({
    required int providerId,
    int page,
    int limit,
  });

  Future<List<ProviderAggregateModel>> getProviderAggregates({
    required int providerId,
    int page,
    int limit,
  });
}

class RatingRemoteDataSourceImpl implements RatingRemoteDataSource {
  final Dio dio;

  RatingRemoteDataSourceImpl({Dio? dio})
      : dio = dio ?? RatingApiClient.create();

  List<dynamic> _extractList(dynamic data) {
    // إذا الريسبونس أصلاً List
    if (data is List) {
      return data;
    }

    // إذا Map (كائن) نحاول نقرأ الحقل المناسب
    if (data is Map<String, dynamic>) {
      if (data['results'] is List) {
        return data['results'] as List;
      }
      if (data['data'] is List) {
        return data['data'] as List;
      }
      if (data['items'] is List) {
        return data['items'] as List;
      }
    }

    throw Exception('Unexpected response format: $data');
  }

  @override
  Future<List<ReviewModel>> getProviderReviews({
    required int providerId,
    int page = 1,
    int limit = 50,
  }) async {
    final response = await dio.get(
      '/reviews/',
      queryParameters: {
        'page': page,
        'limit': limit,
        'provider': providerId,
      },
    );

    final list = _extractList(response.data);
    return list
        .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<ProviderAggregateModel>> getProviderAggregates({
    required int providerId,
    int page = 1,
    int limit = 1,
  }) async {
    final response = await dio.get(
      '/aggregates/',
      queryParameters: {
        'page': page,
        'limit': limit,
        'provider': providerId,
      },
    );

    final list = _extractList(response.data);
    return list
        .map((e) => ProviderAggregateModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
