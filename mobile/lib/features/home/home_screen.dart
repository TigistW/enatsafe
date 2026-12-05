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
                    const SizedBox(height: 18),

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

                    // 2x2 Action Grid
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 1.05,
                      children: [
                        _HomeTile(
                          icon: Icons.menu_book_outlined,
                          title: l10n.tileLearnTitle,
                          onTap: () => context.push('/learn'),
                        ),
                        _HomeTile(
                          icon: Icons.location_on_outlined,
                          title: l10n.tileServicesTitle,
                          onTap: () => context.push('/services'),
                        ),
                        _HomeTile(
                          icon: Icons.chat_bubble_outline_rounded,
                          title: l10n.tileChatTitle,
                          onTap: () => context.push('/chat'),
                        ),
                        _HomeTile(
                          icon: Icons.verified_user_outlined,
                          title: l10n.tileSafetyTipsTitle,
                          onTap: () => context.push('/learn?topic=safety-tips'),
                        ),
                      ],
                    ),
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

class _HomeTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _HomeTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return EnatCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: EnatColors.iconTileBg,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: EnatColors.primaryPurple,
              size: 22,
            ),
          ),
          const Spacer(),
          Text(
            title,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: EnatTheme.headingStyle(
              size: 14.5,
              weight: FontWeight.w600,
              height: 1.25,
            ),
          ),
        ],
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

