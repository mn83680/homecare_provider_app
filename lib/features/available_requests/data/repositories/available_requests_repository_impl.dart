import 'package:dartz/dartz.dart';
import '../../../../core/errors/Failure.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/local_storage_service.dart';
import '../../domain/entities/service_request_entity.dart';
import '../../domain/repositories/available_requests_repository.dart';
import '../datasources/available_requests_remote_data_source.dart';

class AvailableRequestsRepositoryImpl implements AvailableRequestsRepository {
  final AvailableRequestsRemoteDataSource remoteDataSource;
  final LocalStorageService localStorageService;

  AvailableRequestsRepositoryImpl({
    required this.remoteDataSource,
    required this.localStorageService,
  });

  @override
  Future<Either<Failure, List<ServiceRequestEntity>>> getAvailableRequests({
    String? serviceType,
    bool? showNewOnly,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      // ✅ user_id محفوظ كنص في SharedPreferences
      final userIdStr = await localStorageService.getUserId();
      if (userIdStr == null || userIdStr.isEmpty) {
        return Left(ServerFailure('Missing userId (got 0). Please login/initialize storage.'));
      }

      final userId = int.tryParse(userIdStr);
      if (userId == null || userId <= 0) {
        return Left(ServerFailure('Invalid userId "$userIdStr" (expected positive int).'));
      }

      final models = await remoteDataSource.getAvailableRequests(
        userId: userId,
        serviceType: serviceType,
        showNewOnly: showNewOnly,
        page: page,
        limit: limit,
      );

      // ServiceRequestModel extends ServiceRequestEntity ⇒ التحويل مباشر
      return Right(models.cast<ServiceRequestEntity>());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }
}
