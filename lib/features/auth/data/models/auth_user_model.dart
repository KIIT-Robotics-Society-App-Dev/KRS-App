import '../../domain/entities/auth_user.dart';

/// Data model for user payload returned by auth endpoints.
class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.designation,
    required super.domain,
    required super.image,
    required super.status,
    required super.roll,
    required super.phone,
    required super.branch,
    required super.year,
  });

  factory AuthUserModel.fromJson(
    Map<String, dynamic> json, {
    String fallbackId = '',
  }) {
    return AuthUserModel(
      id: (json['id'] ?? json['_id'] ?? fallbackId).toString(),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      designation: json['designation']?.toString() ?? 'Member',
      domain: json['domain']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      roll: json['roll']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      branch: json['branch']?.toString() ?? '',
      year: json['year']?.toString() ?? '',
    );
  }
}

class AuthResponseModel {
  const AuthResponseModel({
    required this.token,
    this.refreshToken,
    required this.user,
  });

  final String? token;
  final String? refreshToken;
  final AuthUserModel? user;

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final userRaw = json['user'];
    return AuthResponseModel(
      token: json['token']?.toString(),
      refreshToken: json['refreshToken']?.toString(),
      user:
          userRaw is Map<String, dynamic>
              ? AuthUserModel.fromJson(userRaw)
              : (userRaw is Map
                  ? AuthUserModel.fromJson(Map<String, dynamic>.from(userRaw))
                  : null),
    );
  }
}
