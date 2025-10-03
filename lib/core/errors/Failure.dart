// lib/core/errors/failures.dart
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

/// الفئة الأساسية لجميع أنواع الإخفاقات في النظام
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

/// فشل الخادم (API / Server Errors)
class ServerFailure extends Failure {
  const ServerFailure(String message) : super(message);

  /// Factory لتحويل DioException إلى Failure مفهوم
  factory ServerFailure.fromDioException(DioException dioException) {
    switch (dioException.type) {
      case DioExceptionType.connectionTimeout:
        return const ServerFailure('انتهت مهلة الاتصال بالخادم.');
      case DioExceptionType.sendTimeout:
        return const ServerFailure('انتهت مهلة إرسال البيانات إلى الخادم.');
      case DioExceptionType.receiveTimeout:
        return const ServerFailure('انتهت مهلة استقبال البيانات من الخادم.');
      case DioExceptionType.badResponse:
        return ServerFailure.fromResponse(
          dioException.response?.statusCode,
          dioException.response?.data,
        );
      case DioExceptionType.cancel:
        return const ServerFailure('تم إلغاء الطلب إلى الخادم.');
      case DioExceptionType.connectionError:
        return const ServerFailure(
            'خطأ في الاتصال، يرجى التحقق من اتصالك بالإنترنت.');
      case DioExceptionType.unknown:
        if (dioException.message != null &&
            dioException.message!.contains('SocketException')) {
          return const ServerFailure('لا يوجد اتصال بالإنترنت.');
        }
        return const ServerFailure('حدث خطأ غير متوقع.');
      default:
        return const ServerFailure('حدث خطأ ما، يرجى المحاولة مرة أخرى.');
    }
  }

  /// Factory لتحويل استجابة الخادم (statusCode + body) إلى رسالة مفهومة
  factory ServerFailure.fromResponse(int? statusCode, dynamic response) {
    if (statusCode == 400 || statusCode == 401 || statusCode == 403) {
      if (response is Map<String, dynamic>) {
        final buffer = StringBuffer();
        response.forEach((key, value) {
          if (value is List) {
            buffer.writeln(value.join(', '));
          } else {
            buffer.writeln(value.toString());
          }
        });
        return ServerFailure(buffer.toString().trim());
      }
      return const ServerFailure('استجابة غير صالحة من الخادم.');
    } else if (statusCode == 404) {
      return const ServerFailure('المورد المطلوب غير موجود.');
    } else if (statusCode == 500) {
      return const ServerFailure('خطأ داخلي في الخادم، يرجى المحاولة لاحقًا.');
    } else {
      return ServerFailure(
          'حدث خطأ أثناء الاتصال بالخادم. رمز الحالة: $statusCode');
    }
  }
}

/// فشل التخزين المؤقت (Cache Errors)
class CacheFailure extends Failure {
  const CacheFailure([String message = 'فشل في جلب البيانات من الكاش.'])
      : super(message);
}
