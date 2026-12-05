import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:enatsafe/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import '../../core/security/concealment_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/shared_widgets.dart';
import '../../data/models/app_models.dart';
import '../../data/repositories/enatsafe_repository.dart';

final sosAlertProvider =
    StateNotifierProvider<SosAlertController, AlertStateModel?>((ref) {
  return SosAlertController(ref.watch(enatRepositoryProvider));
});

/// Keeps an active alert running even if the user taps Quick Exit (Phase 2b F5).
class SosAlertController extends StateNotifier<AlertStateModel?> {
  final EnatSafeRepository _repo;
  Timer? _updateTimer;

  SosAlertController(this._repo) : super(null);

  Future<void> startAlert({
    required double lat,
    required double lng,
    required double accuracyM,
  }) async {
    if (state != null) return; // Duplicate-tap protection (F6)
    final token = const Uuid().v4();
    final code = await _repo.createEmergencyAlert(
      token: token,
      lat: lat,
      lng: lng,
      accuracyM: accuracyM,
    );
    state = AlertStateModel(
      code: code,
      lat: lat,
      lng: lng,
      accuracyM: accuracyM,
      status: 'received',
      startedAt: DateTime.now(),
    );

    _updateTimer?.cancel();
    _updateTimer = Timer.periodic(const Duration(seconds: 30), (_) async {
      final current = state;
      if (current == null) return;
      if (DateTime.now().difference(current.startedAt) >=
          const Duration(minutes: 30)) {
        await cancelAlert();
        return;
      }
      try {
        final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 8),
        );
        await _repo.updateEmergencyLocation(
          code: current.code,
          lat: pos.latitude,
          lng: pos.longitude,
          accuracyM: pos.accuracy,
        );
        if (state != null) {
          state = state!.copyWith(
            lat: pos.latitude,
            lng: pos.longitude,
            accuracyM: pos.accuracy,
          );
        }
      } catch (_) {}
    });
  }

  Future<void> cancelAlert() async {
    _updateTimer?.cancel();
    _updateTimer = null;
    final code = state?.code;
    state = null; // Clear all alert state from device (F5)
    if (code != null) {
      await _repo.cancelEmergencyAlert(code);
    }
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }
}

/// Screen 4 + Phase 2b: Emergency SOS with 2s hold-to-send, confirm dialog,
/// geolocator permission handling, live 30s updates, and offline SMS fallback.
class EmergencySosScreen extends ConsumerStatefulWidget {
  const EmergencySosScreen({super.key});

  @override
  ConsumerState<EmergencySosScreen> createState() => _EmergencySosScreenState();
}

class _EmergencySosScreenState extends ConsumerState<EmergencySosScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _holdController;
  bool _permissionDenied = false;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _holdController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _onHoldCompleted();
        }
      });
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkPermission());
  }

  @override
  void dispose() {
    _holdController.dispose();
    super.dispose();
  }

  Future<void> _checkPermission() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        if (!mounted) return;
        final shouldAsk = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Location Access for SOS'),
            content: const Text(
              'EnatSafe only checks your location when you open SOS and hold Send Alert, so responders know where to find you. We never track you in the background.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Not now'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Allow'),
              ),
            ],
          ),
        );
        if (shouldAsk == true) {
          perm = await Geolocator.requestPermission();
        }
      }
      if (!mounted) return;
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        setState(() => _permissionDenied = true);
      }
    } catch (_) {
      // Fallback on platforms without geolocator (e.g. desktop/tests)
    }
  }

  Future<void> _onHoldCompleted() async {
    _holdController.reset();
    if (_isSending) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Send your location to the police?'),
        content: const Text(
          'Your current location will be shared with emergency responders. You can cancel anytime.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: EnatColors.sosButtonRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm & Send'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await _dispatchAlert();
  }

  Future<void> _dispatchAlert() async {
    setState(() => _isSending = true);
    double lat = 9.0192;
    double lng = 38.7525;
    double accuracy = 18.0;

    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      lat = pos.latitude;
      lng = pos.longitude;
      accuracy = pos.accuracy;
    } catch (_) {
      try {
        final last = await Geolocator.getLastKnownPosition();
        if (last != null) {
          lat = last.latitude;
          lng = last.longitude;
          accuracy = last.accuracy;
        }
      } catch (_) {}
    }

    // Check connectivity for offline SMS fallback (Phase 2b F4)
    final conn = await Connectivity().checkConnectivity();
    if (conn == ConnectivityResult.none) {
      if (mounted) {
        setState(() => _isSending = false);
        await _openOfflineSms(lat, lng);
      }
      return;
    }

    await ref.read(sosAlertProvider.notifier).startAlert(
          lat: lat,
          lng: lng,
          accuracyM: accuracy,
        );
    if (mounted) {
      setState(() => _isSending = false);
    }
  }

  Future<void> _openOfflineSms(double lat, double lng) async {
    final mapLink = 'https://maps.google.com/?q=$lat,$lng';
    final body = Uri.encodeComponent(
      'EMERGENCY SOS: I need immediate help. My location: $lat, $lng ($mapLink)',
    );
    final uri = Uri.parse('sms:[EMERGENCY NUMBER]?body=$body');
    await launchUrl(uri);
  }

  Future<void> _callEmergency() async {
    final uri = Uri.parse('tel:[EMERGENCY NUMBER]');
    await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final activeAlert = ref.watch(sosAlertProvider);

    return Scaffold(
      backgroundColor: EnatColors.sosBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: EnatBackButton(
                  translucent: true,
                  onPressed: () => context.pop(),
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.warning_amber_rounded,
                color: Colors.white,
                size: 68,
              ),
              const SizedBox(height: 14),
              Text(
                l10n.emergencySosTitle,
                textAlign: TextAlign.center,
                style: EnatTheme.headingStyle(
                  size: 32,
                  weight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                activeAlert != null
                    ? 'Help requested · Code: ${activeAlert.code}'
                    : l10n.emergencySosSubtitle,
                textAlign: TextAlign.center,
                style: EnatTheme.bodyStyle(
                  size: 16,
                  color: Colors.white.withOpacity(0.92),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),

              if (activeAlert != null) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Location accuracy: ±${activeAlert.accuracyM.toStringAsFixed(0)}m',
                        style: EnatTheme.bodyStyle(
                          size: 14.5,
                          color: Colors.white,
                          weight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Updating every 30s while open. Quick Exit keeps this alert active.',
                        textAlign: TextAlign.center,
                        style: EnatTheme.bodyStyle(
                          size: 13,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 16),
                      EnatPillButton(
                        label: 'Cancel Alert',
                        color: Colors.white,
                        textColor: EnatColors.sosBackground,
                        onPressed: () =>
                            ref.read(sosAlertProvider.notifier).cancelAlert(),
                      ),
                    ],
                  ),
                ),
              ] else if (_permissionDenied) ...[
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Location permission was denied. You can still call or send an SMS immediately.',
                        textAlign: TextAlign.center,
                        style: EnatTheme.bodyStyle(
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 14),
                      EnatPillButton(
                        label: 'Open Prefilled SMS',
                        color: Colors.white,
                        textColor: EnatColors.sosBackground,
                        onPressed: () => _openOfflineSms(9.0192, 38.7525),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Concentric rings + 2-second press-and-hold Send Alert button
                GestureDetector(
                  onTapDown: (_) {
                    if (!_isSending) _holdController.forward(from: 0);
                  },
                  onTapUp: (_) {
                    if (_holdController.status != AnimationStatus.completed) {
                      _holdController.reset();
                    }
                  },
                  onTapCancel: () => _holdController.reset(),
                  child: AnimatedBuilder(
                    animation: _holdController,
                    builder: (context, _) {
                      return SizedBox(
                        width: 230,
                        height: 230,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 226,
                              height: 226,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.10),
                              ),
                            ),
                            Container(
                              width: 196,
                              height: 196,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.16),
                              ),
                            ),
                            SizedBox(
                              width: 186,
                              height: 186,
                              child: CircularProgressIndicator(
                                value: _holdController.value,
                                strokeWidth: 6,
                                color: Colors.white,
                                backgroundColor: Colors.transparent,
                              ),
                            ),
                            Container(
                              width: 170,
                              height: 170,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: EnatColors.sosButtonRed,
                              ),
                              alignment: Alignment.center,
                              child: _isSending
                                  ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                  : Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          l10n.sendAlert,
                                          style: EnatTheme.headingStyle(
                                            size: 20,
                                            weight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          l10n.holdToSend,
                                          style: EnatTheme.bodyStyle(
                                            size: 11.5,
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],

              const SizedBox(height: 26),
              // Or call: [EMERGENCY NUMBER]
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.orCall,
                    style: EnatTheme.bodyStyle(
                      size: 15,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: _callEmergency,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        l10n.emergencyNumberPlaceholder,
                        style: EnatTheme.headingStyle(
                          size: 13.5,
                          weight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l10n.locationSharedNote,
                textAlign: TextAlign.center,
                style: EnatTheme.bodyStyle(
                  size: 12.5,
                  color: Colors.white.withOpacity(0.85),
                ),
              ),
              const Spacer(),
              // Bottom Quick Exit outlined white pill
              OutlinedButton(
                onPressed: () =>
                    ref.read(concealmentProvider.notifier).triggerQuickExit(),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 54),
                  side: const BorderSide(color: Colors.white, width: 1.4),
                  shape: const StadiumBorder(),
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  l10n.quickExitUpper,
                  style: EnatTheme.headingStyle(
                    size: 15.5,
                    weight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

