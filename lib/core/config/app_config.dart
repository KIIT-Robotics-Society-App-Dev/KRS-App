import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Centralized runtime configuration backed by environment variables with
/// safe production defaults.
class AppConfig {
  AppConfig({
    required this.baseUrl,
    required this.googleClientId,
    this.connectTimeout = const Duration(seconds: 15),
    this.sendTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 30),
  });

  factory AppConfig.fromEnv() {
    String envValue(String key) {
      if (!dotenv.isInitialized) return '';
      return (dotenv.env[key] ?? '').trim();
    }

    final envBaseUrl = envValue('API_BASE_URL');
    return AppConfig(
      baseUrl:
          envBaseUrl.isNotEmpty
              ? envBaseUrl
              : 'https://krs-app-server.vercel.app',
      googleClientId: envValue('GOOGLE_CLIENT_ID'),
    );
  }

  final String baseUrl;
  final String googleClientId;
  final Duration connectTimeout;
  final Duration sendTimeout;
  final Duration receiveTimeout;
}
