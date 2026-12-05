import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum PinMatch { real, duress, none }

/// Abstraction over key-value secure storage so tests can inject an in-memory store.
abstract class SecureKeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> deleteAll();
}

class FlutterSecureKeyValueStore implements SecureKeyValueStore {
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> deleteAll() => _storage.deleteAll();
}

/// Manages hashed real PIN and duress PIN in secure storage.
/// Never logs PINs or writes them to unencrypted storage.
class PinService {
  static const _saltKey = 'enatsafe_pin_salt';
  static const _realHashKey = 'enatsafe_real_pin_hash';
  static const _duressHashKey = 'enatsafe_duress_pin_hash';

  static const String defaultDemoRealPin = '1999';
  static const String defaultDemoDuressPin = '0000';

  final SecureKeyValueStore _store;

  PinService({SecureKeyValueStore? store})
      : _store = store ?? FlutterSecureKeyValueStore();

  Future<void> ensureInitialized() async {
    var salt = await _store.read(_saltKey);
    if (salt == null) {
      salt = _generateRandomHex(16);
      await _store.write(_saltKey, salt);
    }
    final realHash = await _store.read(_realHashKey);
    if (realHash == null) {
      await _store.write(_realHashKey, _hashPin(defaultDemoRealPin, salt));
    }
    final duressHash = await _store.read(_duressHashKey);
    if (duressHash == null) {
      await _store.write(_duressHashKey, _hashPin(defaultDemoDuressPin, salt));
    }
  }

  Future<PinMatch> verifyPin(String candidate) async {
    final cleaned = candidate.trim();
    if (cleaned.isEmpty) return PinMatch.none;
    await ensureInitialized();
    final salt = await _store.read(_saltKey) ?? '';
    final candidateHash = _hashPin(cleaned, salt);

    final realHash = await _store.read(_realHashKey);
    if (realHash != null && _constantTimeEquals(candidateHash, realHash)) {
      return PinMatch.real;
    }

    final duressHash = await _store.read(_duressHashKey);
    if (duressHash != null && _constantTimeEquals(candidateHash, duressHash)) {
      return PinMatch.duress;
    }

    return PinMatch.none;
  }

  Future<void> updatePins({String? newRealPin, String? newDuressPin}) async {
    await ensureInitialized();
    final salt = await _store.read(_saltKey) ?? _generateRandomHex(16);
    if (newRealPin != null && newRealPin.isNotEmpty) {
      await _store.write(_realHashKey, _hashPin(newRealPin, salt));
    }
    if (newDuressPin != null && newDuressPin.isNotEmpty) {
      await _store.write(_duressHashKey, _hashPin(newDuressPin, salt));
    }
  }

  Future<void> wipeAll() async {
    await _store.deleteAll();
  }

  String _hashPin(String pin, String salt) {
    final bytes = utf8.encode('$salt:$pin');
    return sha256.convert(bytes).toString();
  }

  String _generateRandomHex(int byteLength) {
    final rng = Random.secure();
    final bytes = List<int>.generate(byteLength, (_) => rng.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}

