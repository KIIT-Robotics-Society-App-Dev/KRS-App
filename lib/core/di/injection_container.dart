import 'package:get_it/get_it.dart';

import '../../features/attendance/data/datasources/attendance_remote_datasource.dart';
import '../../features/attendance/data/repositories/attendance_repository_impl.dart';
import '../../features/attendance/domain/repositories/attendance_repository.dart';
import '../../features/attendance/domain/usecases/attendance_usecases.dart';
import '../../features/attendance/presentation/providers/attendance_gateway_provider.dart';
import '../../features/attendance/presentation/providers/attendance_marking_provider.dart';
import '../../features/attendance/presentation/providers/attendance_records_provider.dart';
import '../../features/attendance/presentation/providers/attendance_view_provider.dart';
import '../../features/attendance/presentation/providers/user_attendance_provider.dart';
import '../../features/attendance/presentation/providers/user_selection_provider.dart';
import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/dashboard/presentation/providers/navigation_provider.dart';
import '../../features/members/data/datasources/member_remote_datasource.dart';
import '../../features/members/data/repositories/member_repository_impl.dart';
import '../../features/members/domain/repositories/member_repository.dart';
import '../../features/members/domain/usecases/member_usecases.dart';
import '../../features/members/presentation/providers/member_management_provider.dart';
import '../../features/mom/data/datasources/mom_remote_datasource.dart';
import '../../features/mom/data/repositories/mom_repository_impl.dart';
import '../../features/mom/domain/repositories/mom_repository.dart';
import '../../features/mom/domain/usecases/mom_usecases.dart';
import '../../features/mom/presentation/providers/mom_provider.dart';
import '../../features/notices/data/datasources/notice_remote_datasource.dart';
import '../../features/notices/data/repositories/notice_repository_impl.dart';
import '../../features/notices/domain/repositories/notice_repository.dart';
import '../../features/notices/domain/usecases/notice_usecases.dart';
import '../../features/notices/presentation/providers/notice_provider.dart';
import '../../features/notifications/data/datasources/notification_remote_datasource.dart';
import '../../features/notifications/data/repositories/notification_repository_impl.dart';
import '../../features/notifications/domain/repositories/notification_repository.dart';
import '../../features/notifications/domain/usecases/send_broadcast_notification_usecase.dart';
import '../../features/notifications/presentation/providers/notification_provider.dart';
import '../config/app_config.dart';
import '../network/dio_client.dart';
import '../network/session_manager.dart';
import '../services/connectivity_service.dart';
import '../services/notification_service.dart';
import '../storage/local_cache.dart';
import '../storage/token_storage.dart';
import '../widgets/app_loader.dart';

final GetIt sl = GetIt.instance;

/// Registers all core services, data sources, repositories, use cases, and
/// state providers in dependency order. Supports reset for isolated tests.
Future<void> initDependencies({AppConfig? config}) async {
  await sl.reset();

  final appConfig = config ?? AppConfig.fromEnv();
  sl.registerSingleton<AppConfig>(appConfig);

  // Core infrastructure
  sl.registerLazySingleton<LocalCache>(() => LocalCache());
  sl.registerLazySingleton<TokenStorage>(() => SecureTokenStorage());
  sl.registerLazySingleton<SessionManager>(() => SessionManager());
  sl.registerLazySingleton<ConnectivityService>(
    () => ConnectivityServiceImpl(),
  );
  sl.registerLazySingleton<NotificationService>(
    () => NotificationService(localCache: sl()),
  );

  sl.registerLazySingleton<DioClient>(
    () => DioClient(
      config: sl(),
      tokenStorage: sl(),
      sessionManager: sl(),
      onClearSession: () => sl<LocalCache>().clearAll(),
    ),
  );

  // Auth
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl<DioClient>().dio),
  );
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(tokenStorage: sl(), localCache: sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      notificationService: sl(),
      config: sl(),
    ),
  );
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => SignupUseCase(sl()));
  sl.registerLazySingleton(() => GoogleSignInUseCase(sl()));
  sl.registerLazySingleton(() => CheckAuthStatusUseCase(sl()));
  sl.registerLazySingleton(() => ForgotPasswordUseCase(sl()));
  sl.registerLazySingleton(() => ResetPasswordUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetCachedUserUseCase(sl()));

  // Attendance
  sl.registerLazySingleton<AttendanceRemoteDataSource>(
    () => AttendanceRemoteDataSourceImpl(sl<DioClient>().dio),
  );
  sl.registerLazySingleton<AttendanceRepository>(
    () => AttendanceRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => FetchAttendanceMembersUseCase(sl()));
  sl.registerLazySingleton(() => SubmitAttendanceSessionUseCase(sl()));
  sl.registerLazySingleton(() => FetchAllAttendanceUseCase(sl()));
  sl.registerLazySingleton(() => FetchAttendanceByDateRangeUseCase(sl()));
  sl.registerLazySingleton(() => UpdateUserAttendanceUseCase(sl()));
  sl.registerLazySingleton(() => DeleteAttendanceRecordUseCase(sl()));
  sl.registerLazySingleton(() => GetUserAttendanceUseCase(sl()));

  // Members
  sl.registerLazySingleton<MemberRemoteDataSource>(
    () => MemberRemoteDataSourceImpl(sl<DioClient>().dio),
  );
  sl.registerLazySingleton<MemberRepository>(() => MemberRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetPendingMembersUseCase(sl()));
  sl.registerLazySingleton(() => GetAllMembersUseCase(sl()));
  sl.registerLazySingleton(() => UpdateMemberStatusesUseCase(sl()));
  sl.registerLazySingleton(() => UpdateMemberDesignationsUseCase(sl()));
  sl.registerLazySingleton(() => DeletePendingMemberUseCase(sl()));

  // MoM
  sl.registerLazySingleton<MoMRemoteDataSource>(
    () => MoMRemoteDataSourceImpl(sl<DioClient>().dio),
  );
  sl.registerLazySingleton<MoMRepository>(() => MoMRepositoryImpl(sl()));
  sl.registerLazySingleton(() => FetchMoMsUseCase(sl()));
  sl.registerLazySingleton(() => UploadMoMUseCase(sl()));
  sl.registerLazySingleton(() => EditMoMUseCase(sl()));
  sl.registerLazySingleton(() => DeleteMoMUseCase(sl()));

  // Notices
  sl.registerLazySingleton<NoticeRemoteDataSource>(
    () => NoticeRemoteDataSourceImpl(sl<DioClient>().dio),
  );
  sl.registerLazySingleton<NoticeRepository>(() => NoticeRepositoryImpl(sl()));
  sl.registerLazySingleton(() => FetchNoticesUseCase(sl()));
  sl.registerLazySingleton(() => UploadNoticeUseCase(sl()));
  sl.registerLazySingleton(() => EditNoticeUseCase(sl()));
  sl.registerLazySingleton(() => DeleteNoticeUseCase(sl()));

  // Notifications
  sl.registerLazySingleton<NotificationRemoteDataSource>(
    () => NotificationRemoteDataSourceImpl(sl<DioClient>().dio),
  );
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => SendBroadcastNotificationUseCase(sl()));

  // Presentation Providers (factories for safe lifecycle & testing)
  sl.registerFactory(() => LoaderProvider());
  sl.registerFactory(() => NavigationProvider());
  sl.registerFactory(() => AdminNavigationProvider());
  sl.registerFactory(
    () => AuthProvider(
      loginUseCase: sl(),
      signupUseCase: sl(),
      googleSignInUseCase: sl(),
      checkAuthStatusUseCase: sl(),
      forgotPasswordUseCase: sl(),
      resetPasswordUseCase: sl(),
      logoutUseCase: sl(),
      getCachedUserUseCase: sl(),
    ),
  );
  sl.registerFactory(
    () => AttendanceMarkingProvider(
      fetchMembersUseCase: sl(),
      submitSessionUseCase: sl(),
    ),
  );
  sl.registerFactory(() => AttendanceGatewayProvider(sl()));
  sl.registerFactory(() => AttendanceRecordsProvider(sl()));
  sl.registerFactory(
    () => AttendanceViewProvider(
      fetchAllAttendanceUseCase: sl(),
      updateUserAttendanceUseCase: sl(),
      deleteAttendanceRecordUseCase: sl(),
    ),
  );
  sl.registerFactory(() => UserSelectionProvider(sl()));
  sl.registerFactory(() => UserAttendanceProvider(sl()));
  sl.registerFactory(
    () => MemberManagementProvider(
      getPendingMembersUseCase: sl(),
      getAllMembersUseCase: sl(),
      updateStatusesUseCase: sl(),
      updateDesignationsUseCase: sl(),
      deletePendingMemberUseCase: sl(),
    ),
  );
  sl.registerFactory(
    () => MoMProvider(
      fetchMoMsUseCase: sl(),
      uploadMoMUseCase: sl(),
      editMoMUseCase: sl(),
      deleteMoMUseCase: sl(),
    ),
  );
  sl.registerFactory(
    () => NoticeProvider(
      fetchNoticesUseCase: sl(),
      uploadNoticeUseCase: sl(),
      editNoticeUseCase: sl(),
      deleteNoticeUseCase: sl(),
    ),
  );
  sl.registerFactory(() => NotificationProvider(sl()));
}
