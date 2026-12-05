import 'package:flutter/material.dart';
import 'package:enatsafe/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/security/concealment_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/shared_widgets.dart';
import '../../data/repositories/enatsafe_repository.dart';

/// Screen 6: Report GBV 3-step form with per-field consent toggles
/// (nothing ticked by default) and review step.
class ReportGbvScreen extends ConsumerStatefulWidget {
  final String? serviceId;

  const ReportGbvScreen({super.key, this.serviceId});

  @override
  ConsumerState<ReportGbvScreen> createState() => _ReportGbvScreenState();
}

class _ReportGbvScreenState extends ConsumerState<ReportGbvScreen> {
  int _step = 0; // 0: About You, 1: Situation, 2: Review

  // Step 1: About You (nothing ticked by default)
  final _nicknameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _areaController = TextEditingController();
  bool _consentNickname = false;
  bool _consentPhone = false;
  bool _consentArea = false;

  // Step 2: Situation (nothing ticked by default)
  final _storyController = TextEditingController();
  bool _consentStory = false;
  bool _needMedical = false;
  bool _needLegal = false;
  bool _needCounseling = false;
  bool _needShelter = false;

  bool _isSubmitting = false;
  bool _isListening = false;

  @override
  void dispose() {
    _nicknameController.dispose();
    _phoneController.dispose();
    _areaController.dispose();
    _storyController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _buildConsentedPayload() {
    final map = <String, dynamic>{};
    if (_consentNickname && _nicknameController.text.trim().isNotEmpty) {
      map['nickname'] = _nicknameController.text.trim();
    }
    if (_consentPhone && _phoneController.text.trim().isNotEmpty) {
      map['phone'] = _phoneController.text.trim();
    }
    if (_consentArea && _areaController.text.trim().isNotEmpty) {
      map['area'] = _areaController.text.trim();
    }
    if (_consentStory && _storyController.text.trim().isNotEmpty) {
      map['notes'] = _storyController.text.trim();
    }
    final needs = <String>[
      if (_needMedical) 'Medical Care',
      if (_needLegal) 'Legal Support',
      if (_needCounseling) 'Counseling',
      if (_needShelter) 'Safe Shelter',
    ];
    if (needs.isNotEmpty) {
      map['support_needs'] = needs;
    }
    return map;
  }

  Future<void> _onSpeakTap() async {
    if (_isListening) return;
    setState(() => _isListening = true);
    final lang = ref.read(concealmentProvider).locale.languageCode;
    final text =
        await ref.read(enatRepositoryProvider).transcribeVoice(language: lang);
    if (!mounted) return;
    setState(() {
      _isListening = false;
      _storyController.text = text;
    });
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    final code = await ref.read(enatRepositoryProvider).submitReferral(
          serviceId: widget.serviceId ?? 'svc-health-01',
          consentedFields: _buildConsentedPayload(),
        );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    context.go('/all-set?code=$code');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: EnatColors.backgroundLavender,
      body: SafeArea(
        child: Column(
          children: [
            EnatPrivateHeader(
              title: l10n.reportGbvTitle,
              quickExitLabel: l10n.quickExit,
              onBack: () {
                if (_step > 0) {
                  setState(() => _step -= 1);
                } else {
                  context.pop();
                }
              },
              onQuickExit: () =>
                  ref.read(concealmentProvider.notifier).triggerQuickExit(),
            ),

            // Stepper indicator: 1 About You — 2 Situation — 3 Review
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
              child: Row(
                children: [
                  _StepPill(
                    number: '1',
                    label: l10n.stepAboutYou,
                    active: _step == 0,
                    done: _step > 0,
                  ),
                  const Expanded(
                    child: Divider(
                      color: EnatColors.borderLight,
                      thickness: 1.5,
                      indent: 6,
                      endIndent: 6,
                    ),
                  ),
                  _StepPill(
                    number: '2',
                    label: l10n.stepSituation,
                    active: _step == 1,
                    done: _step > 1,
                  ),
                  const Expanded(
                    child: Divider(
                      color: EnatColors.borderLight,
                      thickness: 1.5,
                      indent: 6,
                      endIndent: 6,
                    ),
                  ),
                  _StepPill(
                    number: '3',
                    label: l10n.stepReview,
                    active: _step == 2,
                    done: false,
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                child: _buildStepBody(l10n),
              ),
            ),

            // Bottom notice & primary button
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
              child: Column(
                children: [
                  Text(
                    l10n.consentNotice,
                    textAlign: TextAlign.center,
                    style: EnatTheme.bodyStyle(
                      size: 12.5,
                      color: EnatColors.mutedText,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  EnatPillButton(
                    label: _step < 2 ? l10n.continueButton : l10n.submitReferral,
                    trailingIcon:
                        _step < 2 ? Icons.arrow_forward_rounded : null,
                    onPressed: _isSubmitting
                        ? null
                        : () {
                            if (_step < 2) {
                              setState(() => _step += 1);
                            } else {
                              _submit();
                            }
                          },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepBody(AppLocalizations l10n) {
    if (_step == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Optional details (you control every field)',
            style: EnatTheme.headingStyle(size: 16.5, weight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          _ConsentFieldCard(
            label: 'Nickname',
            hint: 'e.g. Selam (optional)',
            controller: _nicknameController,
            consented: _consentNickname,
            onConsentChanged: (v) => setState(() => _consentNickname = v),
          ),
          const SizedBox(height: 12),
          _ConsentFieldCard(
            label: 'Safe phone number',
            hint: '+2519... (optional)',
            controller: _phoneController,
            consented: _consentPhone,
            keyboardType: TextInputType.phone,
            onConsentChanged: (v) => setState(() => _consentPhone = v),
          ),
          const SizedBox(height: 12),
          _ConsentFieldCard(
            label: 'Sub-city or area',
            hint: 'e.g. Bole, Kirkos (optional)',
            controller: _areaController,
            consented: _consentArea,
            onConsentChanged: (v) => setState(() => _consentArea = v),
          ),
        ],
      );
    }

    if (_step == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: '${l10n.tellUsWhatHappened} ',
              style: EnatTheme.headingStyle(size: 17, weight: FontWeight.w700),
              children: [
                TextSpan(
                  text: l10n.optionalLabel,
                  style: EnatTheme.bodyStyle(
                    size: 15,
                    color: EnatColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          EnatCard(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              children: [
                TextField(
                  controller: _storyController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: l10n.describeOwnWords,
                    hintStyle: EnatTheme.bodyStyle(
                      size: 14.5,
                      color: EnatColors.mutedText,
                    ),
                    border: InputBorder.none,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: _consentStory,
                          activeColor: EnatColors.primaryPurple,
                          onChanged: (v) =>
                              setState(() => _consentStory = v ?? false),
                        ),
                        Text(
                          'Share this note',
                          style: EnatTheme.bodyStyle(size: 13),
                        ),
                      ],
                    ),
                    OutlinedButton(
                      onPressed: _onSpeakTap,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(88, 44),
                        side: const BorderSide(color: EnatColors.primaryPurple),
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        _isListening ? 'Listening...' : l10n.speakButton,
                        style: EnatTheme.bodyStyle(
                          size: 13.5,
                          weight: FontWeight.w600,
                          color: EnatColors.primaryPurple,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.chooseSupportNeed,
            style: EnatTheme.headingStyle(size: 17, weight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          EnatCard(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Column(
              children: [
                _SupportCheckboxTile(
                  label: l10n.supportMedical,
                  value: _needMedical,
                  onChanged: (v) => setState(() => _needMedical = v),
                ),
                const Divider(height: 1, color: EnatColors.borderLight),
                _SupportCheckboxTile(
                  label: l10n.supportLegal,
                  value: _needLegal,
                  onChanged: (v) => setState(() => _needLegal = v),
                ),
                const Divider(height: 1, color: EnatColors.borderLight),
                _SupportCheckboxTile(
                  label: l10n.supportCounseling,
                  value: _needCounseling,
                  onChanged: (v) => setState(() => _needCounseling = v),
                ),
                const Divider(height: 1, color: EnatColors.borderLight),
                _SupportCheckboxTile(
                  label: l10n.supportShelter,
                  value: _needShelter,
                  onChanged: (v) => setState(() => _needShelter = v),
                ),
              ],
            ),
          ),
        ],
      );
    }

    // Step 3: Review
    final payload = _buildConsentedPayload();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Review what will be sent',
          style: EnatTheme.headingStyle(size: 17, weight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        EnatCard(
          child: payload.isEmpty
              ? Text(
                  'No personal details selected. Only an anonymous referral code will be generated for your selected service.',
                  style: EnatTheme.bodyStyle(
                    size: 14.5,
                    color: EnatColors.mutedText,
                    height: 1.45,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: payload.entries.map((e) {
                    final valText = e.value is List
                        ? (e.value as List).join(', ')
                        : e.value.toString();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            color: EnatColors.primaryPurple,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${e.key}: $valText',
                              style: EnatTheme.bodyStyle(
                                size: 14.5,
                                weight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }
}

class _StepPill extends StatelessWidget {
  final String number;
  final String label;
  final bool active;
  final bool done;

  const _StepPill({
    required this.number,
    required this.label,
    required this.active,
    required this.done,
  });

  @override
  Widget build(BuildContext context) {
    final filled = active || done;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? EnatColors.primaryPurple : Colors.white,
            border: Border.all(
              color: filled ? EnatColors.primaryPurple : EnatColors.borderLight,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: EnatTheme.bodyStyle(
              size: 13,
              weight: FontWeight.w700,
              color: filled ? Colors.white : EnatColors.deepPlum,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: EnatTheme.bodyStyle(
            size: 12.5,
            weight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? EnatColors.deepPlum : EnatColors.mutedText,
          ),
        ),
      ],
    );
  }
}

class _ConsentFieldCard extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool consented;
  final ValueChanged<bool> onConsentChanged;
  final TextInputType? keyboardType;

  const _ConsentFieldCard({
    required this.label,
    required this.hint,
    required this.controller,
    required this.consented,
    required this.onConsentChanged,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return EnatCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: EnatTheme.headingStyle(
                    size: 14.5,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
              Switch(
                value: consented,
                activeColor: EnatColors.primaryPurple,
                onChanged: onConsentChanged,
              ),
            ],
          ),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hint,
              isDense: true,
              border: InputBorder.none,
              hintStyle: EnatTheme.bodyStyle(
                size: 13.5,
                color: EnatColors.mutedText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportCheckboxTile extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SupportCheckboxTile({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: CheckboxListTile(
        value: value,
        onChanged: (v) => onChanged(v ?? false),
        controlAffinity: ListTileControlAffinity.leading,
        activeColor: EnatColors.primaryPurple,
        title: Text(
          label,
          style: EnatTheme.bodyStyle(
            size: 15,
            weight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

