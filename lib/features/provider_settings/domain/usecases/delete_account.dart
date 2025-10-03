import 'package:dartz/dartz.dart';
import '../repositories/provider_settings_repository.dart';

class DeleteAccount {
  final ProviderSettingsRepository repository;

  DeleteAccount(this.repository);

  Future<Either<Failure, void>> call(String userId) {
    return repository.deleteAccount(userId);
  }
}