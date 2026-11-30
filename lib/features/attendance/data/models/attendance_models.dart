import '../../domain/entities/attendance_entities.dart';

class MemberModel extends Member {
  const MemberModel({
    required super.id,
    required super.name,
    required super.domain,
    required super.roll,
    required super.image,
  });

  factory MemberModel.fromJson(Map<String, dynamic> json) {
    return MemberModel(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      domain: json['domain']?.toString() ?? '',
      roll: json['roll']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'name': name,
    'domain': domain,
    'roll': roll,
    'image': image,
  };
}

class AttendanceRecordModel extends AttendanceRecord {
  const AttendanceRecordModel({
    required super.userId,
    required super.name,
    required super.domain,
    required super.status,
    required super.rollNo,
    super.image,
    super.remarks,
  });

  factory AttendanceRecordModel.fromJson(Map<String, dynamic> json) {
    final userRaw = json['user'];
    final user =
        userRaw is Map
            ? Map<String, dynamic>.from(userRaw)
            : const <String, dynamic>{};

    return AttendanceRecordModel(
      userId: user['_id']?.toString() ?? '',
      name: user['name']?.toString() ?? '',
      domain: user['domain']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      rollNo: user['roll']?.toString() ?? '',
      remarks: json['remarks']?.toString(),
      image: json['image']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'domain': domain,
    'status': status,
    'roll': rollNo,
    if (remarks != null) 'remarks': remarks,
  };
}

class AttendanceModel extends Attendance {
  const AttendanceModel({
    required super.id,
    required super.date,
    required super.topic,
    super.categoryType,
    super.team,
    required super.attendanceRecords,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    final recordsRaw =
        json['attendanceRecords'] ?? json['attendance_records'] ?? const [];
    final recordsList = recordsRaw is List ? recordsRaw : const [];

    return AttendanceModel(
      id: json['_id']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      topic: json['topic']?.toString() ?? '',
      categoryType: json['categoryType']?.toString(),
      team: json['team']?.toString(),
      attendanceRecords:
          recordsList
              .whereType<Map<dynamic, dynamic>>()
              .map(
                (item) => AttendanceRecordModel.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList(),
    );
  }
}

class UserAttendanceEntryModel extends UserAttendanceEntry {
  const UserAttendanceEntryModel({
    required super.topic,
    required super.date,
    required super.categoryType,
    required super.status,
  });

  factory UserAttendanceEntryModel.fromJson(Map<String, dynamic> json) {
    return UserAttendanceEntryModel(
      topic: json['topic']?.toString() ?? 'No Topic',
      date: json['date']?.toString() ?? 'No Date',
      categoryType: json['categoryType']?.toString() ?? 'General',
      status: json['status']?.toString() ?? 'Unknown',
    );
  }
}
