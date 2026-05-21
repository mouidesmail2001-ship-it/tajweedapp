import 'package:dio/dio.dart';
import '../../domain/entities/auth_response.dart';
import '../../domain/entities/login_request.dart';
import '../../domain/entities/register_request.dart';

class AuthRemoteDataSource {
  final Dio dio;
  AuthRemoteDataSource(this.dio);

  Future<AuthResponse> login(LoginRequest request) async {
    try {
      final res = await dio.post('Auth/login', data: {
        'email': request.email,
        'password': request.password,
      });
      return AuthResponse.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.unknown) {
        throw Exception('تعذر الاتصال بالخادم. تأكد أن السيرفر يعمل على http://localhost:5000');
      }
      if (e.response?.statusCode == 401) {
        throw Exception('Unauthorized');
      }
      throw Exception('خطأ في الاتصال (${e.response?.statusCode ?? 'network'})');
    }
  }

  Future<AuthResponse> register(RegisterRequest request) async {
    try {
      final res = await dio.post('Auth/register', data: {
        'firstName': request.firstName,
        'lastName': request.lastName,
        'email': request.email,
        'password': request.password,
      });
      return AuthResponse.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.unknown) {
        throw Exception('تعذر الاتصال بالخادم. تأكد أن السيرفر يعمل على http://localhost:5000');
      }
      if (e.response?.statusCode == 400) {
        throw Exception('400');
      }
      throw Exception('خطأ في الاتصال (${e.response?.statusCode ?? 'network'})');
    }
  }
}
