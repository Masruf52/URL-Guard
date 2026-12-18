import 'package:dio/dio.dart';
import '../../core/constants/app_constants.dart';
import '../../shared/models/security_report.dart';

class ScannerApiClient {
  final Dio _dio;
  final String baseUrl;

  ScannerApiClient({
    Dio? dio,
    this.baseUrl = AppConstants.defaultBackendUrl,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: const Duration(seconds: 5),
                receiveTimeout: const Duration(seconds: 8),
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            );

  Future<SecurityReport?> scanUrl(String targetUrl) async {
    try {
      final response = await _dio.post(
        '/scan',
        data: {'url': targetUrl},
      );

      if (response.statusCode == 200 && response.data != null) {
        final Map<String, dynamic> data = response.data is String
            ? Map<String, dynamic>.from(response.data as Map)
            : Map<String, dynamic>.from(response.data);

        if (data['success'] == true) {
          return SecurityReport.fromJson(data);
        }
      }
    } catch (_) {
      // Backend unavailable or error; return null to trigger graceful local heuristic fallback
    }
    return null;
  }
}
