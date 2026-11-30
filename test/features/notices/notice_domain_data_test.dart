import 'package:flutter_test/flutter_test.dart';
import 'package:krs_app/core/config/app_config.dart';
import 'package:krs_app/core/constants/api_endpoints.dart';
import 'package:krs_app/core/error/failures.dart';
import 'package:krs_app/core/network/dio_client.dart';
import 'package:krs_app/core/network/session_manager.dart';
import 'package:krs_app/features/notices/data/datasources/notice_remote_datasource.dart';
import 'package:krs_app/features/notices/data/models/notice_model.dart';
import 'package:krs_app/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:krs_app/features/notices/domain/usecases/notice_usecases.dart';
import 'package:krs_app/features/notices/presentation/providers/notice_provider.dart';

import '../../core/network/dio_client_interceptors_test.dart';

void main() {
  group('NoticeModel & NoticePageModel', () {
    test(
      'handles string/int counts, map-encoded notices, and malformed fields',
      () {
        final page = NoticePageModel.fromJson({
          'page': '2',
          'totalPages': 5,
          'totalNotices': '28',
          'notices': {
            '0': {
              '_id': 'n1',
              'title': 'Notice 1',
              'description': 'Body',
              'uploadedBy': {'name': 'Lead', 'email': 'lead@kiit.ac.in'},
              'uploadedAt': 'not-a-date',
            },
          },
        });

        expect(page.page, 2);
        expect(page.totalPages, 5);
        expect(page.totalNotices, 28);
        expect(page.notices.length, 1);
        expect(page.notices.first.uploadedByName, 'Lead');
      },
    );
  });

  group('NoticeUseCases & NoticeProvider', () {
    late InMemoryTokenStorage tokenStorage;
    late SessionManager sessionManager;

    setUp(() {
      tokenStorage = InMemoryTokenStorage()..accessToken = 'jwt';
      sessionManager = SessionManager();
    });

    tearDown(() async {
      await sessionManager.dispose();
    });

    NoticeProvider buildProvider(AdapterHandler handler) {
      final client = DioClient(
        config: AppConfig(baseUrl: 'https://example.test', googleClientId: ''),
        tokenStorage: tokenStorage,
        sessionManager: sessionManager,
        adapter: FakeHttpClientAdapter(handler),
      );
      final repo = NoticeRepositoryImpl(NoticeRemoteDataSourceImpl(client.dio));
      return NoticeProvider(
        fetchNoticesUseCase: FetchNoticesUseCase(repo),
        uploadNoticeUseCase: UploadNoticeUseCase(repo),
        editNoticeUseCase: EditNoticeUseCase(repo),
        deleteNoticeUseCase: DeleteNoticeUseCase(repo),
      );
    }

    test(
      'validates attachment URL and description length before network call',
      () async {
        var called = false;
        final provider = buildProvider((_, __, ___) async {
          called = true;
          return jsonResponse({}, 200);
        });

        final invalidUrl = await provider.uploadNotice(
          title: 'T',
          description: 'D',
          attachmentLink: 'ftp://bad.link',
        );
        expect(invalidUrl.failureOrNull, isA<ValidationFailure>());
        expect(called, isFalse);

        final tooLong = await provider.uploadNotice(
          title: 'T',
          description: 'a' * 1001,
        );
        expect(tooLong.failureOrNull, isA<ValidationFailure>());
        expect(called, isFalse);
      },
    );

    test(
      'supports paginated fetch, upload, edit, and deleting last item on page > 1',
      () async {
        final requestedPages = <int>[];
        final provider = buildProvider((options, _, __) async {
          if (options.path == ApiEndpoints.noticeView) {
            final page = int.parse(options.queryParameters['page'].toString());
            requestedPages.add(page);
            return jsonResponse({
              'page': page,
              'totalPages': 2,
              'totalNotices': 7,
              'notices': [
                {
                  '_id': 'n$page',
                  'title': 'Notice Page $page',
                  'description': 'Desc',
                  'uploadedAt': '2026-03-01T10:00:00Z',
                },
              ],
            }, 200);
          }
          if (options.path == ApiEndpoints.noticeUpload) {
            return jsonResponse({
              'notice': {
                '_id': 'n_new',
                'title': 'Uploaded',
                'description': 'Desc',
                'uploadedAt': '2026-03-02T10:00:00Z',
              },
            }, 201);
          }
          if (options.path == ApiEndpoints.noticeEdit('n2')) {
            return jsonResponse({
              'notice': {
                '_id': 'n2',
                'title': 'Edited',
                'description': 'Desc 2',
                'uploadedAt': '2026-03-01T10:00:00Z',
              },
            }, 200);
          }
          if (options.path == ApiEndpoints.noticeDelete('n2')) {
            return jsonResponse({'ok': true}, 200);
          }
          return jsonResponse({}, 404);
        });

        await provider.loadNotices(page: 2, limit: 6);
        expect(provider.currentPage, 2);
        expect(provider.totalPages, 2);

        final edited = await provider.editNotice(
          id: 'n2',
          title: 'Edited',
          description: 'Desc 2',
        );
        expect(edited.isSuccess, isTrue);
        expect(provider.notices.first.title, 'Edited');

        final uploaded = await provider.uploadNotice(
          title: 'Uploaded',
          description: 'Desc',
          attachmentLink: 'https://krs.kiit.ac.in',
        );
        expect(uploaded.isSuccess, isTrue);

        // Simulate deleting when only 1 notice on page 2 by reloading page 2 first
        await provider.loadNotices(page: 2, limit: 6);
        final deleted = await provider.deleteNotice('n2', limit: 6);
        expect(deleted.isSuccess, isTrue);
        expect(requestedPages.last, 1);
      },
    );
  });
}
