import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_constants.dart';

/// Pure domain entity representing an authenticated society member.
class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.designation,
    required this.domain,
    required this.image,
    required this.status,
    required this.roll,
    required this.phone,
    required this.branch,
    required this.year,
  });

  final String id;
  final String name;
  final String email;
  final String designation;
  final String domain;
  final String image;
  final String status;
  final String roll;
  final String phone;
  final String branch;
  final String year;

  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Guest';
    return trimmed.split(' ').first;
  }

  bool get isAdmin => AppConstants.adminDesignations.contains(designation);

  bool get isSuperUser =>
      AppConstants.superUserDesignations.contains(designation);

  bool get isPrivilegedAdminOperationsUser {
    if (AppConstants.privilegedAdminDesignations.contains(designation)) {
      return true;
    }
    return designation == 'Admin' && domain == 'Operations';
  }

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    designation,
    domain,
    image,
    status,
    roll,
    phone,
    branch,
    year,
  ];
}
