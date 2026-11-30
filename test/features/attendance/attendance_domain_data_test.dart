import 'package:flutter_test/flutter_test.dart';
import 'package:krs_app/core/config/app_config.dart';
import 'package:krs_app/core/constants/api_endpoints.dart';
import 'package:krs_app/core/error/failures.dart';
import 'package:krs_app/core/network/dio_client.dart';
import 'package:krs_app/core/network/session_manager.dart';
import 'package:krs_app/features/attendance/data/datasources/attendance_remote_datasource.dart';
import 'package:krs_app/features/attendance/data/models/attendance_models.dart';
import 'package:krs_app/features/attendance/data/repositories/attendance_repository_impl.dart';
import 'package:krs_app/features/attendance/domain/entities/attendance_entities.dart';
import 'package:krs_app/features/attendance/domain/usecases/attendance_usecases.dart';
import 'package:krs_app/features/attendance/presentation/providers/attendance_gateway_provider.dart';
import 'package:krs_app/features/attendance/presentation/providers/attendance_marking_provider.dart';
import 'package:krs_app/features/attendance/presentation/providers/attendance_records_provider.dart';
import 'package:krs_app/features/attendance/presentation/providers/attendance_view_provider.dart';
import 'package:krs_app/features/attendance/presentation/providers/user_attendance_provider.dart';
import 'package:krs_app/features/attendance/presentation/providers/user_selection_provider.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/network/dio_client_interceptors_test.dart';

void main() {
  group('Attendance models', () {
    test(
      'parses MemberModel, AttendanceModel, AttendanceRecordModel & copyWith',
      () {
        final member = MemberModel.fromJson({
          '_id': 'm1',
          'name': 'Riya',
          'domain': 'Embedded',
          'roll': 2205101,
          'image': '',
        });
        expect(member.roll, '2205101');
        expect(member.toJson()['_id'], 'm1');

        final attendance = AttendanceModel.fromJson({
          '_id': 'a1',
          'date': '2026-03-01',
          'topic': 'ROS Workshop',
          'categoryType': 'Domain',
          'team': 'Embedded',
          'attendance_records': [
            {
              'user': {
                '_id': 'm1',
                'name': 'Riya',
                'domain': 'Embedded',
                'roll': '2205101',
              },
              'status': 'Absent with reason',
              'remarks': 'Exam',
              'image': 'https://img',
            },
          ],
        });

        expect(attendance.attendanceRecords.length, 1);
        final rec = attendance.attendanceRecords.first;
        expect(rec.remarks, 'Exam');

        final cleared = rec.copyWith(status: 'Present', clearRemarks: true);
        expect(cleared.status, 'Present');
        expect(cleared.remarks, isNull);
      },
    );

    test(
      'parses UserAttendanceEntryModel with defaults for missing fields',
      () {
        final entry = UserAttendanceEntryModel.fromJson({});
        expect(entry.topic, 'No Topic');
        expect(entry.date, 'No Date');
        expect(entry.categoryType, 'General');
        expect(entry.status, 'Unknown');
      },
    );
  });

  group('AttendanceRepositoryImpl & Providers', () {
    late InMemoryTokenStorage tokenStorage;
    late SessionManager sessionManager;

    setUp(() {
      tokenStorage = InMemoryTokenStorage()..accessToken = 'jwt';
      sessionManager = SessionManager();
    });

    tearDown(() async {
      await sessionManager.dispose();
    });

    AttendanceRepositoryImpl buildRepo(AdapterHandler handler) {
      final client = DioClient(
        config: AppConfig(baseUrl: 'https://example.test', googleClientId: ''),
        tokenStorage: tokenStorage,
        sessionManager: sessionManager,
        adapter: FakeHttpClientAdapter(handler),
      );
      return AttendanceRepositoryImpl(
        AttendanceRemoteDataSourceImpl(client.dio),
      );
    }

    test(
      'AttendanceMarkingProvider filters domain, tracks unmarked, and submits',
      () async {
        Map<String, dynamic>? submittedPayload;
        final repo = buildRepo((options, _, __) async {
          if (options.path == ApiEndpoints.attendanceMembers) {
            return jsonResponse([
              {
                '_id': 'm1',
                'name': 'Alice',
                'domain': 'Embedded',
                'roll': '101',
                'image': '',
              },
              {
                '_id': 'm2',
                'name': 'Bob',
                'domain': 'Web Development',
                'roll': '102',
                'image': '',
              },
            ], 200);
          }
          if (options.path == ApiEndpoints.attendanceMark) {
            submittedPayload = Map<String, dynamic>.from(options.data as Map);
            return jsonResponse({'ok': true}, 201);
          }
          return jsonResponse({}, 404);
        });

        final provider = AttendanceMarkingProvider(
          fetchMembersUseCase: FetchAttendanceMembersUseCase(repo),
          submitSessionUseCase: SubmitAttendanceSessionUseCase(repo),
        );

        provider.setAttendanceSession(
          topic: 'Kickoff',
          date: DateTime(2026, 3, 1),
          categoryType: 'Domain',
          team: 'Embedded',
        );
        await provider.fetchMembersForAttendance();
        expect(provider.members.length, 1);
        expect(provider.getUnmarkedMembers().length, 1);

        provider.highlightUnmarkedMembers();
        expect(provider.highlightedMembers, contains('m1'));

        provider.updateMemberStatusWithReason(
          'm1',
          AttendanceStatus.absentWithReason.value,
          'Lab',
        );
        expect(provider.getUnmarkedMembers(), isEmpty);

        final result = await provider.saveAttendance();
        expect(result.isSuccess, isTrue);
        expect(submittedPayload?['topic'], 'Kickoff');
        expect(
          (submittedPayload?['attendanceRecords'] as List).first['remarks'],
          'Lab',
        );
      },
    );

    test(
      'AttendanceGatewayProvider validates dates and queries dd/MM/yyyy range',
      () async {
        String? fromParam;
        String? toParam;
        final repo = buildRepo((options, _, __) async {
          fromParam = options.queryParameters['from']?.toString();
          toParam = options.queryParameters['to']?.toString();
          return jsonResponse([], 200);
        });

        final provider = AttendanceGatewayProvider(
          FetchAttendanceByDateRangeUseCase(repo),
        );

        final missingResult = await provider.fetchAttendanceByRange();
        expect(missingResult.failureOrNull, isA<ValidationFailure>());

        provider.setFromDate(DateTime(2026, 1, 2));
        provider.setToDate(DateTime(2026, 1, 15));
        expect(provider.canProceed, isTrue);

        final okResult = await provider.fetchAttendanceByRange();
        expect(okResult.isSuccess, isTrue);
        expect(fromParam, '02/01/2026');
        expect(toParam, '15/01/2026');
      },
    );

    test(
      'AttendanceRecordsProvider & AttendanceViewProvider handle fetch, edit, save, delete',
      () async {
        var patched = false;
        var deleted = false;
        final repo = buildRepo((options, _, __) async {
          if (options.path == ApiEndpoints.attendanceAll) {
            return jsonResponse([
              {
                '_id': 'att1',
                'date': '2026-03-01',
                'topic': 'Scrum',
                'attendanceRecords': [
                  {
                    'user': {
                      '_id': 'u1',
                      'name': 'Riya',
                      'domain': 'Embedded',
                      'roll': '2205101',
                    },
                    'status': 'Absent',
                  },
                ],
              },
            ], 200);
          }
          if (options.path == ApiEndpoints.attendanceUpdateById) {
            patched = true;
            return jsonResponse({'ok': true}, 200);
          }
          if (options.path == ApiEndpoints.attendanceDeleteRecord) {
            deleted = true;
            return jsonResponse({'ok': true}, 200);
          }
          return jsonResponse({}, 404);
        });

        final recordsProvider = AttendanceRecordsProvider(
          FetchAllAttendanceUseCase(repo),
        );
        await recordsProvider.fetchRecords();
        expect(recordsProvider.filteredRecords.length, 1);
        recordsProvider.updateSearchQuery('other');
        expect(recordsProvider.filteredRecords, isEmpty);

        final viewProvider = AttendanceViewProvider(
          fetchAllAttendanceUseCase: FetchAllAttendanceUseCase(repo),
          updateUserAttendanceUseCase: UpdateUserAttendanceUseCase(repo),
          deleteAttendanceRecordUseCase: DeleteAttendanceRecordUseCase(repo),
        );
        await viewProvider.fetchAttendance('2026-03-01', 'Scrum');
        expect(viewProvider.attendance?.id, 'att1');

        viewProvider.updateRecordStatusAndReason(
          'u1',
          'Absent with reason',
          '',
        );
        expect(viewProvider.canSave, isFalse);

        viewProvider.updateRecordStatusAndReason(
          'u1',
          'Absent with reason',
          'Medical',
        );
        expect(viewProvider.canSave, isTrue);

        final saveRes = await viewProvider.saveAllChanges();
        expect(saveRes.isSuccess, isTrue);
        expect(patched, isTrue);
        expect(viewProvider.hasUnsavedChanges, isFalse);

        final delRes = await viewProvider.deleteCurrentAttendance();
        expect(delRes.isSuccess, isTrue);
        expect(deleted, isTrue);
      },
    );

    test(
      'UserSelectionProvider & UserAttendanceProvider load and map statuses',
      () async {
        final repo = buildRepo((options, _, __) async {
          if (options.path == ApiEndpoints.attendanceMembers) {
            return jsonResponse([
              {
                '_id': 'u1',
                'name': 'Karan',
                'domain': 'Operations',
                'roll': '2205777',
                'image': '',
              },
            ], 200);
          }
          if (options.path == ApiEndpoints.userAttendanceById) {
            return jsonResponse({
              'data': [
                {
                  'topic': 'Intro',
                  'date': '2026-03-01',
                  'categoryType': 'General',
                  'status': 'Present',
                },
              ],
            }, 200);
          }
          return jsonResponse({}, 404);
        });

        final selectionProvider = UserSelectionProvider(
          FetchAttendanceMembersUseCase(repo),
        );
        await selectionProvider.fetchMembers();
        expect(selectionProvider.filteredMembers.length, 1);
        selectionProvider.updateSearchQuery('2205777');
        expect(selectionProvider.filteredMembers.length, 1);

        final userAttProvider = UserAttendanceProvider(
          GetUserAttendanceUseCase(repo),
        );
        await userAttProvider.fetchUserAttendance(
          userId: 'u1',
          userName: 'Karan',
          userDomain: 'Operations',
        );
        expect(userAttProvider.attendanceRecords.length, 1);
        expect(userAttProvider.getStatusColor('Present'), Colors.green);
        expect(userAttProvider.getStatusColor('Absent'), Colors.red);
        expect(userAttProvider.getStatusColor('Unknown'), Colors.grey);
      },
    );
  });
}
