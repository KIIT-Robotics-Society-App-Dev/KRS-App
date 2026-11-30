import 'package:equatable/equatable.dart';

class MoM extends Equatable {
  const MoM({
    required this.id,
    required this.title,
    required this.date,
    required this.uploadedBy,
    required this.meetingType,
    required this.domains,
    required this.meetingLink,
  });

  final String id;
  final String title;
  final String date;
  final String uploadedBy;
  final String meetingType;
  final List<String> domains;
  final String meetingLink;

  @override
  List<Object?> get props => [
    id,
    title,
    date,
    uploadedBy,
    meetingType,
    domains,
    meetingLink,
  ];
}
