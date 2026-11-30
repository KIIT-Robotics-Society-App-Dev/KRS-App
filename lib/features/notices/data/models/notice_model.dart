import '../../domain/entities/notice.dart';

class NoticeModel extends Notice {
  const NoticeModel({
    required super.id,
    required super.title,
    required super.description,
    super.attachmentLink,
    required super.uploadedByName,
    required super.uploadedByEmail,
    required super.uploadedAt,
  });

  factory NoticeModel.fromJson(Map<String, dynamic> json) {
    final uploadedBy = json['uploadedBy'];
    var uploadedByName = '';
    var uploadedByEmail = '';
    if (uploadedBy is Map) {
      uploadedByName = uploadedBy['name']?.toString() ?? '';
      uploadedByEmail = uploadedBy['email']?.toString() ?? '';
    }

    DateTime uploadedAt;
    try {
      uploadedAt = DateTime.parse(json['uploadedAt'].toString());
    } catch (_) {
      uploadedAt = DateTime.now();
    }

    return NoticeModel(
      id: json['_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      attachmentLink: json['attachmentLink']?.toString(),
      uploadedByName: uploadedByName,
      uploadedByEmail: uploadedByEmail,
      uploadedAt: uploadedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'title': title,
    'description': description,
    'attachmentLink': attachmentLink,
    'uploadedBy': {'name': uploadedByName, 'email': uploadedByEmail},
    'uploadedAt': uploadedAt.toIso8601String(),
  };
}

class NoticePageModel extends NoticePage {
  const NoticePageModel({
    required super.page,
    required super.totalPages,
    required super.totalNotices,
    required super.notices,
  });

  factory NoticePageModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value, {int fallback = 1}) {
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? fallback;
      return fallback;
    }

    final noticesRaw = json['notices'];
    final noticesList =
        noticesRaw is List
            ? noticesRaw
            : (noticesRaw is Map ? noticesRaw.values.toList() : <dynamic>[]);

    return NoticePageModel(
      page: parseInt(json['page']),
      totalPages: parseInt(json['totalPages']),
      totalNotices: parseInt(json['totalNotices'], fallback: 0),
      notices:
          noticesList
              .whereType<Map<dynamic, dynamic>>()
              .map(
                (item) => NoticeModel.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList(),
    );
  }
}
