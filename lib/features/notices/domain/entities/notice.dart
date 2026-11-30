import 'package:equatable/equatable.dart';

class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.title,
    required this.description,
    this.attachmentLink,
    required this.uploadedByName,
    required this.uploadedByEmail,
    required this.uploadedAt,
  });

  final String id;
  final String title;
  final String description;
  final String? attachmentLink;
  final String uploadedByName;
  final String uploadedByEmail;
  final DateTime uploadedAt;

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    attachmentLink,
    uploadedByName,
    uploadedByEmail,
    uploadedAt,
  ];
}

class NoticePage extends Equatable {
  const NoticePage({
    required this.page,
    required this.totalPages,
    required this.totalNotices,
    required this.notices,
  });

  final int page;
  final int totalPages;
  final int totalNotices;
  final List<Notice> notices;

  @override
  List<Object?> get props => [page, totalPages, totalNotices, notices];
}
