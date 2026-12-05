import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/security/concealment_controller.dart';
import '../../core/storage/encrypted_db.dart';
import '../api/enatsafe_api_client.dart';
import '../models/app_models.dart';
import 'mock_data_store.dart';

final apiClientProvider = Provider<EnatSafeApiClient>((ref) {
  return EnatSafeApiClient();
});

final enatRepositoryProvider = Provider<EnatSafeRepository>((ref) {
  return EnatSafeRepository(
    api: ref.watch(apiClientProvider),
    db: ref.watch(encryptedDbProvider),
  );
});

class EnatSafeRepository {
  final EnatSafeApiClient _api;
  final EncryptedDatabase _db;

  // In-memory demo store for end-to-end referral & provider demo when backend is offline.
  final Map<String, String> _localReferralStatuses = {
    'K7M-4XQ': 'sent',
    'P9R-2TL': 'seen',
    'N4W-8VB': 'appointment_offered',
  };
  final List<ProviderReferralItem> _localProviderReferrals =
      List.of(MockDataStore.initialProviderReferrals);
  final List<DispatchAlertItem> _localDispatchAlerts =
      List.of(MockDataStore.initialDispatchAlerts);

  EnatSafeRepository({
    required EnatSafeApiClient api,
    required EncryptedDatabase db,
  })  : _api = api,
        _db = db;

  Future<List<SupportServiceModel>> fetchServices({
    ServiceType? type,
    double? lat,
    double? lng,
  }) async {
    try {
      final raw = await _api.getServices(
        type: type?.apiValue,
        lat: lat,
        lng: lng,
      );
      if (raw.isNotEmpty) {
        await _db.cacheServices(raw);
        return raw.map(SupportServiceModel.fromJson).toList();
      }
    } catch (_) {
      // Offline or backend not running: fall back to SQLCipher cache, then built-in fictional list.
    }

    final cached = await _db.getCachedServices();
    final source = cached.isNotEmpty
        ? cached.map(SupportServiceModel.fromJson).toList()
        : MockDataStore.fictionalServices;

    if (type == null) return source;
    return source.where((s) => s.type == type).toList();
  }

  Future<ChatApiResponse> sendChatMessage({
    required String message,
    required String language,
    List<Map<String, String>> history = const [],
    double? lat,
    double? lng,
  }) async {
    try {
      final raw = await _api.postChat(
        message: message,
        language: language,
        history: history,
        lat: lat,
        lng: lng,
      );
      return ChatApiResponse.fromJson(raw);
    } catch (_) {
      return _cannedOfflineGuidance(message);
    }
  }

  Future<String> transcribeVoice({
    required String language,
    List<int>? audioBytes,
  }) async {
    try {
      final text = await _api.postTranscribe(language: language, audioBytes: audioBytes);
      if (text.isNotEmpty) return text;
    } catch (_) {
      // Offline fallback
    }
    return language == 'am'
        ? 'ቤት ውስጥ ደህንነት አይሰማኝም...'
        : 'I am feeling unsafe at home and need support.';
  }

  Future<String> submitReferral({
    required String serviceId,
    required Map<String, dynamic> consentedFields,
  }) async {
    try {
      final code = await _api.createReferral(
        serviceId: serviceId,
        consentedFields: consentedFields,
      );
      if (code.isNotEmpty) return code;
    } catch (_) {
      // Offline/demo fallback
    }

    final code = _generateCode();
    _localReferralStatuses[code] = 'sent';
    _localProviderReferrals.insert(
      0,
      ProviderReferralItem(
        id: 'ref-${_localProviderReferrals.length + 101}',
        codeHashPreview: code,
        status: 'sent',
        createdAt: DateTime.now(),
        consentedFields: Map<String, dynamic>.from(consentedFields),
      ),
    );
    return code;
  }

  Future<String> checkReferralStatus(String code) async {
    final normalized = code.trim().toUpperCase();
    try {
      return await _api.getReferralStatus(normalized);
    } catch (_) {
      return _localReferralStatuses[normalized] ?? 'not_found';
    }
  }

  Future<String> createEmergencyAlert({
    required String token,
    required double lat,
    required double lng,
    required double accuracyM,
    String? contact,
  }) async {
    try {
      final code = await _api.postAlert(
        token: token,
        lat: lat,
        lng: lng,
        accuracyM: accuracyM,
        contact: contact,
      );
      if (code.isNotEmpty) return code;
    } catch (_) {
      // Demo fallback
    }
    return 'SOS-${_randomChars(4)}';
  }

  Future<void> updateEmergencyLocation({
    required String code,
    required double lat,
    required double lng,
    required double accuracyM,
  }) async {
    try {
      await _api.postAlertLocation(
        code: code,
        lat: lat,
        lng: lng,
        accuracyM: accuracyM,
      );
    } catch (_) {
      // Offline: ignore silently
    }
  }

  Future<void> cancelEmergencyAlert(String code) async {
    try {
      await _api.cancelAlert(code);
    } catch (_) {
      // Offline: ignore silently
    }
  }

  // Provider web endpoints
  Future<String?> providerLogin({
    required String username,
    required String password,
  }) async {
    final session = await loginStaff(username: username, password: password);
    return session?.token;
  }

  Future<StaffAuthSession?> loginStaff({
    required String username,
    required String password,
  }) async {
    try {
      final map = await _api.staffLogin(
        username: username,
        password: password,
      );
      final token = (map['access_token'] ?? '').toString();
      if (token.isNotEmpty) {
        return StaffAuthSession(
          token: token,
          username: username,
          role: (map['role'] ?? 'provider').toString(),
          serviceId: (map['service_id'] as num?)?.toInt(),
        );
      }
    } catch (_) {
      // Demo fallback
    }
    if (username.trim().isNotEmpty && password.trim().isNotEmpty) {
      String role = 'provider';
      final lower = username.toLowerCase();
      if (lower.contains('dispatch')) {
        role = 'dispatcher';
      } else if (lower.contains('admin')) {
        role = 'admin';
      }
      return StaffAuthSession(
        token: 'demo-staff-jwt-$username',
        username: username,
        role: role,
        serviceId: 1,
      );
    }
    return null;
  }

  Future<List<ProviderReferralItem>> fetchProviderReferrals(
      String token) async {
    try {
      final raw = await _api.getProviderReferrals(token);
      if (raw.isNotEmpty) {
        return raw.map(ProviderReferralItem.fromJson).toList();
      }
    } catch (_) {
      // Demo fallback
    }
    return List.of(_localProviderReferrals);
  }

  Future<void> updateProviderReferralStatus({
    required String token,
    required String id,
    required String status,
  }) async {
    try {
      await _api.updateProviderReferralStatus(
        token: token,
        id: id,
        status: status,
      );
    } catch (_) {
      // Demo fallback
    }
    final idx = _localProviderReferrals.indexWhere((r) => r.id == id);
    if (idx != -1) {
      final item = _localProviderReferrals[idx];
      _localProviderReferrals[idx] = item.copyWith(status: status);
      _localReferralStatuses[item.codeHashPreview] = status;
    }
  }

  Future<List<DispatchAlertItem>> fetchDispatchAlerts(String token) async {
    try {
      final raw = await _api.getDispatchAlerts(token);
      if (raw.isNotEmpty) {
        return raw.map(DispatchAlertItem.fromJson).toList();
      }
    } catch (_) {
      // Demo fallback
    }
    return List.of(_localDispatchAlerts);
  }

  Future<void> updateDispatchAlertStatus({
    required String token,
    required int id,
    required String status,
  }) async {
    try {
      await _api.updateDispatchAlertStatus(
        token: token,
        id: id,
        status: status,
      );
    } catch (_) {
      // Demo fallback
    }
    final idx = _localDispatchAlerts.indexWhere((a) => a.id == id);
    if (idx != -1) {
      final item = _localDispatchAlerts[idx];
      _localDispatchAlerts[idx] = item.copyWith(
        status: status,
        updatedAt: DateTime.now(),
      );
    }
  }

  ChatApiResponse _cannedOfflineGuidance(String message) {
    final lower = message.toLowerCase();
    final isDanger = lower.contains('unsafe') ||
        lower.contains('danger') ||
        lower.contains('hit') ||
        lower.contains('hurt') ||
        lower.contains('አደጋ') ||
        lower.contains('ፈራሁ');

    if (isDanger) {
      return const ChatApiResponse(
        answer:
            'I am so sorry you are going through this. You deserve support and safety. Here are your options:',
        suggestedServiceTypes: [
          ServiceType.health,
          ServiceType.legal,
          ServiceType.counseling,
        ],
        dangerFlag: true,
      );
    }

    if (lower.contains('clinic') ||
        lower.contains('medical') ||
        lower.contains('doctor') ||
        lower.contains('health')) {
      return const ChatApiResponse(
        answer:
            'You can visit a nearby health centre for confidential medical care and documentation. Everything is shared only with your consent.',
        suggestedServiceTypes: [ServiceType.health],
        dangerFlag: false,
      );
    }

    if (lower.contains('legal') ||
        lower.contains('police') ||
        lower.contains('report') ||
        lower.contains('rights')) {
      return const ChatApiResponse(
        answer:
            'You have the right to free legal aid and safe reporting. You can choose an anonymous referral or contact a legal aid desk below.',
        suggestedServiceTypes: [ServiceType.legal, ServiceType.shelter],
        dangerFlag: false,
      );
    }

    return const ChatApiResponse(
      answer:
          "I'm not sure, here are services that can help. You can explore nearby healthcare, legal aid, counseling, or safe shelter.",
      suggestedServiceTypes: [
        ServiceType.health,
        ServiceType.legal,
        ServiceType.counseling,
      ],
      dangerFlag: false,
    );
  }

  String _generateCode() => '${_randomChars(3)}-${_randomChars(3)}';

  String _randomChars(int len) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rng = Random.secure();
    return List.generate(len, (_) => chars[rng.nextInt(chars.length)]).join();
  }
}
