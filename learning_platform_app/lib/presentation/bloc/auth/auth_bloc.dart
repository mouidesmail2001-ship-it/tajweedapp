import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import '../../../domain/entities/login_request.dart';
import '../../../domain/entities/register_request.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repo;
  AuthBloc(this.repo) : super(AuthInitial()) {
    on<LoginSubmitted>(_onLogin);
    on<RegisterSubmitted>(_onRegister);
  }

  Future<void> _onLogin(LoginSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final res = await repo.login(LoginRequest(email: event.email, password: event.password));
      emit(AuthSuccess(res));
    } catch (e) {
      String msg = e.toString();
      if (msg.contains('Unauthorized')) {
        msg = 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
      } else if (msg.contains('disabled')) {
        msg = 'الحساب معطل';
      } else if (msg.contains('تعذر الاتصال بالخادم')) {
        msg = 'تعذر الاتصال بالخادم. يرجى تشغيل السيرفر ثم المحاولة مجدداً.';
      }
      emit(AuthFailure(msg));
    }
  }

  Future<void> _onRegister(RegisterSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final res = await repo.register(RegisterRequest(
          firstName: event.firstName,
          lastName: event.lastName,
          email: event.email,
          password: event.password));
      emit(AuthSuccess(res));
    } catch (e) {
      String msg = e.toString();
      if (msg.contains('400')) {
        msg = 'خطأ في البيانات: تأكد من صحة البريد الإلكتروني أو أن الحساب موجود مسبقاً';
      }
      emit(AuthFailure(msg));
    }
  }
}
