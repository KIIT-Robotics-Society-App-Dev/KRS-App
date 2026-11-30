import 'package:flutter_test/flutter_test.dart';
import 'package:krs_app/core/config/app_config.dart';
import 'package:krs_app/core/constants/api_endpoints.dart';
import 'package:krs_app/core/error/failures.dart';
import 'package:krs_app/core/network/dio_client.dart';
import 'package:krs_app/core/network/session_manager.dart';
import 'package:krs_app/features/mom/data/datasources/mom_remote_datasource.dart';
import 'package:krs_app/features/mom/data/models/mom_model.dart';
import 'package:krs_app/features/mom/data/repositories/mom_repository_impl.dart';
import 'package:krs_app/features/mom/domain/usecases/mom_usecases.dart';
import 'package:krs_app/features/mom/presentation/providers/mom_provider.dart';

import '../../core/network/dio_client_interceptors_test.dart';

void main() {
  group('MoMModel & UseCases & Provider', () {
    late InMemoryTokenStorage tokenStorage;
    late SessionManager sessionManager;

    setUp(() {
      tokenStorage = InMemoryTokenStorage()..accessToken = 'jwt';
      sessionManager = SessionManager();
    });

    tearDown(() async {
      await sessionManager.dispose();
    });

    MoMProvider buildProvider(AdapterHandler handler) {
      final client = DioClient(
        config: AppConfig(baseUrl: 'https://example.test', googleClientId: ''),
        tokenStorage: tokenStorage,
        sessionManager: sessionManager,
        adapter: FakeHttpClientAdapter(handler),
      );
      final repo = MoMRepositoryImpl(MoMRemoteDataSourceImpl(client.dio));
      return MoMProvider(
        fetchMoMsUseCase: FetchMoMsUseCase(repo),
        uploadMoMUseCase: UploadMoMUseCase(repo),
        editMoMUseCase: EditMoMUseCase(repo),
        deleteMoMUseCase: DeleteMoMUseCase(repo),
      );
    }

    test('MoMModel parses both Map and String uploadedBy', () {
      final mapUploaded = MoMModel.fromJson({
        '_id': '1',
        'title': 'Sprint Sync',
        'uploadedAt': '2026-03-01T10:00:00Z',
        'uploadedBy': {'name': 'Coordinator'},
        'meetType': 'Scrum',
        'domains': ['Embedded'],
        'docLink': 'https://docs.example.com',
      });
      expect(mapUploaded.uploadedBy, 'Coordinator');
      expect(mapUploaded.date, '2026-03-01');

      final strUploaded = MoMModel.fromJson({
        '_id': '2',
        'uploadedBy': 'Admin',
      });
      expect(strUploaded.uploadedBy, 'Admin');
      expect(strUploaded.title, 'Untitled');
    });

    test(
      'MoMProvider resets isLoading on error and filters loaded items',
      () async {
        final failProvider = buildProvider(
          (_, __, ___) async => jsonResponse({'message': 'Server error'}, 500),
        );
        await failProvider.loadMoMs();
        expect(failProvider.isLoading, isFalse);
        expect(failProvider.error, isNotNull);

        final provider = buildProvider((options, _, __) async {
          if (options.path == ApiEndpoints.momList) {
            return jsonResponse([
              {
                '_id': '1',
                'title': 'Robotics Sync',
                'uploadedAt': '2026-03-02T12:00:00Z',
                'uploadedBy': {'name': 'Lead'},
                'meetType': 'Scrum',
                'domains': ['Embedded', 'App Development'],
                'docLink': 'https://docs.example.com/1',
              },
            ], 200);
          }
          if (options.path == ApiEndpoints.momUpload) {
            return jsonResponse({'message': 'MoM uploaded successfully'}, 201);
          }
          if (options.path == ApiEndpoints.momEdit('1')) {
            return jsonResponse({'message': 'MoM updated successfully'}, 200);
          }
          if (options.path == ApiEndpoints.momDelete('1')) {
            return jsonResponse({'message': 'MoM deleted successfully'}, 200);
          }
          return jsonResponse({}, 404);
        });

        await provider.loadMoMs();
        expect(provider.momList.length, 1);
        expect(
          provider
              .filterMoMsAdvanced(
                titleQuery: 'robotics',
                dateQuery: '2026-03-02',
                selectedType: 'scrum',
                selectedDomain: 'Embedded',
              )
              .length,
          1,
        );

        final invalidUpload = await provider.uploadMoM(
          title: '',
          docLink: 'https://docs.example.com',
          domains: const ['Embedded'],
          meetType: 'Scrum',
        );
        expect(invalidUpload.failureOrNull, isA<ValidationFailure>());

        final validUpload = await provider.uploadMoM(
          title: 'New MoM',
          docLink: 'https://docs.example.com',
          domains: const ['Embedded'],
          meetType: 'Scrum',
        );
        expect(validUpload.isSuccess, isTrue);

        final edited = await provider.editMoM(
          id: '1',
          title: 'Updated MoM',
          docLink: 'https://docs.example.com/1',
          domains: const ['Embedded'],
          meetType: 'Scrum',
        );
        expect(edited.isSuccess, isTrue);

        final deleted = await provider.deleteMoM('1');
        expect(deleted.isSuccess, isTrue);
        expect(provider.momList, isEmpty);
      },
    );
  });
}
