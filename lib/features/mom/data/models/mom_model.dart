import '../../domain/entities/mom.dart';

class MoMModel extends MoM {
  const MoMModel({
    required super.id,
    required super.title,
    required super.date,
    required super.uploadedBy,
    required super.meetingType,
    required super.domains,
    required super.meetingLink,
  });

  factory MoMModel.fromJson(Map<String, dynamic> json) {
    final uploadedByRaw = json['uploadedBy'];
    final uploadedBy =
        uploadedByRaw is Map
            ? (uploadedByRaw['name']?.toString() ?? 'Unknown')
            : (uploadedByRaw?.toString() ?? 'Unknown');

    final uploadedAtRaw = json['uploadedAt']?.toString();
    final date =
        (uploadedAtRaw != null && uploadedAtRaw.isNotEmpty)
            ? uploadedAtRaw.split('T').first
            : 'Unknown';

    final rawDomains = json['domains'];
    final domains =
        rawDomains is List
            ? rawDomains.map((e) => e.toString()).toList()
            : <String>[];

    return MoMModel(
      id: json['_id']?.toString() ?? 'Unknown',
      title: json['title']?.toString() ?? 'Untitled',
      date: date,
      uploadedBy: uploadedBy,
      meetingType: json['meetType']?.toString() ?? 'Unknown',
      domains: domains,
      meetingLink: json['docLink']?.toString() ?? 'Unknown',
    );
  }
}
