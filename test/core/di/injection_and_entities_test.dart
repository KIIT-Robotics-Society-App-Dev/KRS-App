import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:krs_app/core/config/app_config.dart';
import 'package:krs_app/core/di/injection_container.dart';
import 'package:krs_app/core/error/exceptions.dart';
import 'package:krs_app/core/error/failures.dart';
import 'package:krs_app/core/error/result.dart';
import 'package:krs_app/core/network/dio_client.dart';
import 'package:krs_app/core/services/connectivity_service.dart';
import 'package:krs_app/core/utils/date_formatter.dart';
import 'package:krs_app/features/attendance/domain/entities/attendance_entities.dart';
import 'package:krs_app/features/attendance/presentation/providers/attendance_gateway_provider.dart';
import 'package:krs_app/features/attendance/presentation/providers/attendance_marking_provider.dart';
import 'package:krs_app/features/attendance/presentation/providers/attendance_records_provider.dart';
import 'package:krs_app/features/attendance/presentation/providers/attendance_view_provider.dart';
import 'package:krs_app/features/attendance/presentation/providers/user_attendance_provider.dart';
import 'package:krs_app/features/attendance/presentation/providers/user_selection_provider.dart';
import 'package:krs_app/features/auth/domain/entities/auth_user.dart';
import 'package:krs_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:krs_app/features/dashboard/presentation/providers/navigation_provider.dart';
import 'package:krs_app/features/members/domain/entities/managed_member.dart';
import 'package:krs_app/features/members/presentation/providers/member_management_provider.dart';
import 'package:krs_app/features/mom/domain/entities/mom.dart';
import 'package:krs_app/features/mom/presentation/providers/mom_provider.dart';
import 'package:krs_app/features/notices/domain/entities/notice.dart';
import 'package:krs_app/features/notices/presentation/providers/notice_provider.dart';
import 'package:krs_app/features/notifications/presentation/providers/notification_provider.dart';
import 'package:mocktail/mocktail.dart';

class MockConnectivity extends Mock implements Connectivity {}

void main() {
  group('AppConfig & DI container', () {
    tearDown(() async {
      await sl.reset();
    });

    test(
      'AppConfig.fromEnv uses default baseUrl when API_BASE_URL is omitted',
      () {
        dotenv.testLoad(fileInput: 'GOOGLE_CLIENT_ID=test-cid');
        final cfg = AppConfig.fromEnv();
        expect(cfg.baseUrl, 'https://krs-app-server.vercel.app');
        expect(cfg.googleClientId, 'test-cid');
      },
    );

    test('AppConfig.fromEnv honors custom API_BASE_URL', () {
      dotenv.testLoad(
        fileInput:
            'API_BASE_URL=https://staging.example.com\nGOOGLE_CLIENT_ID=cid2',
      );
      final cfg = AppConfig.fromEnv();
      expect(cfg.baseUrl, 'https://staging.example.com');
      expect(cfg.googleClientId, 'cid2');
    });

    test(
      'initDependencies resolves all singletons and factories cleanly',
      () async {
        dotenv.testLoad(fileInput: 'GOOGLE_CLIENT_ID=test-cid');
        await initDependencies();

        expect(sl<DioClient>(), isNotNull);
        expect(sl<ConnectivityService>(), isNotNull);
        expect(sl<AuthProvider>(), isNotNull);
        expect(sl<NavigationProvider>(), isNotNull);
        expect(sl<AdminNavigationProvider>(), isNotNull);
        expect(sl<AttendanceMarkingProvider>(), isNotNull);
        expect(sl<AttendanceGatewayProvider>(), isNotNull);
        expect(sl<AttendanceRecordsProvider>(), isNotNull);
        expect(sl<AttendanceViewProvider>(), isNotNull);
        expect(sl<UserSelectionProvider>(), isNotNull);
        expect(sl<UserAttendanceProvider>(), isNotNull);
        expect(sl<MemberManagementProvider>(), isNotNull);
        expect(sl<MoMProvider>(), isNotNull);
        expect(sl<NoticeProvider>(), isNotNull);
        expect(sl<NotificationProvider>(), isNotNull);
      },
    );
  });

  group('ConnectivityServiceImpl, DateFormatter & Error primitives', () {
    test(
      'ConnectivityServiceImpl reports connected state and stream',
      () async {
        final mockConnectivity = MockConnectivity();
        when(
          () => mockConnectivity.checkConnectivity(),
        ).thenAnswer((_) async => [ConnectivityResult.wifi]);
        when(
          () => mockConnectivity.onConnectivityChanged,
        ).thenAnswer((_) => const Stream.empty());

        final service = ConnectivityServiceImpl(connectivity: mockConnectivity);
        expect(await service.isConnected(), isTrue);
        expect(
          service.connectivityStream,
          isA<Stream<List<ConnectivityResult>>>(),
        );

        when(
          () => mockConnectivity.checkConnectivity(),
        ).thenAnswer((_) async => [ConnectivityResult.none]);
        expect(await service.isConnected(), isFalse);
      },
    );

    test('DateFormatter.toDisplayNoticeDate formats local date string', () {
      final dt = DateTime.utc(2026, 3, 15, 9, 30);
      expect(DateFormatter.toDisplayNoticeDate(dt), contains('2026'));
    });

    test('AppException.toString & Result helpers behave consistently', () {
      const ex = NetworkException('Offline');
      expect(ex.toString(), contains('Offline'));

      const ok = Success<int>(10);
      expect(ok.isSuccess, isTrue);
      expect(ok.isFailure, isFalse);
      expect(ok.dataOrNull, 10);
      expect(ok.failureOrNull, isNull);

      const err = ErrorResult<int>(ServerFailure('Oops'));
      expect(err.isFailure, isTrue);
      expect(err.dataOrNull, isNull);
      expect(err.failureOrNull, const ServerFailure('Oops'));
    });
  });

  group('Domain Entity Equatable value equality', () {
    test('compares domain entities by value and exercises role helpers', () {
      final u1 = AuthUser(
        id: '1',
        name: 'Alice Smith',
        email: 'a@kiit.ac.in',
        designation: 'Member',
        domain: 'Embedded',
        image: '',
        status: 'active',
        roll: '1',
        phone: '2',
        branch: 'CSE',
        year: '1st',
      );
      final u2 = AuthUser(
        id: '1',
        name: 'Alice Smith',
        email: 'a@kiit.ac.in',
        designation: 'Member',
        domain: 'Embedded',
        image: '',
        status: 'active',
        roll: '1',
        phone: '2',
        branch: 'CSE',
        year: '1st',
      );
      expect(u1, equals(u2));
      expect(u1.firstName, 'Alice');
      expect(u1.isAdmin, isFalse);
      expect(u1.isSuperUser, isFalse);
      expect(u1.isPrivilegedAdminOperationsUser, isFalse);

      final guestUser = AuthUser(
        id: '2',
        name: '   ',
        email: 'g@kiit.ac.in',
        designation: 'Admin',
        domain: 'Operations',
        image: '',
        status: 'active',
        roll: '2',
        phone: '3',
        branch: 'IT',
        year: '2nd',
      );
      expect(guestUser.firstName, 'Guest');
      expect(guestUser.isAdmin, isTrue);
      expect(guestUser.isSuperUser, isFalse);
      expect(guestUser.isPrivilegedAdminOperationsUser, isTrue);

      final coord = AuthUser(
        id: '3',
        name: 'Coord',
        email: 'c@kiit.ac.in',
        designation: 'Coordinator',
        domain: 'Embedded',
        image: '',
        status: 'active',
        roll: '3',
        phone: '4',
        branch: 'ECE',
        year: '3rd',
      );
      expect(coord.isSuperUser, isTrue);
      expect(coord.isPrivilegedAdminOperationsUser, isTrue);

      final m1 = Member(id: '1', name: 'A', domain: 'D', roll: '1', image: '');
      final m2 = Member(id: '1', name: 'A', domain: 'D', roll: '1', image: '');
      expect(m1, equals(m2));
      expect(m1.hashCode, equals(m2.hashCode));

      final r1 = AttendanceRecord(
        userId: '1',
        name: 'A',
        domain: 'D',
        status: AttendanceStatus.present.value,
        rollNo: '1',
        remarks: 'late',
      );
      expect(r1, equals(r1.copyWith()));
      expect(r1.copyWith(clearRemarks: true).remarks, isNull);
      expect(r1.hashCode, equals(r1.copyWith().hashCode));

      final a1 = Attendance(
        id: 'a1',
        date: '2026-03-01',
        topic: 'T',
        attendanceRecords: [r1],
      );
      final a2 = Attendance(
        id: 'a1',
        date: '2026-03-01',
        topic: 'T',
        attendanceRecords: [r1],
      );
      expect(a1, equals(a2));
      expect(a1.hashCode, equals(a2.hashCode));

      final e1 = UserAttendanceEntry(
        topic: 'T',
        date: '2026-03-01',
        categoryType: 'General',
        status: 'Present',
      );
      final e2 = UserAttendanceEntry(
        topic: 'T',
        date: '2026-03-01',
        categoryType: 'General',
        status: 'Present',
      );
      expect(e1, equals(e2));
      expect(e1.hashCode, equals(e2.hashCode));

      final sub1 = AttendanceSessionSubmission(
        date: DateTime(2026, 3, 1),
        topic: 'T',
        categoryType: 'General',
        team: 'General',
        entries: [
          AttendanceMarkEntry(userId: '1', status: 'Present', remarks: ''),
        ],
      );
      final sub2 = AttendanceSessionSubmission(
        date: DateTime(2026, 3, 1),
        topic: 'T',
        categoryType: 'General',
        team: 'General',
        entries: [
          AttendanceMarkEntry(userId: '1', status: 'Present', remarks: ''),
        ],
      );
      expect(sub1, equals(sub2));
      expect(sub1.entries.first.hashCode, equals(sub2.entries.first.hashCode));

      const mm1 = ManagedMember(
        id: '1',
        name: 'A',
        email: 'a@kiit.ac.in',
        domain: 'D',
        image: '',
        designation: 'Member',
        status: 'active',
      );
      expect(mm1.copyWith(), equals(mm1));

      final mom1 = MoM(
        id: '1',
        title: 'T',
        date: '2026-03-01',
        uploadedBy: 'U',
        meetingType: 'Scrum',
        domains: const ['Embedded'],
        meetingLink: 'https://x.com',
      );
      final mom2 = MoM(
        id: '1',
        title: 'T',
        date: '2026-03-01',
        uploadedBy: 'U',
        meetingType: 'Scrum',
        domains: const ['Embedded'],
        meetingLink: 'https://x.com',
      );
      expect(mom1, equals(mom2));
      expect(mom1.hashCode, equals(mom2.hashCode));

      final n1 = Notice(
        id: '1',
        title: 'T',
        description: 'D',
        uploadedByName: 'N',
        uploadedByEmail: 'E',
        uploadedAt: DateTime(2026, 3, 1),
      );
      final n2 = Notice(
        id: '1',
        title: 'T',
        description: 'D',
        uploadedByName: 'N',
        uploadedByEmail: 'E',
        uploadedAt: DateTime(2026, 3, 1),
      );
      expect(n1, equals(n2));
      expect(n1.hashCode, equals(n2.hashCode));

      final np1 = NoticePage(
        page: 1,
        totalPages: 1,
        totalNotices: 1,
        notices: [n1],
      );
      final np2 = NoticePage(
        page: 1,
        totalPages: 1,
        totalNotices: 1,
        notices: [n2],
      );
      expect(np1, equals(np2));
      expect(np1.hashCode, equals(np2.hashCode));
    });

    test(
      'NavigationProvider and AdminNavigationProvider update selected index',
      () {
        final nav = NavigationProvider();
        expect(nav.currentIndex, 0);
        nav.setIndex(0);
        nav.setIndex(2);
        expect(nav.currentIndex, 2);

        final adminNav = AdminNavigationProvider();
        expect(adminNav.currentIndex, 0);
        adminNav.setIndex(0);
        adminNav.setIndex(1);
        expect(adminNav.currentIndex, 1);
      },
    );
  });
}
