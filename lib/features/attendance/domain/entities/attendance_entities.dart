import 'package:equatable/equatable.dart';

enum AttendanceStatus {
  present('Present'),
  absent('Absent'),
  absentWithReason('Absent with reason'),
  presentOnline('Present Online');

  const AttendanceStatus(this.value);
  final String value;
}

class Member extends Equatable {
  const Member({
    required this.id,
    required this.name,
    required this.domain,
    required this.roll,
    required this.image,
  });

  final String id;
  final String name;
  final String domain;
  final String roll;
  final String image;

  @override
  List<Object?> get props => [id, name, domain, roll, image];
}

class AttendanceRecord extends Equatable {
  const AttendanceRecord({
    required this.userId,
    required this.name,
    required this.domain,
    required this.status,
    required this.rollNo,
    this.image,
    this.remarks,
  });

  final String userId;
  final String name;
  final String domain;
  final String status;
  final String rollNo;
  final String? remarks;
  final String? image;

  AttendanceRecord copyWith({
    String? userId,
    String? name,
    String? domain,
    String? status,
    String? rollNo,
    String? remarks,
    bool clearRemarks = false,
    String? image,
  }) {
    return AttendanceRecord(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      domain: domain ?? this.domain,
      status: status ?? this.status,
      rollNo: rollNo ?? this.rollNo,
      remarks: clearRemarks ? null : (remarks ?? this.remarks),
      image: image ?? this.image,
    );
  }

  @override
  List<Object?> get props => [
    userId,
    name,
    domain,
    status,
    rollNo,
    remarks,
    image,
  ];
}

class Attendance extends Equatable {
  const Attendance({
    required this.id,
    required this.date,
    required this.topic,
    this.categoryType,
    this.team,
    required this.attendanceRecords,
  });

  final String id;
  final String date;
  final String topic;
  final String? categoryType;
  final String? team;
  final List<AttendanceRecord> attendanceRecords;

  @override
  List<Object?> get props => [
    id,
    date,
    topic,
    categoryType,
    team,
    attendanceRecords,
  ];
}

class UserAttendanceEntry extends Equatable {
  const UserAttendanceEntry({
    required this.topic,
    required this.date,
    required this.categoryType,
    required this.status,
  });

  final String topic;
  final String date;
  final String categoryType;
  final String status;

  @override
  List<Object?> get props => [topic, date, categoryType, status];
}

class AttendanceSessionSubmission extends Equatable {
  const AttendanceSessionSubmission({
    required this.date,
    required this.topic,
    required this.categoryType,
    required this.team,
    required this.entries,
  });

  final DateTime date;
  final String topic;
  final String categoryType;
  final String team;
  final List<AttendanceMarkEntry> entries;

  @override
  List<Object?> get props => [date, topic, categoryType, team, entries];
}

class AttendanceMarkEntry extends Equatable {
  const AttendanceMarkEntry({
    required this.userId,
    required this.status,
    required this.remarks,
  });

  final String userId;
  final String status;
  final String remarks;

  @override
  List<Object?> get props => [userId, status, remarks];
}
