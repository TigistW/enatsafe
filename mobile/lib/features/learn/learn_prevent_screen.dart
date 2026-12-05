import 'package:flutter/material.dart';
import 'package:enatsafe/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/security/concealment_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/shared_widgets.dart';
import '../../data/models/app_models.dart';
import '../../data/repositories/mock_data_store.dart';

/// Screen 7: Learn & Prevent with content list, myth-vs-fact cards, and resource guides.
class LearnPreventScreen extends ConsumerWidget {
  final String? initialTopicId;

  const LearnPreventScreen({super.key, this.initialTopicId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    const topics = MockDataStore.learnTopics;

    return Scaffold(
      backgroundColor: EnatColors.backgroundLavender,
      body: SafeArea(
        child: Column(
          children: [
            EnatPrivateHeader(
              title: l10n.learnPreventTitle,
              quickExitLabel: l10n.quickExit,
              onBack: () => context.pop(),
              onQuickExit: () =>
                  ref.read(concealmentProvider.notifier).triggerQuickExit(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                child: Column(
                  children: [
                    // Hero banner card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: EnatColors.softLavender,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 74,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 68,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFB79CE8),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      width: 34,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        color: EnatColors.vibrantPurple,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                  ],
                                ),
                                const Icon(
                                  Icons.psychology_alt_rounded,
                                  size: 64,
                                  color: EnatColors.warmAmber,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.recognizeSigns,
                            style: EnatTheme.headingStyle(
                              size: 20,
                              weight: FontWeight.w700,
                              color: EnatColors.deepPlum,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.recognizeSignsDesc,
                            style: EnatTheme.bodyStyle(
                              size: 14,
                              color: EnatColors.mutedText,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Content list card
                    EnatCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      child: Column(
                        children: List.generate(topics.length, (i) {
                          final topic = topics[i];
                          return Column(
                            children: [
                              InkWell(
                                onTap: () => _openTopicSheet(context, topic, l10n),
                                borderRadius: BorderRadius.circular(14),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color: EnatColors.iconTileBg,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          _iconForTopic(topic.id),
                                          color: EnatColors.primaryPurple,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Text(
                                          _topicTitle(topic.id, l10n),
                                          style: EnatTheme.headingStyle(
                                            size: 15.5,
                                            weight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        color: EnatColors.deepPlum,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (i < topics.length - 1)
                                const Divider(
                                  height: 1,
                                  color: EnatColors.borderLight,
                                ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForTopic(String id) {
    switch (id) {
      case 'healthy-relationships':
        return Icons.favorite_border_rounded;
      case 'consent-rights':
        return Icons.verified_user_outlined;
      case 'safety-tips':
        return Icons.shield_outlined;
      default:
        return Icons.menu_book_outlined;
    }
  }

  void _openTopicSheet(BuildContext context, LearnTopicModel topic, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.92,
        builder: (_, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
          children: [
            Text(
              _topicTitle(topic.id, l10n),
              style: EnatTheme.headingStyle(size: 22, weight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Text(
              topic.summary,
              style: EnatTheme.bodyStyle(
                size: 15,
                color: EnatColors.mutedText,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            ...topic.keyPoints.map(
              (pt) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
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
                        pt,
                        style: EnatTheme.bodyStyle(size: 14.5, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.mythsAndFactsTitle,
              style: EnatTheme.headingStyle(size: 17, weight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            ...topic.mythsAndFacts.map(
              (mf) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: EnatColors.backgroundLavender,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Myth: ${mf.myth}',
                      style: EnatTheme.bodyStyle(
                        size: 13.5,
                        weight: FontWeight.w600,
                        color: EnatColors.dangerRed,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Fact: ${mf.fact}',
                      style: EnatTheme.bodyStyle(
                        size: 14,
                        weight: FontWeight.w500,
                        color: EnatColors.deepPlum,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            EnatPillButton(
              label: l10n.findServicesForTopic,
              onPressed: () {
                Navigator.pop(ctx);
                context.push(
                  '/services?type=${topic.relatedServiceType.apiValue}',
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _topicTitle(String id, AppLocalizations l10n) {
    switch (id) {
      case 'what-is-gbv':
        return l10n.topicWhatIsGbv;
      case 'healthy-relationships':
        return l10n.topicHealthyRelationships;
      case 'consent-rights':
        return l10n.topicConsentRights;
      case 'safety-tips':
        return l10n.topicSafetyTips;
      default:
        return id;
    }
  }
}
