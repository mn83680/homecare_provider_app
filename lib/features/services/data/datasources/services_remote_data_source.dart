import 'package:dio/dio.dart';
import '../../../../../core/ApiClient.dart';
import '../../../services_management/data/models/service_model.dart';

abstract class ServicesRemoteDataSource {
  Future<List<ServiceModel>> getServiceCategories();
}

class ServicesRemoteDataSourceImpl implements ServicesRemoteDataSource {
  final Dio _dio;
  ServicesRemoteDataSourceImpl({Dio? dio}) : _dio = dio ?? ApiClient.create();

  @override
  Future<List<ServiceModel>> getServiceCategories() async {
    final res = await _dio.get('service-categories/');
    final data = res.data;

    final List list = data is List
        ? data
        : (data is Map && data['results'] is List ? data['results'] : <dynamic>[]);

    return list
        .map((e) => ServiceModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
