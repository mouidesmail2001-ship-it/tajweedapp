import '../entities/auth_response.dart';
import '../entities/login_request.dart';
import '../entities/register_request.dart';

abstract class AuthRepository {
  Future<AuthResponse> login(LoginRequest request);
  Future<AuthResponse> register(RegisterRequest request);
}
