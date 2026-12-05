import 'package:flutter/material.dart';
import 'package:enatsafe/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/security/concealment_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/shared_widgets.dart';
import '../../data/repositories/enatsafe_repository.dart';

/// More screen: Check referral status by code, PIN settings, language,
/// Provider Web Demo link, and Delete Everything wipe action.
class MoreScreen extends ConsumerStatefulWidget {
  const MoreScreen({super.key});

  @override
  ConsumerState<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends ConsumerState<MoreScreen> {
  final _codeController = TextEditingController();
  String? _statusResult;
  bool _checking = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _checkStatus() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) return;
    setState(() => _checking = true);
    final status =
        await ref.read(enatRepositoryProvider).checkReferralStatus(code);
    if (!mounted) return;
    setState(() {
      _checking = false;
      _statusResult = status;
    });
  }

  Future<void> _confirmDeleteAll(AppLocalizations l10n) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteConfirmTitle),
        content: Text(l10n.deleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancelButton),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: EnatColors.dangerRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.deleteEverythingTitle),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(concealmentProvider.notifier).deleteEverything();
    }
  }

  Future<void> _openPinDialog(AppLocalizations l10n) async {
    final realCtrl = TextEditingController();
    final duressCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.updatePinsDialogTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.pinDefaultsHint,
              style: const TextStyle(fontSize: 12.5, color: EnatColors.mutedText),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: realCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.newRealPinLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: duressCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.newDuressPinLabel,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancelButton),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref.read(pinServiceProvider).updatePins(
                    newRealPin: realCtrl.text.trim(),
                    newDuressPin: duressCtrl.text.trim(),
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(l10n.saveButton),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(concealmentProvider.select((s) => s.locale));

    return Scaffold(
      backgroundColor: EnatColors.backgroundLavender,
      body: SafeArea(
        child: Column(
          children: [
            EnatPrivateHeader(
              title: l10n.navMore,
              quickExitLabel: l10n.quickExit,
              onBack: () => context.pop(),
              onQuickExit: () =>
                  ref.read(concealmentProvider.notifier).triggerQuickExit(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  // Check My Referral Status
                  EnatCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.checkReferralStatusTitle,
                          style: EnatTheme.headingStyle(
                            size: 16.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.checkReferralStatusSubtitle,
                          style: EnatTheme.bodyStyle(
                            size: 13,
                            color: EnatColors.mutedText,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _codeController,
                                textCapitalization:
                                    TextCapitalization.characters,
                                decoration: InputDecoration(
                                  hintText: 'K7M-4XQ',
                                  filled: true,
                                  fillColor: EnatColors.backgroundLavender,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            EnatPillButton(
                              label: _checking ? '...' : l10n.checkButton,
                              expand: false,
                              height: 48,
                              onPressed: _checking ? null : _checkStatus,
                            ),
                          ],
                        ),
                        if (_statusResult != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: EnatColors.softLavender,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${l10n.statusLabel} ${_statusResult!.replaceAll('_', ' ').toUpperCase()}',
                              style: EnatTheme.headingStyle(
                                size: 14,
                                weight: FontWeight.w700,
                                color: EnatColors.primaryPurple,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Language Switcher
                  EnatCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.selectLanguageTitle,
                          style: EnatTheme.headingStyle(
                            size: 16.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            EnatChip(
                              label: l10n.langEnglish,
                              selected: locale.languageCode == 'en',
                              onTap: () => ref
                                  .read(concealmentProvider.notifier)
                                  .setLocale(const Locale('en')),
                            ),
                            EnatChip(
                              label: l10n.langAmharic,
                              selected: locale.languageCode == 'am',
                              onTap: () => ref
                                  .read(concealmentProvider.notifier)
                                  .setLocale(const Locale('am')),
                            ),
                            EnatChip(
                              label: l10n.langOromo,
                              selected: locale.languageCode == 'om',
                              onTap: () => ref
                                  .read(concealmentProvider.notifier)
                                  .setLocale(const Locale('om')),
                            ),
                            EnatChip(
                              label: l10n.langTigrinya,
                              selected: locale.languageCode == 'ti',
                              onTap: () => ref
                                  .read(concealmentProvider.notifier)
                                  .setLocale(const Locale('ti')),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Security & Provider Demo
                  EnatCard(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(
                            Icons.lock_outline_rounded,
                            color: EnatColors.primaryPurple,
                          ),
                          title: Text(l10n.changePinsTitle),
                          subtitle: Text(l10n.changePinsSubtitle),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _openPinDialog(l10n),
                        ),
                        const Divider(height: 1, color: EnatColors.borderLight),
                        ListTile(
                          leading: const Icon(
                            Icons.medical_services_outlined,
                            color: EnatColors.primaryPurple,
                          ),
                          title: Text(l10n.providerPortalTitle),
                          subtitle: Text(l10n.providerPortalSubtitle),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.push('/provider'),
                        ),
                        const Divider(height: 1, color: EnatColors.borderLight),
                        ListTile(
                          leading: const Icon(
                            Icons.local_police_outlined,
                            color: EnatColors.primaryPurple,
                          ),
                          title: Text(l10n.dispatcherTitle),
                          subtitle: Text(l10n.dispatcherSubtitle),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.push('/dispatch'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Delete Everything
                  EnatPillButton(
                    label: l10n.deleteEverythingTitle,
                    outlined: true,
                    color: EnatColors.dangerRed,
                    leadingIcon: Icons.delete_forever_outlined,
                    onPressed: () => _confirmDeleteAll(l10n),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

