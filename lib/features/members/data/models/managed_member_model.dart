import '../../domain/entities/managed_member.dart';

class ManagedMemberModel extends ManagedMember {
  const ManagedMemberModel({
    required super.id,
    required super.name,
    required super.email,
    required super.domain,
    required super.image,
    required super.designation,
    required super.status,
  });

  factory ManagedMemberModel.fromJson(Map<String, dynamic> json) {
    return ManagedMemberModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      domain: json['domain']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      designation: json['designation']?.toString() ?? 'Member',
      status: json['status']?.toString() ?? 'active',
    );
  }
}
