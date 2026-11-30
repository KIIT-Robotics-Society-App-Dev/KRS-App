import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:krs_app/core/error/failures.dart';
import 'package:krs_app/core/error/result.dart';
import 'package:krs_app/features/auth/domain/entities/auth_user.dart';
import 'package:krs_app/features/auth/domain/usecases/auth_usecases.dart';
import 'package:krs_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:krs_app/features/notices/domain/entities/notice.dart';
import 'package:krs_app/features/notices/domain/repositories/notice_repository.dart';
import 'package:krs_app/features/notices/domain/usecases/notice_usecases.dart';
import 'package:krs_app/features/notices/presentation/pages/notices_page.dart';
import 'package:krs_app/features/notices/presentation/providers/notice_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../helpers/fake_auth_repository.dart';

class FakeNoticeRepository implements NoticeRepository {
  Result<NoticePage>? fetchResult;
  bool deletedCalled = false;

  @override
  Future<Result<NoticePage>> fetchNotices({int page = 1, int limit = 6}) async {
    return fetchResult ??
        Success(
          NoticePage(
            page: page,
            totalPages: 2,
            totalNotices: 8,
            notices: [
              Notice(
                id: 'n$page',
                title: 'Robotics Meet $page',
                description: 'Agenda for week $page',
                attachmentLink: 'https://krs.kiit.ac.in',
                uploadedByName: 'Admin',
                uploadedByEmail: 'admin@kiit.ac.in',
                uploadedAt: DateTime(2026, 3, 10),
              ),
            ],
          ),
        );
  }

  @override
  Future<Result<Notice>> uploadNotice({
    required String title,
    required String description,
    String? attachmentLink,
  }) async {
    return Success(
      Notice(
        id: 'new',
        title: title,
        description: description,
        attachmentLink: attachmentLink,
        uploadedByName: 'Admin',
        uploadedByEmail: 'admin@kiit.ac.in',
        uploadedAt: DateTime(2026, 3, 11),
      ),
    );
  }

  @override
  Future<Result<Notice>> editNotice({
    required String id,
    required String title,
    required String description,
    String? attachmentLink,
  }) async {
    return Success(
      Notice(
        id: id,
        title: title,
        description: description,
        attachmentLink: attachmentLink,
        uploadedByName: 'Admin',
        uploadedByEmail: 'admin@kiit.ac.in',
        uploadedAt: DateTime(2026, 3, 10),
      ),
    );
  }

  @override
  Future<Result<void>> deleteNotice(String id) async {
    deletedCalled = true;
    return const Success(null);
  }
}

void main() {
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('PonnamKarthik/fluttertoast'),
          (_) async => true,
        );
  });

  Widget wrapNotices({
    required FakeNoticeRepository noticeRepo,
    required AuthUser user,
  }) {
    final authRepo = FakeAuthRepository()..cachedUser = user;
    final authProvider = AuthProvider(
      loginUseCase: LoginUseCase(authRepo),
      signupUseCase: SignupUseCase(authRepo),
      googleSignInUseCase: GoogleSignInUseCase(authRepo),
      checkAuthStatusUseCase: CheckAuthStatusUseCase(authRepo),
      forgotPasswordUseCase: ForgotPasswordUseCase(authRepo),
      resetPasswordUseCase: ResetPasswordUseCase(authRepo),
      logoutUseCase: LogoutUseCase(authRepo),
      getCachedUserUseCase: GetCachedUserUseCase(authRepo),
    );
    final noticeProvider = NoticeProvider(
      fetchNoticesUseCase: FetchNoticesUseCase(noticeRepo),
      uploadNoticeUseCase: UploadNoticeUseCase(noticeRepo),
      editNoticeUseCase: EditNoticeUseCase(noticeRepo),
      deleteNoticeUseCase: DeleteNoticeUseCase(noticeRepo),
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: noticeProvider),
      ],
      child: const MaterialApp(home: NoticesPage()),
    );
  }

  testWidgets(
    'renders paginated notices with NEXT/PREV and admin edit/delete',
    (tester) async {
      final noticeRepo = FakeNoticeRepository();
      const admin = AuthUser(
        id: '1',
        name: 'Admin',
        email: 'a@kiit.ac.in',
        designation: 'Admin',
        domain: 'Operations',
        image: '',
        status: 'active',
        roll: '1',
        phone: '2',
        branch: 'CSE',
        year: '4th',
      );

      await tester.pumpWidget(wrapNotices(noticeRepo: noticeRepo, user: admin));
      await tester.pumpAndSettle();

      expect(find.text('NOTICE BOARD'), findsOneWidget);
      expect(find.text('Robotics Meet 1'), findsOneWidget);
      expect(find.text('Page 1 of 2'), findsOneWidget);
      expect(find.text('NEXT'), findsOneWidget);

      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();
      expect(find.text('Robotics Meet 2'), findsOneWidget);
      expect(find.text('PREV'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.delete).first);
      await tester.pumpAndSettle();
      expect(find.text('Delete Notice?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(noticeRepo.deletedCalled, isTrue);
    },
  );

  testWidgets('renders empty state and error retry state cleanly', (
    tester,
  ) async {
    final noticeRepo =
        FakeNoticeRepository()
          ..fetchResult = const ErrorResult(
            ServerFailure('Server unavailable'),
          );
    const member = AuthUser(
      id: '2',
      name: 'Member',
      email: 'm@kiit.ac.in',
      designation: 'Member',
      domain: 'Embedded',
      image: '',
      status: 'active',
      roll: '2',
      phone: '3',
      branch: 'CSE',
      year: '2nd',
    );

    await tester.pumpWidget(wrapNotices(noticeRepo: noticeRepo, user: member));
    await tester.pumpAndSettle();

    expect(find.text('Server unavailable'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    noticeRepo.fetchResult = const Success(
      NoticePage(page: 1, totalPages: 1, totalNotices: 0, notices: []),
    );
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('No notices found.'), findsOneWidget);
  });
}
