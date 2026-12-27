import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../services/link_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({
    super.key,
    required this.onGoArchive,
    this.onOpenAdminWebOnly,
  });

  final VoidCallback onGoArchive;
  final VoidCallback? onOpenAdminWebOnly;

  @override
  Widget build(BuildContext context) {
    final tafsirs = const [
      ('Tafsir Ibn Kathir', 'Isma\'il ibn Kathir · 14th century CE'),
      ('Maariful Quran', 'Mufti Muhammad Shafi Usmani · 20th century CE'),
      ('Tafsir al-Jalalayn', 'al-Mahalli & al-Suyuti · 15th–16th century CE'),
      ("Tafsir as-Sa'di", "Abd ar-Rahman as-Sa'di · 20th century CE"),
      ('Tafsir Ahsanul Bayan', 'Hafiz Salahuddin Yusuf · 20th century CE'),
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 44),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.navy950, AppColors.navy900],
              ),
              border: Border(
                bottom: BorderSide(color: Color(0x33E0B366)),
              ),
            ),
            child: ContentContainer(
              maxWidth: 820,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ABOUT',
                    style: AppTextStyles.eyebrow(color: AppColors.gold300),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'A 17-year journey, one ayat a day',
                    style: AppTextStyles.display(38, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No ayat skipped. No pressure. Simple English for curious minds around the world.',
                    style: AppTextStyles.body(15.5, color: AppColors.onNavySoft),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: ContentContainer(
              maxWidth: 820,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('WHY THIS EXISTS', style: AppTextStyles.eyebrow()),
                  const SizedBox(height: 8),
                  Text(
                    'Slow, honest reading instead of quick debates',
                    style: AppTextStyles.display(30, color: AppColors.navy900),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Social media posts have room for a single question and a glimpse of meaning. This companion app and site hold the full research behind every post—written in calm, plain English for non-Muslims and anyone curious about Islam.',
                    style: AppTextStyles.body(15.5, color: AppColors.inkSoft),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'There is no sectarian arguing, no politics, no belittling, and no depiction of Allah or any prophet anywhere. Every question is offered gently, with room to think at your own pace.',
                    style: AppTextStyles.body(15.5, color: AppColors.inkSoft),
                  ),
                  const SizedBox(height: 30),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 560;
                      final cards = [
                        (
                          '17 years',
                          'One ayat every day until all 6,236 verses are explored.'
                        ),
                        (
                          '0 skipped',
                          'Following chronological order of revelation from Al-Alaq 96:1 after 7 thematic opening posts.'
                        ),
                        (
                          '5 tafsirs',
                          'Researched and cited side-by-side for every single ayat.'
                        ),
                      ];
                      if (wide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: cards
                              .map(
                                (c) => Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 18),
                                    child: _JourneyStatCard(
                                      stat: c.$1,
                                      text: c.$2,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        );
                      }
                      return Column(
                        children: cards
                            .map(
                              (c) => Padding(
                                padding: const EdgeInsets.only(bottom: 18),
                                child: _JourneyStatCard(
                                  stat: c.$1,
                                  text: c.$2,
                                ),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          Container(
            color: AppColors.paperWarm,
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: ContentContainer(
              maxWidth: 820,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('OUR METHOD', style: AppTextStyles.eyebrow()),
                  const SizedBox(height: 8),
                  Text(
                    'Five commentaries researched per ayat',
                    style: AppTextStyles.display(30, color: AppColors.navy900),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Whenever a commentary cannot yet be verified directly from a real source with a link, we mark that slot honestly as "Research pending." We never invent a tafsir summary or quote.',
                    style: AppTextStyles.body(15, color: AppColors.inkSoft),
                  ),
                  const SizedBox(height: 20),
                  ...tafsirs.map(
                    (t) => Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.$1,
                            style: AppTextStyles.display(
                              21,
                              color: AppColors.navy900,
                            ),
                          ),
                          Text(
                            t.$2,
                            style: AppTextStyles.body(
                              13,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton(
                        onPressed: onGoArchive,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.navy900,
                          foregroundColor: AppColors.onNavy,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 14,
                          ),
                        ),
                        child: const Text('Explore the archive'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => openExternalUrl(
                          context,
                          'mailto:${AppConfig.contactEmail}',
                        ),
                        style: OutlinedButton.styleFrom(
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                        ),
                        icon: const Icon(Icons.mail_outline_rounded, size: 17),
                        label: const Text(AppConfig.contactEmail),
                      ),
                      if (kIsWeb && onOpenAdminWebOnly != null)
                        TextButton.icon(
                          onPressed: onOpenAdminWebOnly,
                          icon: const Icon(
                            Icons.edit_note_rounded,
                            size: 18,
                            color: AppColors.inkMuted,
                          ),
                          label: Text(
                            'Editor portal (web only)',
                            style: AppTextStyles.body(
                              13,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SiteFooter(),
        ],
      ),
    );
  }
}

class _JourneyStatCard extends StatelessWidget {
  const _JourneyStatCard({required this.stat, required this.text});

  final String stat;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 14),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.gold500, width: 2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            stat,
            style: AppTextStyles.display(30, color: AppColors.navy900),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            style: AppTextStyles.body(14, color: AppColors.inkSoft),
          ),
        ],
      ),
    );
  }
}
