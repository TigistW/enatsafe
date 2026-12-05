import 'package:flutter/material.dart';
import 'package:enatsafe/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/security/concealment_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/shared_widgets.dart';

/// Screen 1: Welcome & Language selection matching Page 2 mockup.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currentLocale = ref.watch(concealmentProvider.select((s) => s.locale));

    return Scaffold(
      backgroundColor: EnatColors.backgroundLavender,
      body: Stack(
        children: [
          // Decorative purple hills at bottom matching mockup
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 250,
            child: CustomPaint(
              painter: _HillsPainter(),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Subtle Quick Exit on top right
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: QuickExitButton(
                      label: l10n.quickExit,
                      onPressed: () {
                        ref.read(concealmentProvider.notifier).triggerQuickExit();
                      },
                    ),
                  ),
                ),
                const Spacer(flex: 2),
                // Brand Logo (Purple & Warm Amber geometric mark)
                SizedBox(
                  width: 92,
                  height: 92,
                  child: CustomPaint(painter: _EnatLogoPainter()),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.appTitle,
                  style: EnatTheme.headingStyle(
                    size: 40,
                    weight: FontWeight.w700,
                    color: EnatColors.midPurple,
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    l10n.tagline,
                    textAlign: TextAlign.center,
                    style: EnatTheme.headingStyle(
                      size: 15,
                      weight: FontWeight.w600,
                      color: EnatColors.deepPlum,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    l10n.subtitleEthiopia,
                    textAlign: TextAlign.center,
                    style: EnatTheme.bodyStyle(
                      size: 16,
                      color: EnatColors.mutedText,
                      height: 1.45,
                    ),
                  ),
                ),
                const Spacer(flex: 4),
                // Bottom white/lavender action area
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
                  child: Column(
                    children: [
                      EnatPillButton(
                        label: l10n.getStarted,
                        trailingIcon: Icons.arrow_forward_rounded,
                        onPressed: () => context.go('/home'),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          EnatChip(
                            label: l10n.langAmharic,
                            selected: currentLocale.languageCode == 'am',
                            onTap: () => ref
                                .read(concealmentProvider.notifier)
                                .setLocale(const Locale('am')),
                          ),
                          EnatChip(
                            label: l10n.langOromo,
                            selected: currentLocale.languageCode == 'om',
                            onTap: () => ref
                                .read(concealmentProvider.notifier)
                                .setLocale(const Locale('om')),
                          ),
                          EnatChip(
                            label: l10n.langTigrinya,
                            selected: currentLocale.languageCode == 'ti',
                            onTap: () => ref
                                .read(concealmentProvider.notifier)
                                .setLocale(const Locale('ti')),
                          ),
                          EnatChip(
                            label: l10n.langEnglish,
                            selected: currentLocale.languageCode == 'en',
                            onTap: () => ref
                                .read(concealmentProvider.notifier)
                                .setLocale(const Locale('en')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EnatLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final amberPaint = Paint()..color = EnatColors.warmAmber;
    final purplePaint = Paint()..color = EnatColors.primaryPurple;
    final whitePaint = Paint()..color = Colors.white;

    // Warm amber sun circle behind upper right
    canvas.drawCircle(
      Offset(size.width * 0.68, size.height * 0.34),
      size.width * 0.23,
      amberPaint,
    );

    // Purple protective teardrop/hood shape
    final path = Path()
      ..moveTo(size.width * 0.16, size.height * 0.84)
      ..lineTo(size.width * 0.16, size.height * 0.50)
      ..quadraticBezierTo(
        size.width * 0.16,
        size.height * 0.14,
        size.width * 0.50,
        size.height * 0.16,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.18,
        size.width * 0.76,
        size.height * 0.48,
      )
      ..quadraticBezierTo(
        size.width * 0.74,
        size.height * 0.68,
        size.width * 0.56,
        size.height * 0.74,
      )
      ..lineTo(size.width * 0.64, size.height * 0.84)
      ..close();
    canvas.drawPath(path, purplePaint);

    // Inner white circle + stylized eye/headband
    final center = Offset(size.width * 0.45, size.height * 0.48);
    canvas.drawCircle(center, size.width * 0.14, whitePaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: size.width * 0.11),
      3.14,
      3.14,
      true,
      Paint()..color = EnatColors.deepPlum,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HillsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Back light lavender wave
    final backWave = Path()
      ..moveTo(0, size.height * 0.25)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.10,
        size.width * 0.55,
        size.height * 0.28,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height * 0.42,
        size.width,
        size.height * 0.22,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(backWave, Paint()..color = EnatColors.waveLight);

    // Front vibrant purple wave
    final frontWave = Path()
      ..moveTo(0, size.height * 0.42)
      ..quadraticBezierTo(
        size.width * 0.30,
        size.height * 0.28,
        size.width * 0.62,
        size.height * 0.44,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.54,
        size.width,
        size.height * 0.38,
      )
      ..lineTo(size.width, size.height * 0.56)
      ..lineTo(0, size.height * 0.56)
      ..close();
    canvas.drawPath(frontWave, Paint()..color = EnatColors.primaryPurple);

    // White bottom base behind buttons
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.55, size.width, size.height * 0.45),
      Paint()..color = Colors.white,
    );

    // Minimal geometric accents matching mockup
    final accentPaint = Paint()..color = EnatColors.deepPlum;
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.155, size.height * 0.18, 6, 44),
      accentPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.155 + 3, size.height * 0.17),
      6,
      accentPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.64, size.height * 0.25, 30, 26),
      accentPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

