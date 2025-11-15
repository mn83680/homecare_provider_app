// lib/core/auth_client.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'local_storage_service.dart';

/// ✅ مخصص لتسجيل الدخول فقط
class ApiClient {
  static Dio create() {
    final dio = Dio(
      BaseOptions(
        //baseUrl: "http://10.160.91.8:9000/api/",
        //baseUrl: "http://10.24.229.8:9000/api/",
        //baseUrl: "http://192.168.10.69:9000/api/", //school
        baseUrl: "http://192.168.0.168:9000/api/", // User Management Service
        connectTimeout: const Duration(seconds: 25),
        receiveTimeout: const Duration(seconds: 25),
      ),
    );

    final storage = LocalStorageService();

    // ✅ إضافة Interceptor لضمان إضافة التوكن لجميع الطلبات بعد تسجيل الدخول
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await storage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Token $token';
          }
          debugPrint("🟡 Sending request to: ${options.uri}");
          debugPrint("🟡 Headers: ${options.headers}");
          return handler.next(options);
        },
        onError: (e, handler) {
          debugPrint("❌ Dio Error: ${e.message}");
          return handler.next(e);
        },
      ),
    );

    return dio;
  }
}