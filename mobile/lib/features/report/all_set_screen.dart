import 'package:flutter/material.dart';
import 'package:enatsafe/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/security/concealment_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/shared_widgets.dart';

/// Screen 8: All Set! Shows the reference code once without saving it to the phone.
class AllSetScreen extends ConsumerWidget {
  final String code;

  const AllSetScreen({super.key, required this.code});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: EnatColors.backgroundLavender,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Container(
                width: 82,
                height: 82,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: EnatColors.successGreen,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 46,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.allSetTitle,
                textAlign: TextAlign.center,
                style: EnatTheme.headingStyle(
                  size: 28,
                  weight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.allSetSubtitle,
                textAlign: TextAlign.center,
                style: EnatTheme.bodyStyle(
                  size: 15,
                  color: EnatColors.mutedText,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 28),
              EnatCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 26,
                ),
                child: Column(
                  children: [
                    Text(
                      l10n.referenceCodeLabel,
                      style: EnatTheme.bodyStyle(
                        size: 12.5,
                        weight: FontWeight.w600,
                        color: EnatColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SelectableText(
                      code,
                      style: EnatTheme.headingStyle(
                        size: 34,
                        weight: FontWeight.w700,
                        color: EnatColors.primaryPurple,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.memoriseNote,
                      textAlign: TextAlign.center,
                      style: EnatTheme.bodyStyle(
                        size: 13,
                        color: EnatColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(flex: 3),
              EnatPillButton(
                label: l10n.returnToHome,
                onPressed: () => context.go('/home'),
              ),
              const SizedBox(height: 12),
              EnatPillButton(
                label: l10n.deleteThisAndExit,
                outlined: true,
                color: EnatColors.dangerRed,
                onPressed: () =>
                    ref.read(concealmentProvider.notifier).triggerQuickExit(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

