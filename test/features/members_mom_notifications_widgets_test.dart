import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:krs_app/core/di/injection_container.dart';
import 'package:krs_app/core/error/result.dart';
import 'package:krs_app/core/services/connectivity_service.dart';
import 'package:krs_app/features/auth/domain/entities/auth_user.dart';
import 'package:krs_app/features/auth/domain/usecases/auth_usecases.dart';
import 'package:krs_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:krs_app/features/members/domain/entities/managed_member.dart';
import 'package:krs_app/features/members/domain/repositories/member_repository.dart';
import 'package:krs_app/features/members/domain/usecases/member_usecases.dart';
import 'package:krs_app/features/members/presentation/pages/approve_pending_members_page.dart';
import 'package:krs_app/features/members/presentation/pages/member_management_hub_page.dart';
import 'package:krs_app/features/members/presentation/providers/member_management_provider.dart';
import 'package:krs_app/features/mom/domain/entities/mom.dart';
import 'package:krs_app/features/mom/domain/repositories/mom_repository.dart';
import 'package:krs_app/features/mom/domain/usecases/mom_usecases.dart';
import 'package:krs_app/features/mom/presentation/pages/mom_view_page.dart';
import 'package:krs_app/features/mom/presentation/providers/mom_provider.dart';
import 'package:krs_app/features/notifications/domain/repositories/notification_repository.dart';
import 'package:krs_app/features/notifications/domain/usecases/send_broadcast_notification_usecase.dart';
import 'package:krs_app/features/notifications/presentation/pages/send_notification_page.dart';
import 'package:krs_app/features/notifications/presentation/providers/notification_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../helpers/fake_auth_repository.dart';

class FakeMemberRepository implements MemberRepository {
  bool approvedSubmitted = false;

  @override
  Future<Result<List<ManagedMember>>> getPendingMembers() async {
    return const Success([
      ManagedMember(
        id: 'm1',
        name: 'Tanvi',
        email: 'tanvi@kiit.ac.in',
        domain: 'App Development',
        image: '',
        designation: 'Member',
        status: 'pending',
      ),
    ]);
  }

  @override
  Future<Result<List<ManagedMember>>> getAllMembers() async =>
      const Success([]);

  @override
  Future<Result<void>> updateMemberStatuses(
    List<Map<String, String>> updates,
  ) async {
    approvedSubmitted = true;
    return const Success(null);
  }

  @override
  Future<Result<void>> updateMemberDesignations(
    List<Map<String, String>> updates,
  ) async => const Success(null);

  @override
  Future<Result<void>> deletePendingMember(String userId) async =>
      const Success(null);
}

class FakeMoMRepository implements MoMRepository {
  @override
  Future<Result<List<MoM>>> fetchMoMs() async {
    return const Success([
      MoM(
        id: 'mom1',
        title: 'Weekly Scrum',
        date: '2026-03-01',
        uploadedBy: 'Coordinator',
        meetingType: 'Scrum',
        domains: ['Embedded', 'App Development'],
        meetingLink: 'https://docs.example.com',
      ),
    ]);
  }

  @override
  Future<Result<String>> uploadMoM({
    required String title,
    required String docLink,
    required List<String> domains,
    required String meetType,
  }) async => const Success('MoM uploaded successfully');

  @override
  Future<Result<String>> editMoM({
    required String id,
    required String title,
    required String docLink,
    required List<String> domains,
    required String meetType,
  }) async => const Success('MoM updated successfully');

  @override
  Future<Result<String>> deleteMoM(String id) async =>
      const Success('MoM deleted successfully');
}

class FakeConnectivityService implements ConnectivityService {
  @override
  Stream<List<ConnectivityResult>> get connectivityStream =>
      const Stream.empty();

  @override
  Future<bool> isConnected() async => true;
}

class FakeNotificationRepository implements NotificationRepository {
  String? lastTitle;
  String? lastBody;

  @override
  Future<Result<void>> sendBroadcastNotification({
    required String title,
    required String body,
  }) async {
    lastTitle = title;
    lastBody = body;
    return const Success(null);
  }
}

void main() {
  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('PonnamKarthik/fluttertoast'),
          (_) async => true,
        );
    await sl.reset();
  });

  testWidgets(
    'MemberManagementHubPage navigates to ApprovePendingMembersPage and submits',
    (tester) async {
      final repo = FakeMemberRepository();
      final provider = MemberManagementProvider(
        getPendingMembersUseCase: GetPendingMembersUseCase(repo),
        getAllMembersUseCase: GetAllMembersUseCase(repo),
        updateStatusesUseCase: UpdateMemberStatusesUseCase(repo),
        updateDesignationsUseCase: UpdateMemberDesignationsUseCase(repo),
        deletePendingMemberUseCase: DeletePendingMemberUseCase(repo),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: const MaterialApp(home: MemberManagementHubPage()),
        ),
      );

      await tester.tap(find.text('Approve Pending Users'));
      await tester.pumpAndSettle();

      expect(find.byType(ApprovePendingMembersPage), findsOneWidget);
      expect(find.text('Tanvi'), findsOneWidget);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit Approvals'));
      await tester.pumpAndSettle();

      expect(repo.approvedSubmitted, isTrue);
      expect(find.text('Success!'), findsOneWidget);
    },
  );

  testWidgets('MoMViewPage loads MoMs and filters by search query', (
    tester,
  ) async {
    final authRepo =
        FakeAuthRepository()
          ..cachedUser = const AuthUser(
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
    final momRepo = FakeMoMRepository();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create:
                (_) => AuthProvider(
                  loginUseCase: LoginUseCase(authRepo),
                  signupUseCase: SignupUseCase(authRepo),
                  googleSignInUseCase: GoogleSignInUseCase(authRepo),
                  checkAuthStatusUseCase: CheckAuthStatusUseCase(authRepo),
                  forgotPasswordUseCase: ForgotPasswordUseCase(authRepo),
                  resetPasswordUseCase: ResetPasswordUseCase(authRepo),
                  logoutUseCase: LogoutUseCase(authRepo),
                  getCachedUserUseCase: GetCachedUserUseCase(authRepo),
                ),
          ),
          ChangeNotifierProvider(
            create:
                (_) => MoMProvider(
                  fetchMoMsUseCase: FetchMoMsUseCase(momRepo),
                  uploadMoMUseCase: UploadMoMUseCase(momRepo),
                  editMoMUseCase: EditMoMUseCase(momRepo),
                  deleteMoMUseCase: DeleteMoMUseCase(momRepo),
                ),
          ),
        ],
        child: MaterialApp(
          home: MoMViewPage(connectivityService: FakeConnectivityService()),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Weekly Scrum'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Nonexistent');
    await tester.pumpAndSettle();
    expect(find.text('No MoMs found'), findsOneWidget);
  });

  testWidgets(
    'SendNotificationPage confirms and sends broadcast notification',
    (tester) async {
      final notifRepo = FakeNotificationRepository();
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create:
              (_) => NotificationProvider(
                SendBroadcastNotificationUseCase(notifRepo),
              ),
          child: const MaterialApp(home: SendNotificationPage()),
        ),
      );

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Meeting Alert');
      await tester.enterText(fields.at(1), 'Join at 6 PM');
      final sendButton = find.widgetWithText(
        ElevatedButton,
        'Send Notification',
      );
      await tester.ensureVisible(sendButton);
      await tester.tap(sendButton);
      await tester.pumpAndSettle();

      expect(find.text('Confirm Send Notification?'), findsOneWidget);
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      expect(notifRepo.lastTitle, 'Meeting Alert');
      expect(notifRepo.lastBody, 'Join at 6 PM');
    },
  );
}
