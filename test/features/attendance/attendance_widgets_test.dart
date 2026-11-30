import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:krs_app/core/di/injection_container.dart';
import 'package:krs_app/core/error/failures.dart';
import 'package:krs_app/core/error/result.dart';
import 'package:krs_app/features/attendance/domain/entities/attendance_entities.dart';
import 'package:krs_app/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:krs_app/features/attendance/domain/usecases/attendance_usecases.dart';
import 'package:krs_app/features/attendance/presentation/pages/attendance_home_page.dart';
import 'package:krs_app/features/attendance/presentation/pages/attendance_marking_page.dart';
import 'package:krs_app/features/attendance/presentation/pages/attendance_record_page.dart';
import 'package:krs_app/features/attendance/presentation/pages/attendance_view_page.dart';
import 'package:krs_app/features/attendance/presentation/providers/attendance_marking_provider.dart';
import 'package:krs_app/features/attendance/presentation/providers/attendance_records_provider.dart';
import 'package:krs_app/features/attendance/presentation/providers/attendance_view_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class FakeAttendanceRepository implements AttendanceRepository {
  Result<List<Member>>? membersResult;
  Result<List<Attendance>>? allAttendanceResult;
  bool submitted = false;
  bool updatedUser = false;

  @override
  Future<Result<List<Member>>> fetchMembers(String team) async {
    return membersResult ??
        const Success([
          Member(
            id: 'm1',
            name: 'Aarav',
            domain: 'Embedded',
            roll: '2205100',
            image: '',
          ),
        ]);
  }

  @override
  Future<Result<void>> submitAttendanceSession(
    AttendanceSessionSubmission submission,
  ) async {
    submitted = true;
    return const Success(null);
  }

  @override
  Future<Result<List<Attendance>>> fetchAllAttendance() async {
    return allAttendanceResult ??
        const Success([
          Attendance(
            id: 'att1',
            date: '2026-03-01',
            topic: 'Intro Session',
            attendanceRecords: [
              AttendanceRecord(
                userId: 'm1',
                name: 'Aarav',
                domain: 'Embedded',
                status: 'Present',
                rollNo: '2205100',
              ),
            ],
          ),
        ]);
  }

  @override
  Future<Result<List<Attendance>>> fetchAttendanceByDateRange({
    required DateTime from,
    required DateTime to,
  }) async {
    return fetchAllAttendance();
  }

  @override
  Future<Result<void>> updateUserAttendance({
    required String attendanceId,
    required String userId,
    required String status,
    String? remarks,
  }) async {
    updatedUser = true;
    return const Success(null);
  }

  @override
  Future<Result<void>> deleteAttendanceRecord(String attendanceId) async {
    return const Success(null);
  }

  @override
  Future<Result<List<UserAttendanceEntry>>> getUserAttendanceById(
    String userId,
  ) async {
    return const Success([]);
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

  testWidgets('AttendanceHomePage renders cards and opens setup dialog', (
    tester,
  ) async {
    final repo = FakeAttendanceRepository();
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create:
            (_) => AttendanceMarkingProvider(
              fetchMembersUseCase: FetchAttendanceMembersUseCase(repo),
              submitSessionUseCase: SubmitAttendanceSessionUseCase(repo),
            ),
        child: const MaterialApp(home: AttendanceHomePage()),
      ),
    );

    expect(find.text('Attendance Management'), findsOneWidget);
    await tester.tap(find.text('Mark New Attendance'));
    await tester.pumpAndSettle();
    expect(find.text('Setup Attendance'), findsOneWidget);
  });

  testWidgets(
    'AttendanceMarkingPage shows snackbar on unmarked save and saves once marked',
    (tester) async {
      final repo = FakeAttendanceRepository();
      final provider = AttendanceMarkingProvider(
        fetchMembersUseCase: FetchAttendanceMembersUseCase(repo),
        submitSessionUseCase: SubmitAttendanceSessionUseCase(repo),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: const MaterialApp(home: AttendanceMarkingPage()),
        ),
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 700));

      expect(find.text('Aarav'), findsOneWidget);
      await tester.tap(find.text('Save Attendance'));
      await tester.pumpAndSettle();
      expect(
        find.text('Please mark attendance for all members'),
        findsOneWidget,
      );

      await tester.tap(find.text('Present'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Attendance'));
      await tester.pumpAndSettle();

      expect(repo.submitted, isTrue);
      expect(find.text('Attendance Saved!'), findsOneWidget);
    },
  );

  testWidgets(
    'AttendanceRecordsPage handles error retry and search filtering',
    (tester) async {
      final repo =
          FakeAttendanceRepository()
            ..allAttendanceResult = const ErrorResult(
              NetworkFailure('No internet connection'),
            );
      final provider = AttendanceRecordsProvider(
        FetchAllAttendanceUseCase(repo),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: const MaterialApp(home: AttendanceRecordsPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('No internet connection'), findsOneWidget);

      repo.allAttendanceResult = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Intro Session'), findsOneWidget);
    },
  );

  testWidgets(
    'AttendanceViewPage loads record, edits status, and saves update',
    (tester) async {
      final repo = FakeAttendanceRepository();
      sl.registerFactory(
        () => AttendanceViewProvider(
          fetchAllAttendanceUseCase: FetchAllAttendanceUseCase(repo),
          updateUserAttendanceUseCase: UpdateUserAttendanceUseCase(repo),
          deleteAttendanceRecordUseCase: DeleteAttendanceRecordUseCase(repo),
        ),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: AttendanceViewPage(title: 'Intro Session', date: '2026-03-01'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aarav'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.edit));
      await tester.pumpAndSettle();
      expect(find.text('Edit Attendance'), findsOneWidget);

      // Change dropdown to Absent
      await tester.tap(find.text('Present').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Absent').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save Attendance'));
      await tester.pumpAndSettle();
      expect(repo.updatedUser, isTrue);
      expect(find.text('Attendance Updated!'), findsOneWidget);
    },
  );
}
