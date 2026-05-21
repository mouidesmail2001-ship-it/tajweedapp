import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/auth_response.dart';
import '../../domain/entities/login_request.dart';
import '../../domain/entities/register_request.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;
  final SharedPreferences prefs;
  AuthRepositoryImpl(this.remote, this.prefs);

  @override
  Future<AuthResponse> login(LoginRequest request) async {
    final res = await remote.login(request);
    await prefs.setString('auth_token', res.token);
    await prefs.setString('auth_role', res.role);
    return res;
  }

  @override
  Future<AuthResponse> register(RegisterRequest request) async {
    final res = await remote.register(request);
    await prefs.setString('auth_token', res.token);
    await prefs.setString('auth_role', res.role);
    return res;
  }
}
