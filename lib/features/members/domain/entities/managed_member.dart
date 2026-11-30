import 'package:equatable/equatable.dart';

class ManagedMember extends Equatable {
  const ManagedMember({
    required this.id,
    required this.name,
    required this.email,
    required this.domain,
    required this.image,
    required this.designation,
    required this.status,
  });

  final String id;
  final String name;
  final String email;
  final String domain;
  final String image;
  final String designation;
  final String status;

  ManagedMember copyWith({String? designation, String? status}) {
    return ManagedMember(
      id: id,
      name: name,
      email: email,
      domain: domain,
      image: image,
      designation: designation ?? this.designation,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    domain,
    image,
    designation,
    status,
  ];
}
