import '../entities/user_account.dart';
import '../entities/technical_profile.dart';

// Using Either for functional error handling
import 'package:dartz/dartz.dart';

abstract class ProviderSettingsRepository {
  Future<Either<Failure, UserAccount>> getAccountDetails(String userId);
  Future<Either<Failure, TechnicalProfile>> getTechnicalProfile(String userId);
  Future<Either<Failure, UserAccount>> updateAccountDetails(String userId, Map<String, dynamic> data);
  Future<Either<Failure, TechnicalProfile>> updateTechnicalProfile(String userId, Map<String, dynamic> data);
  Future<Either<Failure, void>> deleteAccount(String userId);
}

// A simple Failure class
class Failure {
  final String message;
  Failure(this.message);
}