import 'package:dio/dio.dart';

/// Dio API client with short timeouts and zero request/response logging.
/// Never logs chat content, referral details, coordinates, or codes.
class EnatSafeApiClient {
  final Dio _dio;

  EnatSafeApiClient({String? baseUrl})
      : _dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? _defaultBaseUrl(),
            connectTimeout: const Duration(seconds: 25),
            receiveTimeout: const Duration(seconds: 40),
            sendTimeout: const Duration(seconds: 20),
            headers: const {'Content-Type': 'application/json'},
          ),
        );

  static String _defaultBaseUrl() {
    const fromEnv = String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) return fromEnv.replaceAll(RegExp(r'/+$'), '');
    return 'https://enatsafe.onrender.com';
  }

  Future<bool> checkHealth() async {
    final res = await _dio.get('/health');
    return res.statusCode == 200;
  }

  Future<List<Map<String, dynamic>>> getServices({
    String? type,
    double? lat,
    double? lng,
  }) async {
    final res = await _dio.get(
      '/services',
      queryParameters: {
        if (type != null && type.isNotEmpty) 'type': type,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
      },
    );
    final data = res.data;
    if (data is List) {
      return data.cast<Map<String, dynamic>>();
    }
    if (data is Map && data['services'] is List) {
      return (data['services'] as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  Future<Map<String, dynamic>> postChat({
    required String message,
    required String language,
    List<Map<String, String>> history = const [],
    double? lat,
    double? lng,
  }) async {
    final res = await _dio.post(
      '/chat',
      data: {
        'message': message,
        'language': language,
        if (history.isNotEmpty) 'history': history,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
      },
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<String> postTranscribe({
    required String language,
    List<int>? audioBytes,
  }) async {
    if (audioBytes != null && audioBytes.isNotEmpty) {
      final form = FormData.fromMap({
        'language': language,
        'audio': MultipartFile.fromBytes(audioBytes, filename: 'audio.wav'),
      });
      final res = await _dio.post(
        '/transcribe',
        data: form,
        options: Options(contentType: 'multipart/form-data'),
      );
      final map = res.data as Map;
      return (map['text'] ?? '').toString();
    }

    // Demo fallback when no recorded audio bytes are available.
    final res = await _dio.post(
      '/transcribe',
      data: {'language': language, 'sample': true},
    );
    final map = res.data as Map;
    return (map['text'] ?? '').toString();
  }

  Future<String> createReferral({
    required String serviceId,
    required Map<String, dynamic> consentedFields,
  }) async {
    final id = int.tryParse(serviceId);
    final res = await _dio.post(
      '/referrals',
      data: {
        'service_id': id ?? serviceId,
        'consented_fields': consentedFields,
      },
    );
    final map = res.data as Map;
    return (map['reference_code'] ?? map['code'] ?? '').toString();
  }

  Future<String> getReferralStatus(String code) async {
    final res = await _dio.get('/referrals/$code/status');
    final map = res.data as Map;
    return (map['status'] ?? 'unknown').toString();
  }

  Future<String> postAlert({
    required String token,
    required double lat,
    required double lng,
    required double accuracyM,
    String? contact,
  }) async {
    final res = await _dio.post(
      '/alerts',
      data: {
        'client_token': token,
        'lat': lat,
        'lng': lng,
        'accuracy_m': accuracyM,
        if (contact != null && contact.trim().isNotEmpty)
          'contact': {'phone': contact.trim()},
      },
    );
    final map = res.data as Map;
    return (map['code'] ?? '').toString();
  }

  Future<void> postAlertLocation({
    required String code,
    required double lat,
    required double lng,
    required double accuracyM,
  }) async {
    await _dio.post(
      '/alerts/$code/location',
      data: {'lat': lat, 'lng': lng, 'accuracy_m': accuracyM},
    );
  }

  Future<void> cancelAlert(String code) async {
    await _dio.post('/alerts/$code/cancel');
  }

  Future<Map<String, dynamic>> staffLogin({
    required String username,
    required String password,
  }) async {
    final res = await _dio.post(
      '/provider/login',
      data: {'username': username, 'password': password},
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<String> providerLogin({
    required String username,
    required String password,
  }) async {
    final map = await staffLogin(username: username, password: password);
    return (map['access_token'] ?? '').toString();
  }

  Future<List<Map<String, dynamic>>> getProviderReferrals(String token) async {
    final res = await _dio.get(
      '/provider/referrals',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    final data = res.data;
    if (data is List) {
      return data.cast<Map<String, dynamic>>();
    }
    if (data is Map && data['referrals'] is List) {
      return (data['referrals'] as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  Future<String> updateProviderReferralStatus({
    required String token,
    required String id,
    required String status,
  }) async {
    final res = await _dio.patch(
      '/provider/referrals/$id/status',
      data: {'status': status},
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    final map = res.data as Map;
    return (map['status'] ?? status).toString();
  }

  Future<List<Map<String, dynamic>>> getDispatchAlerts(String token) async {
    final res = await _dio.get(
      '/dispatch/alerts',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    final data = res.data;
    if (data is List) return data.cast<Map<String, dynamic>>();
    return [];
  }

  Future<void> updateDispatchAlertStatus({
    required String token,
    required int id,
    required String status,
  }) async {
    await _dio.patch(
      '/dispatch/alerts/$id/status',
      data: {'status': status},
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  }
}
