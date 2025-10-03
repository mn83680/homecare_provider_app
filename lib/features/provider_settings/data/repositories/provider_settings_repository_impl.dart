import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../domain/entities/technical_profile.dart';
import '../../domain/entities/user_account.dart';
import '../../domain/repositories/provider_settings_repository.dart';
import '../datasources/provider_settings_remote_data_source.dart';

// تعريف بسيط لكلاس الأخطاء
class ServerFailure extends Failure {
  ServerFailure(String message) : super(message);
}

class ProviderSettingsRepositoryImpl implements ProviderSettingsRepository {
  final ProviderSettingsRemoteDataSource remoteDataSource;

  ProviderSettingsRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, UserAccount>> getAccountDetails(String userId) async {
    try {
      final userAccountModel = await remoteDataSource.getAccountDetails(userId);
      return Right(userAccountModel); // Right side for success
    } on DioException catch (e) {
      return Left(ServerFailure('Failed to load account details: ${e.message}'));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, TechnicalProfile>> getTechnicalProfile(String userId) async {
    try {
      final technicalProfileModel = await remoteDataSource.getTechnicalProfile(userId);
      return Right(technicalProfileModel);
    } on DioException catch (e) {
      return Left(ServerFailure('Failed to load technical profile: ${e.message}'));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, UserAccount>> updateAccountDetails(String userId, Map<String, dynamic> data) async {
    try {
      final updatedAccount = await remoteDataSource.updateAccountDetails(userId, data);
      return Right(updatedAccount);
    } on DioException catch (e) {
      return Left(ServerFailure('Failed to update account: ${e.response?.data['detail'] ?? e.message}'));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, TechnicalProfile>> updateTechnicalProfile(String userId, Map<String, dynamic> data) async {
    try {
      final updatedProfile = await remoteDataSource.updateTechnicalProfile(userId, data);
      return Right(updatedProfile);
    } on DioException catch (e) {
      return Left(ServerFailure('Failed to update technical profile: ${e.response?.data['detail'] ?? e.message}'));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount(String userId) async {
    try {
      await remoteDataSource.deleteAccount(userId);
      return const Right(null); // Success, no data to return
    } on DioException catch (e) {
      return Left(ServerFailure('Failed to delete account: ${e.message}'));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred.'));
    }
  }
}