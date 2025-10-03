import 'package:dio/dio.dart';
import '../models/registration_response_model.dart';
import '../models/service_provider_registration_model.dart';

abstract class RegisterRemoteDataSource {
  Future<RegistrationResponseModel> registerServiceProvider(
      ServiceProviderRegistrationModel model);
}

class RegisterRemoteDataSourceImpl implements RegisterRemoteDataSource {
  final Dio dio;

  RegisterRemoteDataSourceImpl({required this.dio});

  @override
  Future<RegistrationResponseModel> registerServiceProvider(
      ServiceProviderRegistrationModel model) async {
    final response = await dio.post(
      '/auth/register/provider',
      data: model.toJson(),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return RegistrationResponseModel.fromJson(response.data);
    } else {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        error: 'Failed to register provider',
      );
    }
  }
}