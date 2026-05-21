import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/datasources/units_remote_data_source.dart';
import '../../data/repositories/units_repository_impl.dart';
import '../../domain/repositories/units_repository.dart';
import '../../data/datasources/lessons_remote_data_source.dart';
import '../../data/repositories/lessons_repository_impl.dart';
import '../../domain/repositories/lessons_repository.dart';
import '../../data/datasources/quizzes_remote_data_source.dart';
import '../../data/repositories/quizzes_repository_impl.dart';
import '../../domain/repositories/quizzes_repository.dart';
import '../../data/datasources/analytics_remote_data_source.dart';
import '../../data/repositories/analytics_repository_impl.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../../data/datasources/certificates_remote_data_source.dart';
import '../../data/repositories/certificates_repository_impl.dart';
import '../../domain/repositories/certificates_repository.dart';
import '../../data/datasources/notifications_remote_data_source.dart';
import '../../data/repositories/notifications_repository_impl.dart';
import '../../domain/repositories/notifications_repository.dart';

final sl = GetIt.instance;

Future<void> init({String baseUrl = 'http://localhost:5000/api/'}) async {
  sl.registerLazySingleton<Dio>(
    () => Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 6),
        receiveTimeout: const Duration(seconds: 12),
        sendTimeout: const Duration(seconds: 12),
        contentType: 'application/json',
        headers: {'Accept': 'application/json'},
      ),
    ),
  );
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);
  sl<Dio>().interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = sl<SharedPreferences>().getString('auth_token');
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (e, handler) {
        handler.next(e);
      },
    ),
  );
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(sl<Dio>()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () =>
        AuthRepositoryImpl(sl<AuthRemoteDataSource>(), sl<SharedPreferences>()),
  );
  sl.registerLazySingleton<UnitsRemoteDataSource>(
    () => UnitsRemoteDataSource(sl<Dio>()),
  );
  sl.registerLazySingleton<UnitsRepository>(
    () => UnitsRepositoryImpl(sl<UnitsRemoteDataSource>()),
  );
  sl.registerLazySingleton<LessonsRemoteDataSource>(
    () => LessonsRemoteDataSource(sl<Dio>()),
  );
  sl.registerLazySingleton<LessonsRepository>(
    () => LessonsRepositoryImpl(sl<LessonsRemoteDataSource>()),
  );
  sl.registerLazySingleton<QuizzesRemoteDataSource>(
    () => QuizzesRemoteDataSource(sl<Dio>()),
  );
  sl.registerLazySingleton<QuizzesRepository>(
    () => QuizzesRepositoryImpl(sl<QuizzesRemoteDataSource>()),
  );
  sl.registerLazySingleton<AnalyticsRemoteDataSource>(
    () => AnalyticsRemoteDataSource(sl<Dio>()),
  );
  sl.registerLazySingleton<AnalyticsRepository>(
    () => AnalyticsRepositoryImpl(sl<AnalyticsRemoteDataSource>()),
  );
  sl.registerLazySingleton<CertificatesRemoteDataSource>(
    () => CertificatesRemoteDataSource(sl<Dio>()),
  );
  sl.registerLazySingleton<CertificatesRepository>(
    () => CertificatesRepositoryImpl(sl<CertificatesRemoteDataSource>()),
  );
  sl.registerLazySingleton<NotificationsRemoteDataSource>(
    () => NotificationsRemoteDataSource(sl<Dio>()),
  );
  sl.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(sl<NotificationsRemoteDataSource>()),
  );
}
