import 'package:flutter_test/flutter_test.dart';
import 'package:krs_app/core/config/app_config.dart';
import 'package:krs_app/core/constants/api_endpoints.dart';
import 'package:krs_app/core/error/failures.dart';
import 'package:krs_app/core/network/dio_client.dart';
import 'package:krs_app/core/network/session_manager.dart';
import 'package:krs_app/features/notifications/data/datasources/notification_remote_datasource.dart';
import 'package:krs_app/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:krs_app/features/notifications/domain/usecases/send_broadcast_notification_usecase.dart';
import 'package:krs_app/features/notifications/presentation/providers/notification_provider.dart';

import '../../core/network/dio_client_interceptors_test.dart';

void main() {
  group('Notifications stack', () {
    late InMemoryTokenStorage tokenStorage;
    late SessionManager sessionManager;

    setUp(() {
      tokenStorage = InMemoryTokenStorage()..accessToken = 'jwt';
      sessionManager = SessionManager();
    });

    tearDown(() async {
      await sessionManager.dispose();
    });

    test(
      'validates non-empty input and sends broadcast notification via Dio',
      () async {
        Map<String, dynamic>? sentBody;
        final client = DioClient(
          config: AppConfig(
            baseUrl: 'https://example.test',
            googleClientId: '',
          ),
          tokenStorage: tokenStorage,
          sessionManager: sessionManager,
          adapter: FakeHttpClientAdapter((options, _, __) async {
            expect(options.path, ApiEndpoints.sendBroadcast);
            sentBody = Map<String, dynamic>.from(options.data as Map);
            return jsonResponse({'ok': true}, 200);
          }),
        );

        final repo = NotificationRepositoryImpl(
          NotificationRemoteDataSourceImpl(client.dio),
        );
        final provider = NotificationProvider(
          SendBroadcastNotificationUseCase(repo),
        );

        final invalid = await provider.sendBroadcastNotification(
          title: '   ',
          body: 'Hello',
        );
        expect(invalid.failureOrNull, isA<ValidationFailure>());

        final ok = await provider.sendBroadcastNotification(
          title: '  Meeting  ',
          body: '  Today at 5 PM  ',
        );
        expect(ok.isSuccess, isTrue);
        expect(sentBody, {'title': 'Meeting', 'body': 'Today at 5 PM'});
      },
    );
  });
}
