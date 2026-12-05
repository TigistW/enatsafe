import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:enatsafe/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/security/concealment_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/shared_widgets.dart';
import '../../data/models/app_models.dart';
import '../../data/repositories/enatsafe_repository.dart';

/// Screen 3: EnatBot AI Safety Assistant matching Page 4 mockup.
class EnatBotScreen extends ConsumerStatefulWidget {
  const EnatBotScreen({super.key});

  @override
  ConsumerState<EnatBotScreen> createState() => _EnatBotScreenState();
}

class _EnatBotScreenState extends ConsumerState<EnatBotScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final AudioRecorder _recorder = AudioRecorder();
  final List<ChatMessageModel> _messages = [];
  bool _isSending = false;
  bool _isListening = false;
  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_seeded) {
      _seeded = true;
      final l10n = AppLocalizations.of(context);
      _messages.add(
        ChatMessageModel(
          id: 'welcome',
          isUser: false,
          text: l10n.enatBotWelcome,
        ),
      );
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _sendMessage([String? overrideText]) async {
    final text = (overrideText ?? _inputController.text).trim();
    if (text.isEmpty || _isSending) return;

    ref.read(concealmentProvider.notifier).recordActivity();
    if (overrideText == null) _inputController.clear();

    setState(() {
      _isSending = true;
      _messages.add(
        ChatMessageModel(
          id: 'u-${DateTime.now().millisecondsSinceEpoch}',
          isUser: true,
          text: text,
        ),
      );
    });
    _scrollToBottom();

    final lang = ref.read(concealmentProvider).locale.languageCode;
    // Exclude the current user message (sent separately as `message`).
    final history = _messages
        .where((m) => m.id != 'welcome')
        .toList();
    final previous = history.length > 1 ? history.sublist(0, history.length - 1) : <ChatMessageModel>[];
    final historyPayload = previous
        .map((m) => {
              'role': m.isUser ? 'user' : 'assistant',
              'content': m.text,
            })
        .toList();
    // Best-effort location for nearby service recommendations (no logging/storage).
    double? lat;
    double? lng;
    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 3),
      );
      lat = pos.latitude;
      lng = pos.longitude;
    } catch (_) {}

    final res = await ref.read(enatRepositoryProvider).sendChatMessage(
          message: text,
          language: lang,
          history: historyPayload,
          lat: lat,
          lng: lng,
        );

    if (!mounted) return;

    setState(() {
      _isSending = false;
      _messages.add(
        ChatMessageModel(
          id: 'b-${DateTime.now().millisecondsSinceEpoch}',
          isUser: false,
          text: res.answer,
          dangerFlag: res.dangerFlag,
          recommendedServices: res.recommendedServices,
        ),
      );
    });
    _scrollToBottom();
  }

  Future<void> _onMicTap() async {
    if (_isListening) return;
    ref.read(concealmentProvider.notifier).recordActivity();
    final lang = ref.read(concealmentProvider).locale.languageCode;

    // Web/demo-safe fallback (no file recording path).
    if (kIsWeb) {
      setState(() => _isListening = true);
      final transcript = await ref.read(enatRepositoryProvider).transcribeVoice(language: lang);
      if (!mounted) return;
      setState(() {
        _isListening = false;
        _inputController.text = transcript;
      });
      return;
    }

    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      final transcript = await ref.read(enatRepositoryProvider).transcribeVoice(language: lang);
      if (!mounted) return;
      setState(() => _inputController.text = transcript);
      return;
    }

    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/enatsafe_voice_${DateTime.now().millisecondsSinceEpoch}.wav';
    setState(() => _isListening = true);
    try {
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.wav, sampleRate: 16000, numChannels: 1),
        path: path,
      );
      await Future<void>.delayed(const Duration(seconds: 4));
      final recordedPath = await _recorder.stop();
      final filePath = recordedPath ?? path;
      final file = File(filePath);
      final bytes = await file.exists() ? await file.readAsBytes() : null;
      final transcript = await ref.read(enatRepositoryProvider).transcribeVoice(
            language: lang,
            audioBytes: bytes,
          );
      if (await file.exists()) {
        await file.delete(); // privacy: delete audio after transcription
      }
      if (!mounted) return;
      setState(() {
        _isListening = false;
        _inputController.text = transcript;
      });
    } catch (_) {
      try {
        if (await _recorder.isRecording()) await _recorder.stop();
      } catch (_) {}
      final transcript = await ref.read(enatRepositoryProvider).transcribeVoice(language: lang);
      if (!mounted) return;
      setState(() {
        _isListening = false;
        _inputController.text = transcript;
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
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
              title: l10n.enatBotTitle,
              subtitle: l10n.enatBotSubtitle,
              quickExitLabel: l10n.quickExit,
              leadingBadge: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: EnatColors.primaryPurple,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.smart_toy_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              onBack: () => context.pop(),
              onQuickExit: () =>
                  ref.read(concealmentProvider.notifier).triggerQuickExit(),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                itemCount: _messages.length + (_isSending ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_isSending && index == _messages.length) {
                    return const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2.2),
                        ),
                      ),
                    );
                  }
                  final msg = _messages[index];
                  return _ChatBubbleItem(
                    message: msg,
                    disclaimer: l10n.enatBotDisclaimer,
                    onEmergencyTap: () => context.push('/sos'),
                  );
                },
              ),
            ),
            // Input Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: EnatColors.deepPlum.withOpacity(0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _inputController,
                              onSubmitted: (_) => _sendMessage(),
                              decoration: InputDecoration(
                                hintText: l10n.typeMessage,
                                hintStyle: EnatTheme.bodyStyle(
                                  size: 14.5,
                                  color: EnatColors.mutedText,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ),
                          Semantics(
                            button: true,
                            label: 'Voice input',
                            child: IconButton(
                              onPressed: _onMicTap,
                              constraints: const BoxConstraints(
                                minWidth: 44,
                                minHeight: 44,
                              ),
                              icon: Icon(
                                _isListening
                                    ? Icons.graphic_eq_rounded
                                    : Icons.mic_none_rounded,
                                color: _isListening
                                    ? EnatColors.dangerRed
                                    : EnatColors.primaryPurple,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Semantics(
                    button: true,
                    label: 'Send message',
                    child: Material(
                      color: EnatColors.primaryPurple,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: () => _sendMessage(),
                        customBorder: const CircleBorder(),
                        child: const SizedBox(
                          width: 52,
                          height: 52,
                          child: Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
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

class _ChatBubbleItem extends StatelessWidget {
  final ChatMessageModel message;
  final String disclaimer;
  final VoidCallback onEmergencyTap;

  const _ChatBubbleItem({
    required this.message,
    required this.disclaimer,
    required this.onEmergencyTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (message.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12, left: 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          decoration: const BoxDecoration(
            color: EnatColors.primaryPurple,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(6),
            ),
          ),
          child: Text(
            message.text,
            style: EnatTheme.bodyStyle(
              size: 14.5,
              color: Colors.white,
              height: 1.4,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 12, right: 32),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: EnatColors.deepPlum.withOpacity(0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            message.text,
            style: EnatTheme.bodyStyle(
              size: 14.5,
              color: EnatColors.deepPlum,
              height: 1.45,
            ),
          ),
        ),
        if (message.dangerFlag) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: EnatPillButton(
              label: 'Emergency SOS · 991',
              leadingIcon: Icons.warning_amber_rounded,
              color: EnatColors.sosButtonRed,
              height: 48,
              onPressed: onEmergencyTap,
            ),
          ),
        ],
        if (message.recommendedServices.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(left: 2, right: 8, bottom: 6),
            child: Text(
              l10n.recommendedServicesHeading,
              style: EnatTheme.bodyStyle(size: 13.5, weight: FontWeight.w700, color: EnatColors.deepPlum),
            ),
          ),
          ...message.recommendedServices.map((svc) => _RecommendedServiceCard(service: svc)),
          const SizedBox(height: 6),
        ],
        if (!message.isUser && (message.recommendedServices.isNotEmpty || message.dangerFlag)) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text(
              disclaimer,
              style: EnatTheme.bodyStyle(
                size: 12.5,
                color: EnatColors.mutedText,
                height: 1.35,
              ),
            ),
          ),
        ],
      ],
    );
  }

}

class _RecommendedServiceCard extends StatelessWidget {
  final ChatRecommendedService service;
  const _RecommendedServiceCard({required this.service});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final isAm = lang == 'am';
    final name = (isAm && service.nameAm.isNotEmpty) ? service.nameAm : service.name;
    final dist = service.distanceKm != null ? '${service.distanceKm!.toStringAsFixed(1)} km' : null;
    return Container(
      margin: const EdgeInsets.only(right: 20, bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EnatColors.borderLight),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: EnatColors.softLavender, borderRadius: BorderRadius.circular(10)),
            child: Text(service.type.localizedLabel(lang), style: EnatTheme.bodyStyle(size: 11, weight: FontWeight.w700, color: EnatColors.primaryPurple)),
          ),
          const Spacer(),
          if (dist != null)
            Text(dist, style: EnatTheme.bodyStyle(size: 11.5, color: EnatColors.mutedText, weight: FontWeight.w600)),
        ]),
        const SizedBox(height: 8),
        Text(name, style: EnatTheme.headingStyle(size: 14.5, weight: FontWeight.w700, color: EnatColors.deepPlum)),
        const SizedBox(height: 4),
        Text('${service.phone} · ${service.hours}', style: EnatTheme.bodyStyle(size: 12.5, color: EnatColors.mutedText, height: 1.35)),
        const SizedBox(height: 6),
        Text(l10n.fictionalDemoNotice, style: EnatTheme.bodyStyle(size: 11.5, color: EnatColors.mutedText)),
      ]),
    );
  }
}
