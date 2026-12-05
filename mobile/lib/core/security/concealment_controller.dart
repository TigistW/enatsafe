import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../storage/encrypted_db.dart';
import 'pin_service.dart';

class ConcealmentState {
  final bool isUnlocked;
  final bool isDuressMode;
  final Locale locale;
  final int exitNonce; // Increments on quick exit to force calculator reset.

  const ConcealmentState({
    this.isUnlocked = false,
    this.isDuressMode = false,
    this.locale = const Locale('en'),
    this.exitNonce = 0,
  });

  ConcealmentState copyWith({
    bool? isUnlocked,
    bool? isDuressMode,
    Locale? locale,
    int? exitNonce,
  }) {
    return ConcealmentState(
      isUnlocked: isUnlocked ?? this.isUnlocked,
      isDuressMode: isDuressMode ?? this.isDuressMode,
      locale: locale ?? this.locale,
      exitNonce: exitNonce ?? this.exitNonce,
    );
  }
}

final pinServiceProvider = Provider<PinService>((ref) => PinService());

final encryptedDbProvider =
    Provider<EncryptedDatabase>((ref) => EncryptedDatabase());

final concealmentProvider =
    StateNotifierProvider<ConcealmentController, ConcealmentState>((ref) {
  return ConcealmentController(
    pinService: ref.watch(pinServiceProvider),
    db: ref.watch(encryptedDbProvider),
  );
});

class ConcealmentController extends StateNotifier<ConcealmentState> {
  static const Duration idleTimeout = Duration(minutes: 1);
  static const double _shakeThreshold = 23.0;

  final PinService _pinService;
  final EncryptedDatabase _db;

  Timer? _idleTimer;
  StreamSubscription<AccelerometerEvent>? _accelSub;
  DateTime _lastActivity = DateTime.now();
  DateTime _lastShake = DateTime.fromMillisecondsSinceEpoch(0);
  VoidCallback? onQuickExitNavigate;

  ConcealmentController({
    required PinService pinService,
    required EncryptedDatabase db,
    bool enableSensors = true,
  })  : _pinService = pinService,
        _db = db,
        super(const ConcealmentState()) {
    if (enableSensors && !kIsWeb) {
      _startShakeListener();
    }
    _startIdleWatcher();
  }

  void recordActivity() {
    _lastActivity = DateTime.now();
  }

  void setLocale(Locale locale) {
    recordActivity();
    state = state.copyWith(locale: locale);
  }

  Future<PinMatch> submitCalculatorPin(String expressionOrNumber) async {
    final match = await _pinService.verifyPin(expressionOrNumber);
    if (match == PinMatch.real) {
      _lastActivity = DateTime.now();
      state = state.copyWith(isUnlocked: true, isDuressMode: false);
    } else if (match == PinMatch.duress) {
      state = state.copyWith(isUnlocked: false, isDuressMode: true);
    }
    return match;
  }

  void triggerQuickExit() {
    state = state.copyWith(
      isUnlocked: false,
      isDuressMode: false,
      exitNonce: state.exitNonce + 1,
    );
    onQuickExitNavigate?.call();
  }

  Future<void> deleteEverything() async {
    await _db.deleteEverything();
    await _pinService.wipeAll();
    triggerQuickExit();
  }

  void _startIdleWatcher() {
    _idleTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (state.isUnlocked &&
          DateTime.now().difference(_lastActivity) >= idleTimeout) {
        triggerQuickExit();
      }
    });
  }

  void _startShakeListener() {
    try {
      _accelSub = accelerometerEventStream().listen(
        (event) {
          if (!state.isUnlocked) return;
          final magnitude =
              sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
          final now = DateTime.now();
          if (magnitude > _shakeThreshold &&
              now.difference(_lastShake) > const Duration(seconds: 2)) {
            _lastShake = now;
            triggerQuickExit();
          }
        },
        onError: (_) {},
      );
    } catch (_) {
      // Ignore on platforms without accelerometer.
    }
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    _accelSub?.cancel();
    super.dispose();
  }
}

