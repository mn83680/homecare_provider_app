import 'package:dio/dio.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/Failure.dart';
import '../../domain/entities/service_provider_registration_params.dart';
import '../../domain/repositories/register_repository.dart';
import '../datasources/register_remote_data_source.dart';
import '../models/registration_response_model.dart';
import '../models/service_provider_registration_model.dart';

class RegisterRepositoryImpl implements RegisterRepository {
  final RegisterRemoteDataSource remoteDataSource;

  RegisterRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, RegistrationResponseModel>> registerServiceProvider(
      ServiceProviderRegistrationParams params) async {
    try {
      final model = ServiceProviderRegistrationModel.fromDomain(params);
      final result = await remoteDataSource.registerServiceProvider(model);
      return Right(result);
    } on DioException catch (e) {
      return Left(ServerFailure.fromDioException(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}