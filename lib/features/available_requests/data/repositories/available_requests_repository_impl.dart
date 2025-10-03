// lib/features/available_requests/data/repositories/available_requests_repository_impl.dart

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
      final userId = await localStorageService.getUserId();
      if (userId == null) {
        // إذا كان الـ userId فارغاً، يتم إرجاع خطأ يدل على عدم تسجيل الدخول
        return Left(ServerFailure('User not logged in.'));
      }

      final result = await remoteDataSource.getAvailableRequests(
        // 🛠️ التعديل هنا: استخدام عامل التأكيد القسري '!'
        // لحل خطأ Compiler في السطر 44 بعد التأكد من عدم قابليته للـ Null.
        userId: userId!,
        serviceType: serviceType,
        showNewOnly: showNewOnly,
        page: page,
        limit: limit,
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message ?? 'An unexpected ServerException occurred.'));
    }
  }
}