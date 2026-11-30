import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/exceptions.dart';
import '../models/auth_user_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthResponseModel> login({
    required String email,
    required String password,
    String? fcmToken,
  });

  Future<AuthResponseModel> signup({
    required String name,
    required String email,
    required String domain,
    required String roll,
    required String phone,
    required String branch,
    required String year,
    required String password,
    String? fcmToken,
  });

  Future<AuthResponseModel> googleLogin({
    required String idToken,
    String? fcmToken,
  });

  Future<AuthUserModel> fetchDashboardUser({String? fallbackId});

  Future<String> forgotPassword({required String email});

  Future<String> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<AuthResponseModel> login({
    required String email,
    required String password,
    String? fcmToken,
  }) async {
    final response = await _dio.post<dynamic>(
      ApiEndpoints.login,
      data: {
        'email': email,
        'password': password,
        if (fcmToken != null && fcmToken.isNotEmpty) 'fcmToken': fcmToken,
      },
      options: Options(extra: {'skipAuth': true}),
    );
    return _parseAuthResponse(response.data);
  }

  @override
  Future<AuthResponseModel> signup({
    required String name,
    required String email,
    required String domain,
    required String roll,
    required String phone,
    required String branch,
    required String year,
    required String password,
    String? fcmToken,
  }) async {
    final response = await _dio.post<dynamic>(
      ApiEndpoints.signup,
      data: {
        'name': name,
        'email': email,
        'domain': domain,
        'roll': roll,
        'phone': phone,
        'branch': branch,
        'year': year,
        'password': password,
        'designation': 'Member',
        if (fcmToken != null && fcmToken.isNotEmpty) 'fcmToken': fcmToken,
      },
      options: Options(extra: {'skipAuth': true}),
    );
    return _parseAuthResponse(response.data);
  }

  @override
  Future<AuthResponseModel> googleLogin({
    required String idToken,
    String? fcmToken,
  }) async {
    final response = await _dio.post<dynamic>(
      ApiEndpoints.googleLogin,
      data: {
        'idToken': idToken,
        if (fcmToken != null && fcmToken.isNotEmpty) 'fcmToken': fcmToken,
      },
      options: Options(extra: {'skipAuth': true}),
    );
    return _parseAuthResponse(response.data);
  }

  @override
  Future<AuthUserModel> fetchDashboardUser({String? fallbackId}) async {
    final response = await _dio.get<dynamic>(ApiEndpoints.dashboard);
    final data = response.data;
    if (data is Map && data['user'] is Map) {
      return AuthUserModel.fromJson(
        Map<String, dynamic>.from(data['user'] as Map),
        fallbackId: fallbackId ?? '',
      );
    }
    throw const SerializationException('Invalid dashboard user payload.');
  }

  @override
  Future<String> forgotPassword({required String email}) async {
    final response = await _dio.post<dynamic>(
      ApiEndpoints.forgotPassword,
      data: {'email': email},
      options: Options(
        extra: {'skipAuth': true},
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
    return _extractMessage(response.data, fallback: 'Success.');
  }

  @override
  Future<String> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    final response = await _dio.post<dynamic>(
      ApiEndpoints.resetPassword,
      data: {'email': email, 'otp': otp, 'newPassword': newPassword},
      options: Options(
        extra: {'skipAuth': true},
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
    return _extractMessage(response.data, fallback: 'Success.');
  }

  AuthResponseModel _parseAuthResponse(dynamic data) {
    if (data is Map) {
      return AuthResponseModel.fromJson(Map<String, dynamic>.from(data));
    }
    throw const SerializationException('Invalid authentication response.');
  }

  String _extractMessage(dynamic data, {required String fallback}) {
    if (data is Map && data['message'] != null) {
      final msg = data['message'].toString().trim();
      if (msg.isNotEmpty) return msg;
    }
    return fallback;
  }
}
