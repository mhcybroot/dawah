import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';

import '../config/app_config.dart';
import '../models/ayat_entry.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenAyat,
    required this.onGoArchive,
    this.onGoExplore,
  });

  final AppController controller;
  final ValueChanged<AyatEntry> onOpenAyat;
  final VoidCallback onGoArchive;
  final VoidCallback? onGoExplore;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 860;
    final featured = controller.featuredEntry;
    final start = controller.startEntry;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HeroBanner(
            entry: start ?? featured,
            onStartReading: () {
              final target = start ?? featured;
              if (target != null) onOpenAyat(target);
            },
            onBrowseArchive: onGoArchive,
          ),
          if (controller.dailyReminderEnabled && controller.isTodayUnread && featured != null)
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: ContentContainer(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.sageTint,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.sage500.withValues(alpha: 0.4)),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final largeText =
                          MediaQuery.textScalerOf(context).scale(1) > 1.3;
                      final message = Text(
                        'Daily reminder (${controller.dailyReminderTime}): "${featured.step1Question.headline}" is ready to read today.',
                        style: AppTextStyles.body(13.5, color: AppColors.adaptiveInk(context)),
                      );
                      final button = TextButton(
                        onPressed: () => onOpenAyat(featured),
                        child: const Text('Read now'),
                      );
                      if (largeText || constraints.maxWidth < 420) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                    Icons.notifications_active_outlined,
                                    color: AppColors.adaptiveAccent(context),
                                    size: 20),
                                const SizedBox(width: 12),
                                Expanded(child: message),
                              ],
                            ),
                            button,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Icon(Icons.notifications_active_outlined,
                              color: AppColors.adaptiveAccent(context), size: 20),
                          const SizedBox(width: 12),
                          Expanded(child: message),
                          button,
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          // Featured today's/latest ayat + honest 6,236 progress panel
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: ContentContainer(
              child: controller.isLoading
                  ? Semantics(
                      label: "Loading today's ayat",
                      child: Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(color: AppColors.adaptiveSurface(context), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.adaptiveBorder(context))),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const DawnArchMotif(height: 72),
                          const SizedBox(height: 20),
                          for (final w in [0.42, 0.86, 0.68]) ...[
                            FractionallySizedBox(widthFactor: w, child: Container(height: 14, decoration: BoxDecoration(color: AppColors.adaptiveWarm(context), borderRadius: BorderRadius.circular(7)))),
                            const SizedBox(height: 12),
                          ],
                          Text("Loading today's ayat, please wait.", style: AppTextStyles.body(14.5, color: AppColors.adaptiveInkSoft(context), weight: FontWeight.w600)),
                        ]),
                      ),
                    )
                  : controller.errorMessage != null
                      ? _ErrorNotice(
                          message: controller.errorMessage!,
                          onRetry: controller.initialize,
                        )
                      : featured == null
                          ? _EmptyAyatNotice(onBrowseArchive: onGoArchive)
                          : isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                    flex: 14,
                                    child: _FeaturedAyatCard(
                                      entry: featured,
                                      isBookmarked: controller.bookmarkedSlugs
                                          .contains(featured.slug),
                                      onToggleBookmark: () => controller
                                          .toggleBookmark(featured.slug),
                                      onOpen: () => onOpenAyat(featured),
                                    ),
                                  ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _FeaturedAyatCard(
                                    entry: featured,
                                    isBookmarked: controller.bookmarkedSlugs
                                        .contains(featured.slug),
                                    onToggleBookmark: () => controller
                                        .toggleBookmark(featured.slug),
                                    onOpen: () => onOpenAyat(featured),
                                  ),
                              ],
                            ),
            ),
          ),
          // How the journey works (order of revelation)
          Container(
            color: AppColors.adaptiveWarm(context),
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: ContentContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'In order of revelation, not book serial',
                    style: AppTextStyles.display(
                      isWide ? 36 : 29,
                      color: AppColors.adaptiveHeading(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Text(
                      'The short Facebook post opens the door. Here you get the full detail for every ayat, one day at a time, skipping none of the 6,236 verses. After ${AppConfig.openingPostsCount} opening questions, we begin in the order it was revealed, at ${AppConfig.firstRevelationRef}.',
                      style: AppTextStyles.body(15.5, color: AppColors.adaptiveInkSoft(context)),
                    ),
                  ),
                  const SizedBox(height: 28),
                  _SevenStepsOverview(isWide: isWide),
                ],
              ),
            ),
          ),
          // Entries currently available
          if (controller.entries.any((e) => e.slug != featured?.slug && e.slug != start?.slug))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: ContentContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.end,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
Text(
                                'Begin with the big questions',
                                style: AppTextStyles.display(
                                  isWide ? 34 : 27,
                                  color: AppColors.adaptiveHeading(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          onPressed: onGoArchive,
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                          ),
                          label: const Text('All entries'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    for (final entry in controller.entries.where((e) => e.slug != featured?.slug && e.slug != start?.slug))
                      InkWell(
                        onTap: () => onOpenAyat(entry),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(entry.step1Question.headline, style: AppTextStyles.display(22, color: AppColors.adaptiveHeading(context), height: 1.25)),
                                    const SizedBox(height: 4),
                                    Text('${entry.surahName} ${entry.shortRef} · ${entry.topic}', style: AppTextStyles.body(14, color: AppColors.adaptiveInkSoft(context), weight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                              Icon(Icons.arrow_forward_rounded, color: AppColors.adaptiveAccent(context)),
                            ],
                          ),
                        ),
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

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.entry,
    required this.onStartReading,
    required this.onBrowseArchive,
  });

  final AyatEntry? entry;
  final VoidCallback onStartReading;
  final VoidCallback onBrowseArchive;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 860;
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.3;

    final words = Column(
      crossAxisAlignment:
          isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppConfig.appTitle,
          textAlign: isWide ? TextAlign.left : TextAlign.center,
          style: AppTextStyles.display(
            isWide ? 84 : 54,
            color: AppColors.onPine,
            weight: FontWeight.w600,
            height: 1.02,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          AppConfig.tagline,
          textAlign: isWide ? TextAlign.left : TextAlign.center,
          style: AppTextStyles.display(
            isWide ? 27 : 22,
            color: AppColors.sage300,
            style: FontStyle.italic,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            'One ayat a day. Read it slowly, with five tafsirs and clear sources.',
            textAlign: isWide ? TextAlign.left : TextAlign.center,
            style: AppTextStyles.body(
              16,
              color: AppColors.onPineSoft,
              height: 1.55,
            ),
          ),
        ),
        const SizedBox(height: 26),
        Wrap(
          alignment: isWide ? WrapAlignment.start : WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: onStartReading,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.sage300,
                foregroundColor: AppColors.pine950,
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.menu_book_rounded, size: 18),
              label: Text(
                AppStrings.t('cta_start_reading'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            OutlinedButton(
              onPressed: onBrowseArchive,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.onPine,
                side: const BorderSide(color: Color(0x66CDE3D2)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text(
                'See all ayat',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ],
    );

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.pine950, AppColors.pine900, AppColors.pine850],
        ),
        border: Border(bottom: BorderSide(color: Color(0x38A9CBB4))),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: 24,
        vertical: isWide ? 34 : 26,
      ),
      child: ContentContainer(
        maxWidth: 1040,
        padding: EdgeInsets.zero,
        child: isWide && !largeText
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 4, child: words),
                  const SizedBox(width: 36),
                  SizedBox(
                    width: 400,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        const DawnArchMotif(height: 400),
                        if (entry != null)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(64, 66, 64, 0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                              decoration: BoxDecoration(color: AppColors.pine950.withValues(alpha: 0.72), borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.onPineBorder)),
                              child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Directionality(
                                  textDirection: TextDirection.rtl,
                                  child: Text(
                                    entry!.step2Ayat.arabic,
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.arabic(22, color: AppColors.onPine, weight: FontWeight.w700, height: 1.8),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  entry!.step2Ayat.translation,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.body(13.5, color: AppColors.onPineSoft, height: 1.45),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${entry!.surahName} ${entry!.shortRef}',
                                  style: AppTextStyles.body(13.5, color: AppColors.onPineSoft, weight: FontWeight.w600),
                                ),
                              ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  words,
                  if (!largeText && entry != null) ...[
                    const SizedBox(height: 22),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                      decoration: BoxDecoration(
                        color: AppColors.pine950.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.onPineBorder),
                      ),
                      child: Column(
                        children: [
                          Directionality(
                            textDirection: TextDirection.rtl,
                            child: Text(
                              entry!.step2Ayat.arabic,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.arabic(22, color: AppColors.onPine, weight: FontWeight.w700, height: 1.8),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${entry!.surahName} ${entry!.shortRef}',
                            style: AppTextStyles.body(13.5, color: AppColors.sage300, weight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _FeaturedAyatCard extends StatelessWidget {
  const _FeaturedAyatCard({
    required this.entry,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.onOpen,
  });

  final AyatEntry entry;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppColors.adaptiveSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.adaptiveBorder(context)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1006231A),
            blurRadius: 44,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      entry.isPublished
                          ? "Today's ayat"
                          : 'Next ayat',
                      style: AppTextStyles.eyebrow(
                        color: AppColors.adaptiveAccent(context),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: onToggleBookmark,
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color:
                      isBookmarked ? AppColors.adaptiveAccent(context) : AppColors.adaptiveInkMuted(context),
                  size: 19,
                ),
                label: Text(
                  isBookmarked ? 'Saved' : 'Save',
                  style: AppTextStyles.body(
                    13,
                    color: isBookmarked ? AppColors.adaptiveAccent(context) : AppColors.adaptiveInkMuted(context),
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            entry.step1Question.headline,
            style: AppTextStyles.display(
              32,
              color: AppColors.adaptiveHeading(context),
              height: 1.15,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(color: AppColors.adaptiveBorder(context)),
              ),
            ),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                entry.step2Ayat.arabic,
                textAlign: TextAlign.right,
                style: AppTextStyles.arabic(
                  27,
                  color: AppColors.pine950,
                  height: 2.0,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '“${entry.step2Ayat.translation}”',
            style: AppTextStyles.display(
              22,
              color: AppColors.pine850,
              style: FontStyle.italic,
              height: 1.32,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            entry.reference,
            style: AppTextStyles.body(13.5, color: AppColors.adaptiveInkSoft(context), weight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          Text(
            entry.step1Question.hook,
            style: AppTextStyles.body(15, color: AppColors.adaptiveInkSoft(context)),
          ),
          const SizedBox(height: 22),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: onOpen,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.pine900,
                foregroundColor: AppColors.onPine,
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.auto_stories_outlined, size: 18),
              label: const Text('Read all 7 steps',
                  textAlign: TextAlign.center),
            ),
          ),
        ],
      ),
    );
  }
}

class _SevenStepsOverview extends StatelessWidget {
  const _SevenStepsOverview({required this.isWide});

  final bool isWide;

  static const _steps = [
    ('01', 'The Question', 'A universal human question anyone would pause at.'),
    ('02', 'The Ayat', 'Arabic RTL, simple English, and exact reference.'),
    ('03', 'The Context', 'When and why it was revealed. Uncertain points are marked.'),
    ('04', 'Five Tafsirs', 'Verified summaries with real citations and links.'),
    ('05', 'Agree & Differ', 'Where scholars align and where emphasis differs.'),
    ('06', 'For You & Lessons', 'Reflection plus 3 to 5 lessons, each with its source.'),
    ('07', 'Think About It', 'One closing question. No pressure.'),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 560
                ? 2
                : 1;
        final spacing = 16.0;
        final itemWidth =
            (constraints.maxWidth - spacing * (cols - 1)) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: _steps
              .map(
                (s) => SizedBox(
                  width: itemWidth,
                  child: Container(
                    padding: const EdgeInsets.only(top: 14, bottom: 8),
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: AppColors.borderStrong),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.$1,
                          style: AppTextStyles.display(
                            22,
                            color: AppColors.adaptiveAccent(context),
                            weight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.$2,
                          style: AppTextStyles.body(
                            14.5,
                            color: AppColors.adaptiveHeading(context),
                            weight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          s.$3,
                          style: AppTextStyles.body(
                            13,
                            color: AppColors.adaptiveInkMuted(context),
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _ErrorNotice extends StatelessWidget {
  const _ErrorNotice({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.pendingBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Column(
        children: [
          Text(message, style: AppTextStyles.body(14, color: AppColors.adaptiveInk(context))),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}


class _EmptyAyatNotice extends StatelessWidget {
  const _EmptyAyatNotice({required this.onBrowseArchive});
  final VoidCallback onBrowseArchive;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.adaptiveWarm(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.menu_book_outlined, size: 36, color: AppColors.adaptiveAccent(context)),
          const SizedBox(height: 14),
          Text('No ayat is ready yet', style: AppTextStyles.display(24, color: AppColors.adaptiveHeading(context))),
          const SizedBox(height: 8),
          Text('The first ayat is being prepared with its sources. Please see all ayat, or come back soon.',
              style: AppTextStyles.body(15.5, color: AppColors.adaptiveInkSoft(context))),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onBrowseArchive,
            icon: const Icon(Icons.archive_outlined),
            label: const Text('See all ayat'),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
          ),
        ],
      ),
    );
  }
}
