import 'package:flutter/material.dart';
import 'package:enatsafe/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/security/concealment_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/shared_widgets.dart';

/// Screen 2: Home dashboard matching Page 3 mockup.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: EnatColors.backgroundLavender,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting header
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.greetingTitle,
                                style: EnatTheme.headingStyle(
                                  size: 28,
                                  weight: FontWeight.w700,
                                  color: EnatColors.deepPlum,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.greetingSubtitle,
                                style: EnatTheme.bodyStyle(
                                  size: 14.5,
                                  color: EnatColors.mutedText,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Semantics(
                          button: true,
                          label: 'Quick exit to calculator',
                          child: Material(
                            color: Colors.white,
                            shape: const CircleBorder(),
                            elevation: 2,
                            shadowColor: EnatColors.deepPlum.withOpacity(0.1),
                            child: InkWell(
                              onTap: () => ref
                                  .read(concealmentProvider.notifier)
                                  .triggerQuickExit(),
                              customBorder: const CircleBorder(),
                              child: const SizedBox(
                                width: 46,
                                height: 46,
                                child: Icon(
                                  Icons.notifications_none_rounded,
                                  color: EnatColors.primaryPurple,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Hero illustration panel
                    Container(
                      height: 132,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: EnatColors.softLavender,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: CustomPaint(
                        painter: _SistersHeroPainter(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Direct Emergency SOS Card (readily available on first dashboard screen)
                    InkWell(
                      onTap: () => context.push('/sos'),
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              EnatColors.sosBackground,
                              Color(0xFF9E1B32),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: EnatColors.sosBackground.withOpacity(0.28),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.18),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.warning_amber_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    Text(
                                      l10n.emergencySosTitle,
                                      style: EnatTheme.headingStyle(
                                        size: 16.5,
                                        weight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.sosBannerSubtitle,
                                      style: EnatTheme.bodyStyle(
                                        size: 12.5,
                                        color: Colors.white.withOpacity(0.85),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: EnatColors.sosButtonRed,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Text(
                                'SOS',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Need Help Now? card
                    EnatCard(
                      onTap: () => _showHelpOptions(context, l10n),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 18,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: EnatColors.primaryPurple,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.shield_outlined,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.needHelpNow,
                                  style: EnatTheme.headingStyle(
                                    size: 18,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  l10n.needHelpSubtitle,
                                  style: EnatTheme.bodyStyle(
                                    size: 13.5,
                                    color: EnatColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Core 4 Features consolidated inside a single master card
                    _CoreFeaturesCard(l10n: l10n),
                  ],
                ),
              ),
            ),

            // Floating pill bottom navigation bar
            EnatBottomNavBar(
              currentIndex: 0,
              onTap: (index) => _handleNav(context, index),
            ),
          ],
        ),
      ),
    );
  }

  void _handleNav(BuildContext context, int index) {
    switch (index) {
      case 0:
        break;
      case 1:
        context.push('/services');
        break;
      case 2:
        context.push('/learn');
        break;
      case 3:
        context.push('/more');
        break;
    }
  }

  void _showHelpOptions(BuildContext context, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.needHelpNow,
              style: EnatTheme.headingStyle(size: 20, weight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.needHelpSubtitle,
              style: EnatTheme.bodyStyle(
                size: 14,
                color: EnatColors.mutedText,
              ),
            ),
            const SizedBox(height: 18),
            EnatPillButton(
              label: l10n.emergencySosTitle,
              leadingIcon: Icons.warning_amber_rounded,
              color: EnatColors.sosButtonRed,
              onPressed: () {
                Navigator.pop(ctx);
                context.push('/sos');
              },
            ),
            const SizedBox(height: 12),
            EnatPillButton(
              label: l10n.reportGbvTitle,
              leadingIcon: Icons.assignment_outlined,
              onPressed: () {
                Navigator.pop(ctx);
                context.push('/report');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CoreFeaturesCard extends StatelessWidget {
  final AppLocalizations l10n;

  const _CoreFeaturesCard({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return EnatCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: EnatColors.iconTileBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: EnatColors.primaryPurple,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.coreFeaturesTitle,
                      style: EnatTheme.headingStyle(
                        size: 16.5,
                        weight: FontWeight.w700,
                        color: EnatColors.deepPlum,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      l10n.coreFeaturesSubtitle,
                      style: EnatTheme.bodyStyle(
                        size: 12,
                        color: EnatColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: EnatColors.borderLight),
          const SizedBox(height: 14),

          // 2x2 Feature Quadrants
          Row(
            children: [
              Expanded(
                child: _CoreFeatureItem(
                  icon: Icons.menu_book_rounded,
                  iconColor: EnatColors.primaryPurple,
                  iconBg: EnatColors.softLavender,
                  title: l10n.tileLearnTitle,
                  subtitle: l10n.rightsPrevention,
                  onTap: () => context.push('/learn'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CoreFeatureItem(
                  icon: Icons.location_on_rounded,
                  iconColor: const Color(0xFF0D9488),
                  iconBg: const Color(0xFFCCFBF1),
                  title: l10n.tileServicesTitle,
                  subtitle: l10n.clinicsShelters,
                  onTap: () => context.push('/services'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _CoreFeatureItem(
                  icon: Icons.chat_bubble_rounded,
                  iconColor: EnatColors.vibrantPurple,
                  iconBg: const Color(0xFFEDE9FE),
                  title: l10n.tileChatTitle,
                  subtitle: l10n.aiCompanion,
                  onTap: () => context.push('/chat'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CoreFeatureItem(
                  icon: Icons.verified_user_rounded,
                  iconColor: const Color(0xFFD97706),
                  iconBg: const Color(0xFFFEF3C7),
                  title: l10n.tileSafetyTipsTitle,
                  subtitle: l10n.protectionPlans,
                  onTap: () => context.push('/learn?topic=safety-tips'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CoreFeatureItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _CoreFeatureItem({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: EnatColors.backgroundLavender.withOpacity(0.55),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      icon,
                      color: iconColor,
                      size: 20,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: EnatColors.mutedText.withOpacity(0.4),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: EnatTheme.headingStyle(
                  size: 13.5,
                  weight: FontWeight.w700,
                  color: EnatColors.deepPlum,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EnatTheme.bodyStyle(
                  size: 11.5,
                  color: EnatColors.mutedText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EnatBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const EnatBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      l10n.navHome,
      l10n.navServices,
      l10n.navLearn,
      l10n.navMore,
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: EnatColors.deepPlum.withOpacity(0.08),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: List.generate(items.length, (i) {
            final selected = i == currentIndex;
            return Expanded(
              child: InkWell(
                onTap: () => onTap(i),
                borderRadius: BorderRadius.circular(30),
                child: Center(
                  child: Text(
                    items[i],
                    style: EnatTheme.bodyStyle(
                      size: 13.5,
                      weight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? EnatColors.primaryPurple
                          : EnatColors.deepPlum,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _SistersHeroPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Left sister (amber)
    _drawPerson(
      canvas,
      centerX: size.width * 0.22,
      baseY: size.height,
      shoulderRadius: 46,
      headRadius: 21,
      headY: size.height * 0.42,
      bodyColor: EnatColors.warmAmber,
      skinColor: const Color(0xFF7B4B2A),
    );
    // Center sister (vibrant purple)
    _drawPerson(
      canvas,
      centerX: size.width * 0.50,
      baseY: size.height,
      shoulderRadius: 56,
      headRadius: 24,
      headY: size.height * 0.34,
      bodyColor: EnatColors.primaryPurple,
      skinColor: const Color(0xFF9E6136),
    );
    // Right sister (deep plum + lavender headscarf)
    _drawPerson(
      canvas,
      centerX: size.width * 0.78,
      baseY: size.height,
      shoulderRadius: 48,
      headRadius: 21,
      headY: size.height * 0.40,
      bodyColor: EnatColors.deepPlum,
      skinColor: const Color(0xFF6B3E22),
      headscarfColor: const Color(0xFFCBB2F0),
    );
  }

  void _drawPerson(
    Canvas canvas, {
    required double centerX,
    required double baseY,
    required double shoulderRadius,
    required double headRadius,
    required double headY,
    required Color bodyColor,
    required Color skinColor,
    Color? headscarfColor,
  }) {
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(centerX, baseY + 6),
        width: shoulderRadius * 2,
        height: shoulderRadius * 1.9,
      ),
      3.14,
      3.14,
      true,
      Paint()..color = bodyColor,
    );

    canvas.drawCircle(
      Offset(centerX, headY),
      headRadius,
      Paint()..color = skinColor,
    );

    if (headscarfColor != null) {
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(centerX, headY - 2),
          width: headRadius * 2.15,
          height: headRadius * 2.0,
        ),
        3.0,
        3.3,
        true,
        Paint()..color = headscarfColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

