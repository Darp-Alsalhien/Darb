import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../core/network/api_client.dart';
import '../core/network/api_response.dart';
import '../core/network/mutation_client.dart';
import '../core/storage/token_store.dart';
import '../features/attendance/data/datasources/attendance_remote_datasource.dart';
import '../features/attendance/data/repositories/attendance_repository_impl.dart';
import '../features/attendance/domain/repositories/attendance_repository.dart';
import '../features/attendance/domain/use_cases/create_attendance_use_case.dart';
import '../features/attendance/domain/use_cases/submit_excuse_use_case.dart';
import '../features/attendance/domain/use_cases/update_attendance_use_case.dart';
import '../features/attendance/presentation/create/create_attendance_cubit.dart';
import '../features/attendance/presentation/edit/edit_attendance_cubit.dart';
import '../features/attendance/presentation/excuse/submit_excuse_cubit.dart';
import '../features/auth/data/datasources/auth_remote_datasource.dart';
import '../features/auth/data/dto/auth_dto.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/data/session_cache.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/domain/use_cases/login_use_case.dart';
import '../features/auth/presentation/session/auth_session_cubit.dart';
import '../features/circles/data/datasources/circle_remote_datasource.dart';
import '../features/circles/data/repositories/circle_repository_impl.dart';
import '../features/circles/domain/repositories/circle_repository.dart';
import '../features/circles/domain/use_cases/create_circle_use_case.dart';
import '../features/circles/presentation/create/create_circle_cubit.dart';
import '../features/family/data/family_repository.dart';
import '../features/join/data/datasources/join_remote_datasource.dart';
import '../features/join/data/repositories/join_repository_impl.dart';
import '../features/join/domain/repositories/join_repository.dart';
import '../features/join/domain/use_cases/join_mosque_use_case.dart';
import '../features/join/presentation/join_cubit.dart';
import '../features/journey/data/datasources/journey_remote_datasource.dart';
import '../features/journey/data/journey_seen_store.dart';
import '../features/journey/data/repositories/journey_repository_impl.dart';
import '../features/journey/domain/repositories/journey_repository.dart';
import '../features/lookups/data/datasources/lookup_remote_datasource.dart';
import '../features/lookups/data/repositories/lookup_repository_impl.dart';
import '../features/lookups/domain/repositories/lookup_repository.dart';
import '../features/memorization/data/datasources/memorization_remote_datasource.dart';
import '../features/memorization/data/repositories/memorization_repository_impl.dart';
import '../features/memorization/domain/repositories/memorization_repository.dart';
import '../features/memorization/domain/use_cases/create_memorization_use_case.dart';
import '../features/memorization/domain/use_cases/update_memorization_use_case.dart';
import '../features/memorization/presentation/create/create_memorization_cubit.dart';
import '../features/memorization/presentation/edit/edit_memorization_cubit.dart';
import '../features/messages/data/messages_remote_datasource.dart';
import '../features/notifications/data/notifications_remote_datasource.dart';
import '../features/onboarding/data/onboarding_remote_datasource.dart';
import '../features/onboarding/data/onboarding_repository_impl.dart';
import '../features/onboarding/domain/repositories/onboarding_repository.dart';
import '../features/resources/data/datasources/resources_remote_datasource.dart';
import '../features/resources/data/repositories/resources_repository_impl.dart';
import '../features/resources/domain/repositories/resources_repository.dart';
import '../features/settings/presentation/locale_cubit.dart';
import '../features/workspace/data/datasources/workspace_remote_datasource.dart';
import '../features/workspace/data/repositories/workspace_repository_impl.dart';
import '../features/workspace/domain/repositories/workspace_repository.dart';
import '../features/workspace/presentation/mosque_context_cubit.dart';
import '../features/workspace/presentation/selected_child_cubit.dart';
import '../features/workspace/presentation/workspace_cubit.dart';
import 'theme/app_theme_id.dart';

final getIt = GetIt.instance;

/// Light UX system (Sanctuary Day). Flip to restyle the light palette.
const AppThemeId kLightTheme = AppThemeId.sanctuaryDay;

/// Dark UX system (Sanctuary Night). Flip to restyle the dark palette.
const AppThemeId kDarkTheme = AppThemeId.sanctuaryNight;

Future<void> configureDependencies() async {
  if (getIt.isRegistered<TokenStore>()) return;

  const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8089',
  );

  getIt
    ..registerLazySingleton<TokenStore>(SecureTokenStore.new)
    ..registerLazySingleton<SessionCache>(SecureSessionCache.new)
    ..registerLazySingleton<Dio>(
      () => Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: const {'Content-Type': 'application/json'},
        ),
      ),
      instanceName: 'refreshDio',
    )
    ..registerLazySingleton<ApiClient>(
      () => ApiClient(
        tokenStore: getIt(),
        baseUrl: baseUrl,
        refreshTokens: (refreshToken) async {
          final dio = getIt<Dio>(instanceName: 'refreshDio');
          try {
            final response = await dio.post<Map<String, dynamic>>(
              '/api/v1/auth/refresh',
              data: {'refreshToken': refreshToken},
            );
            final raw = response.data;
            if (raw == null) return null;
            final envelope = ApiResponse<AuthResponseDto>.fromJson(
              raw,
              (Object? json) =>
                  AuthResponseDto.fromJson(json! as Map<String, dynamic>),
            );
            final data = envelope.data;
            if (!envelope.success || data == null) return null;
            return (
              accessToken: data.accessToken,
              refreshToken: data.refreshToken,
            );
          } on DioException {
            return null;
          }
        },
        onSessionExpired: () {
          if (getIt.isRegistered<AuthSessionCubit>()) {
            getIt<AuthSessionCubit>().logout();
          }
        },
      ),
    )
    ..registerLazySingleton<MutationClient>(
      () => MutationClient(getIt()),
    )
    ..registerLazySingleton<AuthRemoteDatasource>(
      () => AuthRemoteDatasourceImpl(getIt()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remote: getIt(),
        tokenStore: getIt(),
        sessionCache: getIt(),
      ),
    )
    ..registerFactory(() => LoginUseCase(getIt()))
    ..registerLazySingleton(() => AuthSessionCubit(getIt()))
    ..registerLazySingleton<WorkspaceRemoteDatasource>(
      () => WorkspaceRemoteDatasourceImpl(getIt()),
    )
    ..registerLazySingleton<WorkspaceRepository>(
      () => WorkspaceRepositoryImpl(getIt()),
    )
    ..registerLazySingleton(() => WorkspaceCubit(getIt()))
    ..registerLazySingleton(SelectedChildCubit.new)
    ..registerLazySingleton(MosqueContextCubit.new)
    ..registerLazySingleton(LocaleCubit.new)
    ..registerLazySingleton<LookupRemoteDatasource>(
      () => LookupRemoteDatasourceImpl(getIt()),
    )
    ..registerLazySingleton<LookupRepository>(
      () => LookupRepositoryImpl(getIt()),
    )
    ..registerLazySingleton<OnboardingRemoteDatasource>(
      () => OnboardingRemoteDatasource(getIt()),
    )
    ..registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepositoryImpl(getIt()),
    )
    ..registerLazySingleton<JourneyRemoteDatasource>(
      () => JourneyRemoteDatasourceImpl(getIt()),
    )
    ..registerLazySingleton<JourneyRepository>(
      () => JourneyRepositoryImpl(getIt()),
    )
    ..registerLazySingleton(JourneySeenStore.new)
    ..registerLazySingleton(() => FamilyRepository(getIt()))
    ..registerLazySingleton(() => MessagesRemoteDatasource(getIt()))
    ..registerLazySingleton(() => NotificationsRemoteDatasource(getIt()))
    ..registerLazySingleton<ResourcesRemoteDatasource>(
      () => ResourcesRemoteDatasourceImpl(getIt()),
    )
    ..registerLazySingleton<ResourcesRepository>(
      () => ResourcesRepositoryImpl(getIt()),
    )
    ..registerLazySingleton<MemorizationRemoteDatasource>(
      () => MemorizationRemoteDatasourceImpl(getIt()),
    )
    ..registerLazySingleton<MemorizationRepository>(
      () => MemorizationRepositoryImpl(getIt()),
    )
    ..registerFactory(() => CreateMemorizationUseCase(getIt()))
    ..registerFactory(() => UpdateMemorizationUseCase(getIt()))
    ..registerFactory(() => CreateMemorizationCubit(getIt()))
    ..registerFactoryParam<EditMemorizationCubit, String, void>(
      (sessionId, _) => EditMemorizationCubit(
        updateMemorizationUseCase: getIt(),
        sessionId: sessionId,
      ),
    )
    ..registerLazySingleton<AttendanceRemoteDatasource>(
      () => AttendanceRemoteDatasourceImpl(getIt()),
    )
    ..registerLazySingleton<AttendanceRepository>(
      () => AttendanceRepositoryImpl(getIt()),
    )
    ..registerFactory(() => CreateAttendanceUseCase(getIt()))
    ..registerFactory(() => UpdateAttendanceUseCase(getIt()))
    ..registerFactory(() => SubmitExcuseUseCase(getIt()))
    ..registerFactory(
      () => CreateAttendanceCubit(createAttendanceUseCase: getIt()),
    )
    ..registerFactoryParam<SubmitExcuseCubit, String, void>(
      (attendanceId, _) => SubmitExcuseCubit(
        submitExcuseUseCase: getIt(),
        attendanceId: attendanceId,
      ),
    )
    ..registerFactoryParam<EditAttendanceCubit, String, void>(
      (attendanceId, _) => EditAttendanceCubit(
        updateAttendanceUseCase: getIt(),
        attendanceId: attendanceId,
      ),
    )
    ..registerLazySingleton<JoinRemoteDatasource>(
      () => JoinRemoteDatasourceImpl(getIt()),
    )
    ..registerLazySingleton<JoinRepository>(
      () => JoinRepositoryImpl(getIt()),
    )
    ..registerFactory(() => JoinMosqueUseCase(getIt()))
    ..registerFactory(() => JoinCubit(getIt()))
    ..registerLazySingleton<CircleRemoteDatasource>(
      () => CircleRemoteDatasourceImpl(getIt()),
    )
    ..registerLazySingleton<CircleRepository>(
      () => CircleRepositoryImpl(getIt()),
    )
    ..registerFactory(() => CreateCircleUseCase(getIt()))
    ..registerFactory(() => CreateCircleCubit(getIt()));
}
