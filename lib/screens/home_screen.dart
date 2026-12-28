import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../models/ayat_entry.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/ayat_card.dart';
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
                        'Daily reminder (${controller.dailyReminderTime}): "${featured.step1Question.headline}" is ready for your quiet read today.',
                        style: AppTextStyles.body(13.5, color: AppColors.ink),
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
                                const Icon(
                                    Icons.notifications_active_outlined,
                                    color: AppColors.sage700,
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
                          const Icon(Icons.notifications_active_outlined,
                              color: AppColors.sage700, size: 20),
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
            padding: const EdgeInsets.symmetric(vertical: 44),
            child: ContentContainer(
              child: controller.isLoading
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(40),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 16),
                            Text('Loading today\'s ayat, please wait.',
                                style: AppTextStyles.body(15, color: AppColors.inkSoft)),
                          ],
                        ),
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
                                const SizedBox(width: 28),
                                Expanded(
                                  flex: 9,
                                  child: _ProgressPanel(controller: controller),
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
                                const SizedBox(height: 20),
                                _ProgressPanel(controller: controller),
                              ],
                            ),
            ),
          ),
          // How the journey works (order of revelation)
          Container(
            color: AppColors.ivoryWarm,
            padding: const EdgeInsets.symmetric(vertical: 44),
            child: ContentContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('THE JOURNEY', style: AppTextStyles.eyebrow()),
                  const SizedBox(height: 8),
                  Text(
                    'In order of revelation, not book serial',
                    style: AppTextStyles.display(
                      isWide ? 36 : 29,
                      color: AppColors.pine900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Text(
                      'The short Facebook post opens the door. Here you get the full detail for every ayat, one day at a time, skipping none of the 6,236 verses. After ${AppConfig.openingPostsCount} opening questions, we begin in the order it was revealed, at ${AppConfig.firstRevelationRef}.',
                      style: AppTextStyles.body(15.5, color: AppColors.inkSoft),
                    ),
                  ),
                  const SizedBox(height: 28),
                  _SevenStepsOverview(isWide: isWide),
                ],
              ),
            ),
          ),
          // Entries currently available
          if (controller.entries.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 44),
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
                                'THEMATIC OPENINGS',
                                style: AppTextStyles.eyebrow(),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Begin with the big questions',
                                style: AppTextStyles.display(
                                  isWide ? 34 : 27,
                                  color: AppColors.pine900,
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
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 700 ? 2 : 1;
                        final spacing = 18.0;
                        final itemWidth =
                            (constraints.maxWidth - spacing * (cols - 1)) /
                                cols;
                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: controller.entries
                              .map(
                                (entry) => SizedBox(
                                  width: itemWidth,
                                  child: AyatCard(
                                    entry: entry,
                                    isBookmarked: controller.bookmarkedSlugs
                                        .contains(entry.slug),
                                    isRead: controller.readSlugs
                                        .contains(entry.slug),
                                    onToggleBookmark: () =>
                                        controller.toggleBookmark(entry.slug),
                                    onOpen: () => onOpenAyat(entry),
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
          const SiteFooter(),
        ],
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.onStartReading,
    required this.onBrowseArchive,
  });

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
            '${AppConfig.subtitle} One ayat at a time, in 7 calm steps, '
            'with clear sources.',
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
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.menu_book_rounded, size: 18),
              label: const Text(
                'Start reading',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            OutlinedButton(
              onPressed: onBrowseArchive,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.onPine,
                side: const BorderSide(color: Color(0x66CDE3D2)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                shape: const StadiumBorder(),
              ),
              child: const Text(
                'See all ayat',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w600),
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
        vertical: isWide ? 52 : 36,
      ),
      child: ContentContainer(
        maxWidth: 1040,
        padding: EdgeInsets.zero,
        child: isWide && !largeText
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 3, child: words),
                  const SizedBox(width: 36),
                  const DawnArchMotif(height: 250),
                ],
              )
            : Column(
                children: [
                  if (!largeText) ...[
                    const DawnArchMotif(height: 118),
                    const SizedBox(height: 18),
                  ],
                  words,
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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border),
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
                          ? "TODAY'S AYAT"
                          : 'NEXT SCHEDULED AYAT',
                      style: AppTextStyles.eyebrow(),
                    ),
                    StatusBadge(
                      label: entry.statusLabel,
                      tone: entry.isPublished
                          ? BadgeTone.verified
                          : BadgeTone.draft,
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
                      isBookmarked ? AppColors.sage600 : AppColors.inkMuted,
                  size: 19,
                ),
                label: Text(
                  isBookmarked ? 'Saved' : 'Save',
                  style: AppTextStyles.body(
                    13,
                    color: isBookmarked ? AppColors.sage700 : AppColors.inkMuted,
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
              color: AppColors.pine900,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: const BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(color: AppColors.border),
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
            style: AppTextStyles.body(13, color: AppColors.inkMuted),
          ),
          const SizedBox(height: 14),
          Text(
            entry.step1Question.hook,
            style: AppTextStyles.body(15, color: AppColors.inkSoft),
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
                shape: const StadiumBorder(),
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

class _ProgressPanel extends StatelessWidget {
  const _ProgressPanel({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final total = AppConfig.totalQuranAyat;
    final ready = controller.seededOrLiveCount;
    final ratio = (ready / total).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.pine900,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.onPineBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'THE LONG JOURNEY',
            style: AppTextStyles.eyebrow(color: AppColors.sage300),
          ),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$ready ',
                  style: AppTextStyles.display(
                    48,
                    color: AppColors.onPine,
                    weight: FontWeight.w600,
                    height: 1.0,
                  ),
                ),
                TextSpan(
                  text: 'of 6,236',
                  style: AppTextStyles.display(
                    27,
                    color: AppColors.sage300,
                    height: 1.0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ayat are ready to read. One new ayat comes each day, '
            'and none is skipped.',
            style: AppTextStyles.body(14.5, color: AppColors.onPineSoft),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Stack(
              children: [
                Container(
                  height: 8,
                  color: AppColors.onPine.withValues(alpha: 0.16),
                ),
                FractionallySizedBox(
                  widthFactor: ratio < 0.02 ? 0.02 : ratio,
                  child: Container(height: 8, color: AppColors.sage300),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pushNamed('/journey'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.sage300,
              side: const BorderSide(color: AppColors.onPineBorder),
              shape: const StadiumBorder(),
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            ),
            icon: const Icon(Icons.auto_awesome_outlined, size: 17),
            label: const Text('See the stars'),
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
    ('03', 'The Context', 'When and why revealed, uncertainty honestly noted.'),
    ('04', 'Five Tafsirs', 'Verified summaries with real citations and links.'),
    ('05', 'Agree & Differ', 'Where scholars align and where emphasis differs.'),
    ('06', 'For You & Lessons', 'Gentle reflection plus 3-5 sourced lessons.'),
    ('07', 'Think About It', 'One quiet closing question, zero pressure.'),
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
                            color: AppColors.sage600,
                            weight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.$2,
                          style: AppTextStyles.body(
                            14.5,
                            color: AppColors.pine900,
                            weight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          s.$3,
                          style: AppTextStyles.body(
                            13,
                            color: AppColors.inkMuted,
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
          Text(message, style: AppTextStyles.body(14, color: AppColors.ink)),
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
        color: AppColors.ivoryWarm,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.menu_book_outlined, size: 36, color: AppColors.sage700),
          const SizedBox(height: 14),
          Text('No ayat is ready yet', style: AppTextStyles.display(24, color: AppColors.pine900)),
          const SizedBox(height: 8),
          Text('The first ayat is being prepared with its sources. Please see all ayat, or come back soon.',
              style: AppTextStyles.body(15.5, color: AppColors.inkSoft)),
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
