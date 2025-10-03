import 'package:dartz/dartz.dart';
import '../repositories/provider_settings_repository.dart';
import '../entities/user_account.dart';
import '../entities/technical_profile.dart';

// يمكننا دمج جلب البيانات في حالة استخدام واحدة لتسهيل الأمر
class FetchProviderSettings {
  final ProviderSettingsRepository repository;

  FetchProviderSettings(this.repository);

  // The call method returns a tuple of the two results
  Future<Tuple2<Either<Failure, UserAccount>, Either<Failure, TechnicalProfile>>> call(String userId) async {
    final accountResult = await repository.getAccountDetails(userId);
    final profileResult = await repository.getTechnicalProfile(userId);
    return Tuple2(accountResult, profileResult);
  }
}