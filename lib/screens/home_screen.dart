import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../models/ayat_entry.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/ayat_card.dart';
import '../widgets/common_widgets.dart';
import 'galaxy_progress_screen.dart';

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
                    color: AppColors.goldTint,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.gold500.withValues(alpha: 0.4)),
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
                                    color: AppColors.gold700,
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
                              color: AppColors.gold700, size: 20),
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
            color: AppColors.paperWarm,
            padding: const EdgeInsets.symmetric(vertical: 44),
            child: ContentContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('THE JOURNEY', style: AppTextStyles.eyebrow()),
                  const SizedBox(height: 8),
                  Text(
                    'In order of revelation — not book serial',
                    style: AppTextStyles.display(
                      isWide ? 36 : 29,
                      color: AppColors.navy900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Text(
                      'The short Facebook post opens the door. Here you get the full detail for every ayat—one day at a time, skipping none of the 6,236 verses. After ${AppConfig.openingPostsCount} thematic opening posts, we begin the chronological order of revelation at ${AppConfig.firstRevelationRef}.',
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
                                  color: AppColors.navy900,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          onPressed: onGoArchive,
                          icon: const Text('All entries'),
                          label: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                          ),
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
    final isWide = width >= 720;

    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/images/dawn-night-sky.jpg',
            fit: BoxFit.cover,
            alignment: const Alignment(0, 0.25),
            errorBuilder: (_, _, _) =>
                const ColoredBox(color: AppColors.navy950),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.navy950.withValues(alpha: 0.72),
                  AppColors.navy900.withValues(alpha: 0.54),
                  AppColors.navy950.withValues(alpha: 0.88),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 24,
            vertical: isWide ? 84 : 58,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 660),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppConfig.appTitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.display(
                      isWide ? 60 : 42,
                      color: Colors.white,
                      height: 1.06,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    AppConfig.tagline,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.display(
                      isWide ? 26 : 21,
                      color: AppColors.gold300,
                      style: FontStyle.italic,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${AppConfig.subtitle} One ayat at a time, in 7 calm steps with 5 researched tafsirs and clear citations.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body(
                      isWide ? 16 : 14.5,
                      color: AppColors.onNavySoft,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton.icon(
                        onPressed: onStartReading,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.gold400,
                          foregroundColor: AppColors.navy950,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 15,
                          ),
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.menu_book_rounded, size: 18),
                        label: const Flexible(
                          child: Text(
                            'Start reading',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      OutlinedButton(
                        onPressed: onBrowseArchive,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.onNavy,
                          side: const BorderSide(color: Color(0x66F2D599)),
                          backgroundColor: const Color(0x14FFFFFF),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 15,
                          ),
                          shape: const StadiumBorder(),
                        ),
                        child: const Text(
                          'Browse archive',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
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
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10091322),
            blurRadius: 28,
            offset: Offset(0, 10),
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
                      isBookmarked ? AppColors.gold600 : AppColors.inkMuted,
                  size: 19,
                ),
                label: Text(
                  isBookmarked ? 'Saved' : 'Save',
                  style: AppTextStyles.body(
                    13,
                    color: isBookmarked ? AppColors.gold700 : AppColors.inkMuted,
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
              color: AppColors.navy900,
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
                  color: AppColors.navy950,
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
              color: AppColors.navy850,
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
                backgroundColor: AppColors.navy900,
                foregroundColor: AppColors.onNavy,
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.auto_stories_outlined, size: 18),
              label: const Flexible(
                child: Text('Read all 7 steps', textAlign: TextAlign.center),
              ),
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
    final seeded = controller.seededOrLiveCount;
    final ratio = (seeded / total).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.navy900,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.onNavyBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3008111E),
            blurRadius: 32,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'JOURNEY PROGRESS',
            style: AppTextStyles.eyebrow(color: AppColors.gold300),
          ),
          const SizedBox(height: 10),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$seeded ',
                  style: AppTextStyles.display(
                    44,
                    color: Colors.white,
                    height: 1.0,
                  ),
                ),
                TextSpan(
                  text: 'of 6,236',
                  style: AppTextStyles.display(
                    26,
                    color: AppColors.gold300,
                    height: 1.0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ayat seeded and ready to read (${controller.publishedCount} published on Facebook · ${controller.approvedDraftCount} approved draft for 28 Dec 2026).',
            style: AppTextStyles.body(13.5, color: AppColors.onNavyMuted),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Stack(
              children: [
                Container(
                  height: 8,
                  color: Colors.white.withValues(alpha: 0.14),
                ),
                FractionallySizedBox(
                  widthFactor: ratio < 0.02 ? 0.02 : ratio,
                  child: Container(
                    height: 8,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.gold500, AppColors.gold300],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Divider(color: Color(0x26FFFFFF), height: 1),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final largeText =
                  MediaQuery.textScalerOf(context).scale(1) > 1.3;
              final stats = [
                _MiniStat(
                  label: 'Your reading',
                  value: '${controller.readCount} read',
                ),
                _MiniStat(
                  label: 'Streak',
                  value:
                      '${controller.streakDays} ${controller.streakDays == 1 ? 'day' : 'days'}',
                ),
                _MiniStat(
                  label: 'Saved',
                  value: '${controller.bookmarkCount} saved',
                ),
              ];
              if (largeText || constraints.maxWidth < 360) {
                return Wrap(spacing: 24, runSpacing: 12, children: stats);
              }
              return Row(
                children: [
                  for (final stat in stats) Expanded(child: stat),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          Text(
            'Catch-up plan: ${(controller.seededOrLiveCount - controller.readCount).clamp(0, 6236)} unread available · 1 ayat/day = ${AppConfig.journeyYears} years.',
            style: AppTextStyles.body(12, color: AppColors.onNavySoft),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => GalaxyProgressScreen(controller: controller),
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.gold300,
              side: const BorderSide(color: AppColors.onNavyBorder),
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.auto_awesome_outlined, size: 17),
            label: const Flexible(child: Text('View galaxy')),
          ),
          const SizedBox(height: 12),
          Text(
            'Data source: ${controller.repository.sourceLabel}',
            style: AppTextStyles.body(12.5, color: AppColors.onNavyMuted),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTextStyles.body(
            10.5,
            color: AppColors.onNavyMuted,
            weight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.body(
            14.5,
            color: AppColors.gold300,
            weight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SevenStepsOverview extends StatelessWidget {
  const _SevenStepsOverview({required this.isWide});

  final bool isWide;

  static const _steps = [
    ('01', 'The Question', 'A universal human question anyone would pause at.'),
    ('02', 'The Ayat', 'Arabic RTL, simple English, and exact reference.'),
    ('03', 'The Context', 'When and why revealed — uncertainty honestly noted.'),
    ('04', 'Five Tafsirs', 'Verified summaries with real citations and links.'),
    ('05', 'Agree & Differ', 'Where scholars align and where emphasis differs.'),
    ('06', 'For You & Lessons', 'Gentle reflection plus 3–5 sourced lessons.'),
    ('07', 'Think About It', 'One quiet closing question — zero pressure.'),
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
                            color: AppColors.gold600,
                            weight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.$2,
                          style: AppTextStyles.body(
                            14.5,
                            color: AppColors.navy900,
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
      padding: const EdgeInsets.all(20),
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
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.paperWarm,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.menu_book_outlined, size: 36, color: AppColors.gold700),
          const SizedBox(height: 14),
          Text('No ayat is ready yet', style: AppTextStyles.display(24, color: AppColors.navy900)),
          const SizedBox(height: 8),
          Text('The first ayat is being prepared with its sources. Please check the archive, or come back soon.',
              style: AppTextStyles.body(15.5, color: AppColors.inkSoft)),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onBrowseArchive,
            icon: const Icon(Icons.archive_outlined),
            label: const Flexible(child: Text('Open the archive')),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
          ),
        ],
      ),
    );
  }
}
