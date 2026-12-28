import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../l10n/curated_strings.dart';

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
                        AppStrings.t('daily_reminder', {
                          'time': controller.dailyReminderTime,
                          'headline': CuratedStrings.t('entry.${featured.slug}.headline', featured.step1Question.headline),
                        }),
                        style: AppTextStyles.body(13.5, color: AppColors.adaptiveInk(context)),
                      );
                      final button = TextButton(
                        onPressed: () => onOpenAyat(featured),
                        child: Text(AppStrings.t('read_now')),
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
                      label: AppStrings.t('loading_ayat'),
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
                          Text(AppStrings.t('loading_wait'), style: AppTextStyles.body(14.5, color: AppColors.adaptiveInkSoft(context), weight: FontWeight.w600)),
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
                    AppStrings.t('journey_heading'),
                    style: AppTextStyles.display(
                      isWide ? 36 : 29,
                      color: AppColors.adaptiveHeading(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Text(
                      AppStrings.t('journey_body', {
                        'opening': AppConfig.openingPostsCount,
                        'firstRef': AppConfig.firstRevelationRef,
                      }),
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
                                AppStrings.t('begin_questions'),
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
                          label: Text(AppStrings.t('all_entries')),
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
                                    Text(CuratedStrings.t('entry.${entry.slug}.headline', entry.step1Question.headline), style: AppTextStyles.display(22, color: AppColors.adaptiveHeading(context), height: 1.25)),
                                    const SizedBox(height: 4),
                                    Text('${entry.surahName} ${entry.shortRef} · ${AppStrings.topicLabel(entry.topic)}', style: AppTextStyles.body(14, color: AppColors.adaptiveInkSoft(context), weight: FontWeight.w600)),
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
          AppStrings.t('hero_title'),
          textAlign: isWide ? TextAlign.start : TextAlign.center,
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
          AppStrings.t('one_question'),
          textAlign: isWide ? TextAlign.start : TextAlign.center,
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
            AppStrings.t('hero_body'),
            textAlign: isWide ? TextAlign.start : TextAlign.center,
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
              child: Text(
                AppStrings.t('see_all_ayat'),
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
                                  AppStrings.ayatTranslation(entry!.slug)?.text ?? entry!.step2Ayat.translation,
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
                          ? AppStrings.t('today_ayat')
                          : AppStrings.t('next_ayat'),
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
                  isBookmarked ? AppStrings.t('saved') : AppStrings.t('save'),
                  style: AppTextStyles.body(
                    13,
                    color: isBookmarked ? AppColors.adaptiveAccent(context) : AppColors.adaptiveInkMuted(context),
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if ((entry.facebook.photo ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            EntryPhoto(
              photo: entry.facebook.photo!,
              alt: entry.facebook.photoAlt,
              borderRadius: 12,
            ),
          ],
          const SizedBox(height: 16),
          Text(
            CuratedStrings.t('entry.${entry.slug}.headline', entry.step1Question.headline),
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
                  color: AppColors.adaptiveHeading(context),
                  height: 2.0,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '“${AppStrings.ayatTranslation(entry.slug)?.text ?? entry.step2Ayat.translation}”',
            style: AppTextStyles.display(
              22,
              color: AppColors.adaptiveInkSoft(context),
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
            CuratedStrings.entry(entry.slug, 'hook', entry.step1Question.hook),
            style: AppTextStyles.body(15, color: AppColors.adaptiveInkSoft(context)),
          ),
          if (AppStrings.locale != 'en') ...[
            const SizedBox(height: 10),
            Text(
              AppStrings.t('english_fallback_note'),
              style: AppTextStyles.body(13, color: AppColors.adaptiveInkMuted(context), weight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 22),
          Align(
            alignment: AlignmentDirectional.centerStart,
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
              label: Text(AppStrings.t('read_all_steps'),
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

  static List<(String, String, String)> get _steps => [
        ('01', AppStrings.t('step_1'), AppStrings.t('overview_step_1_body')),
        ('02', AppStrings.t('step_2'), AppStrings.t('overview_step_2_body')),
        ('03', AppStrings.t('step_3'), AppStrings.t('overview_step_3_body')),
        ('04', AppStrings.t('step_4'), AppStrings.t('overview_step_4_body')),
        ('05', AppStrings.t('overview_step_5_title'), AppStrings.t('overview_step_5_body')),
        ('06', AppStrings.t('overview_step_6_title'), AppStrings.t('overview_step_6_body')),
        ('07', AppStrings.t('step_7'), AppStrings.t('overview_step_7_body')),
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
          OutlinedButton(onPressed: onRetry, child: Text(AppStrings.t('try_again'))),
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
          Text(AppStrings.t('no_ayat_ready'), style: AppTextStyles.display(24, color: AppColors.adaptiveHeading(context))),
          const SizedBox(height: 8),
          Text(AppStrings.t('no_ayat_body'),
              style: AppTextStyles.body(15.5, color: AppColors.adaptiveInkSoft(context))),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onBrowseArchive,
            icon: const Icon(Icons.archive_outlined),
            label: Text(AppStrings.t('see_all_ayat')),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
          ),
        ],
      ),
    );
  }
}
