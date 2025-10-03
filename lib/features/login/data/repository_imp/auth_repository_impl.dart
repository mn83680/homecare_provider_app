// lib/features/login/data/repository_imp/auth_repository_impl.dart

import 'package:flutter/foundation.dart';

import '../../../../core/local_storage_service.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/repossitory/auth_repository.dart';
import '../DataSource/auth_remote_data_source.dart';


class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final LocalStorageService storage;

  // Constructor الذي تم إرساله ويجب استخدامه
  AuthRepositoryImpl(this.remoteDataSource, {LocalStorageService? storage})
      : storage = storage ?? LocalStorageService();

  @override
  Future<UserEntity> login(String email, String password) async {
    final result = await remoteDataSource.login(email, password);

    final token = result['access'] ?? result['access_token'] ?? result['token'];
    final refresh = result['refresh'] ?? result['refresh_token'] ?? '';

    if (token == null) {
      throw Exception("❌ الرد من السيرفر لا يحتوي على token صالح.");
    }

    await storage.saveToken(token.toString(), refresh.toString());

    final allUsers = await remoteDataSource.fetchUsersList();

    final userMap = allUsers.firstWhere(
          (user) => user['email'] == email,
      orElse: () => throw Exception("❌ لم يتم العثور على المستخدم في قائمة المستخدمين."),
    );

    final userId = userMap['id'];

    await storage.saveUserId(userId.toString());

    final userData = await remoteDataSource.fetchUser(userId);

    final userWithToken = UserEntity.fromMap(userData, token.toString());

    return userWithToken;
  }

  @override
  Future<UserEntity> fetchUser() async {
    final userId = await storage.getUserId();
    final token = await storage.getToken();

    if (userId == null || token == null) {
      throw Exception("User ID or Token not found.");
    }

    // ⚠️ يتم تحويل userId إلى int هنا
    final userData = await remoteDataSource.fetchUser(int.parse(userId));

    return UserEntity.fromMap(userData, token);
  }
}