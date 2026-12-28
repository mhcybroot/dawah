import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../l10n/curated_strings.dart';
import 'package:flutter/services.dart';

import '../data/word_by_word.dart';
import '../models/ayat_entry.dart';
import '../services/audio_player.dart';
import '../services/link_helper.dart';
import '../services/page_meta.dart';
import '../services/quran_audio.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/report_error_dialog.dart';

/// Displays one Quran ayat in EXACTLY the 7 ordered steps,
/// with 'Lessons from this Ayat' in Step 6, bookmark/read toggles,
/// optional Facebook companion link/photo, and previous/next links.

String _localizedTafsir(AyatEntry entry, TafsirCitation t) {
  final i = entry.step4Tafsirs.indexOf(t);
  final parts = t.summary.split('\n\nFull tafsir');
  final head = parts.first.replaceFirst('Summary: ', '');
  final localized = CuratedStrings.entry(entry.slug, 'tafsir.$i', head);
  if (parts.length == 1) return localized;
  // The summary above is in the reader language. The full meaning
  // text below stays in English with its source named, and the
  // heading says so in the reader language too.
  return '$localized\n\n${AppStrings.t('full_tafsir_label')}${parts.sublist(1).join('\n\nFull tafsir')}';
}

class AyatDetailScreen extends StatefulWidget {
  const AyatDetailScreen({
    super.key,
    required this.controller,
    required this.entry,
    required this.onSelectAyat,
    required this.onBackToArchive,
  });

  final AppController controller;
  final AyatEntry entry;
  final ValueChanged<AyatEntry> onSelectAyat;
  final VoidCallback onBackToArchive;

  @override
  State<AyatDetailScreen> createState() => _AyatDetailScreenState();
}

class _AyatDetailScreenState extends State<AyatDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<GlobalKey> _stepKeys = List.generate(7, (_) => GlobalKey());
  final TextEditingController _noteCtrl = TextEditingController();
  bool _compareView = false;
  int _ayatViewTab = 0; // 0: Arabic+English, 1: Transliteration, 2: Word by Word
  double _audioSpeed = 1.0;
  final AyatAudioPlayer _player = AyatAudioPlayer();
  bool _playing = false;
  Duration _audioPosition = Duration.zero;
  Duration _audioDuration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _noteCtrl.text = widget.controller.notesBySlug[widget.entry.slug] ?? '';
    _player.onProgress = (position, duration) {
      if (mounted) setState(() { _audioPosition = position; _audioDuration = duration; });
    };
    _player.preload(widget.entry.audioRecitationUrl ?? ayatAudioUrl(widget.entry.surahNumber, widget.entry.ayahNumber));
  }

  @override
  void didUpdateWidget(covariant AyatDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entry.slug != widget.entry.slug) {
      _ayatViewTab = 0;
      _noteCtrl.text = widget.controller.notesBySlug[widget.entry.slug] ?? '';
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _player.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _copyPrintableSummary(AyatEntry entry) async {
    final buf = StringBuffer()
      ..writeln('# ${CuratedStrings.t('entry.${entry.slug}.headline', entry.step1Question.headline)}')
      ..writeln('${entry.reference} · ${AppStrings.topicLabel(entry.topic)}')
      ..writeln()
      ..writeln('1. THE QUESTION')
      ..writeln(CuratedStrings.entry(entry.slug, 'hook', entry.step1Question.hook))
      ..writeln()
      ..writeln('2. THE AYAT')
      ..writeln(entry.step2Ayat.arabic)
      ..writeln('"${entry.step2Ayat.translation}"')
      ..writeln()
      ..writeln('3. THE CONTEXT')
      ..writeln(CuratedStrings.entry(entry.slug, 'context', entry.step3Context.summary))
      ..writeln()
      ..writeln('4. FIVE TAFSIRS');
    for (final t in entry.step4Tafsirs) {
      buf.writeln('- ${t.name}: ${_localizedTafsir(entry, t)} (${t.citation})');
    }
    buf
      ..writeln()
      ..writeln('5. WHERE THEY AGREE & DIFFER')
      ..writeln('${AppStrings.t('agree_title')}: ${[for (var i = 0; i < entry.step5Comparison.agree.length; i++) CuratedStrings.entry(entry.slug, 'agree.$i', entry.step5Comparison.agree[i])].join(' | ')}')
      ..writeln('${AppStrings.t('differ_title')}: ${[for (var i = 0; i < entry.step5Comparison.differ.length; i++) CuratedStrings.entry(entry.slug, 'differ.$i', entry.step5Comparison.differ[i])].join(' | ')}')
      ..writeln()
      ..writeln('6. WHAT THIS MEANS FOR YOU & LESSONS')
      ..writeln([for (var i = 0; i < entry.step6Reflection.paragraphs.length; i++) CuratedStrings.entry(entry.slug, 'reflection.$i', entry.step6Reflection.paragraphs[i])].join('\n\n'));
    for (var i = 0; i < entry.lessons.length; i++) {
      buf.writeln('- ${CuratedStrings.entry(entry.slug, 'lesson.$i', entry.lessons[i].text)} (${entry.lessons[i].sourceTafsirs})');
    }
    buf
      ..writeln()
      ..writeln('7. THINK ABOUT IT')
      ..writeln(CuratedStrings.entry(entry.slug, 'closing', entry.step7ClosingQuestion.question));

    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.t('print_copied')),
        ),
      );
    }
  }

  void _jumpToStep(int index) {
    final ctx = _stepKeys[index].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  String _certaintyLabel(String raw) => switch (raw) {
        'established' => AppStrings.t('certainty_established'),
        'majority-view' => AppStrings.t('certainty_majority'),
        'reported-context' => AppStrings.t('certainty_reported'),
        _ => AppStrings.t('certainty_uncertain'),
      };

  @override
  Widget build(BuildContext context) {
    updatePageMeta(lang: AppStrings.locale, rtl: AppStrings.isRtl, title: '${CuratedStrings.t('entry.${widget.entry.slug}.headline', widget.entry.step1Question.headline)} · ${widget.entry.reference}', description: CuratedStrings.entry(widget.entry.slug, 'meta', widget.entry.metaDescription));
    final entry = widget.entry;
    final controller = widget.controller;
    final isBookmarked = controller.bookmarkedSlugs.contains(entry.slug);
    final isRead = controller.readSlugs.contains(entry.slug);
    final neighbors = controller.neighbors(entry.slug);

    final stepLabels = [
      for (var i = 1; i <= 7; i++) AppStrings.t('step_short_$i'),
    ];

    return SingleChildScrollView(
      controller: _scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Deep green header band
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.pine950, AppColors.pine900],
              ),
              border: Border(
                bottom: BorderSide(color: Color(0x38A9CBB4)),
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 34),
            child: ContentContainer(
              maxWidth: 820,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      TextButton.icon(
                        onPressed: widget.onBackToArchive,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.onPineSoft,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                        icon: const Icon(Icons.arrow_back_rounded, size: 17),
                        label: Text(AppStrings.t('nav_archive')),
                      ),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          TextButton.icon(
                            onPressed: () => showReportErrorDialog(
                              context,
                              controller: controller,
                              pageOrSlug: 'ayat/${entry.slug}',
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.onPineSoft,
                            ),
                            icon: const Icon(Icons.flag_outlined, size: 17),
                            label: Text(AppStrings.t('report_short')),
                          ),
                          TextButton.icon(
                            onPressed: () => _copyPrintableSummary(entry),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.onPineSoft,
                            ),
                            icon: const Icon(Icons.print_outlined, size: 17),
                            label: Text(AppStrings.t('print')),
                          ),
                          TextButton.icon(
                            onPressed: () => shareAyatCard(context, entry),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.onPineSoft,
                            ),
                            icon: const Icon(Icons.share_outlined, size: 17),
                            label: Text(AppStrings.t('share')),
                          ),
                          TextButton.icon(
                            onPressed: () =>
                                controller.toggleBookmark(entry.slug),
                            style: TextButton.styleFrom(
                              foregroundColor: isBookmarked
                                  ? AppColors.sage300
                                  : AppColors.onPineSoft,
                            ),
                            icon: Icon(
                              isBookmarked
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              size: 18,
                            ),
                            label: Text(isBookmarked ? AppStrings.t('saved') : AppStrings.t('save')),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => controller.toggleRead(entry.slug),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: isRead
                                  ? AppColors.pine950
                                  : AppColors.onPine,
                              backgroundColor: isRead
                                  ? AppColors.sage300
                                  : Colors.transparent,
                              side: BorderSide(
                                color: isRead
                                    ? AppColors.sage300
                                    : const Color(0x55CDE3D2),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            icon: Icon(
                              isRead
                                  ? Icons.check_circle_rounded
                                  : Icons.check_circle_outline_rounded,
                              size: 16,
                            ),
                            label: Text(
                              isRead ? AppStrings.t('read_done') : AppStrings.t('mark_read'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${entry.displayOrderLabel} · ${AppStrings.t('tafsirs_checked', {'count': entry.verifiedTafsirCount})}',
                    style: AppTextStyles.body(13.5, color: AppColors.sage300, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    CuratedStrings.t('entry.${entry.slug}.headline', entry.step1Question.headline),
                    style: AppTextStyles.display(
                      38,
                      color: AppColors.onPine,
                      height: 1.12,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    entry.reference,
                    style: AppTextStyles.body(
                      15,
                      color: AppColors.sage300,
                      weight: FontWeight.w500,
                    ),
                  ),
                  if (entry.revelationOrderNote.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      entry.revelationOrderNote,
                      style: AppTextStyles.body(
                        13,
                        color: AppColors.onPineSoft,
                        height: 1.5,
                      ),
                    ),
                  ],
                  if (AppStrings.locale != 'en') ...[
                    const SizedBox(height: 12),
                    Text(
                      AppStrings.t('english_fallback_note'),
                      style: AppTextStyles.body(13.5, color: AppColors.onPineSoft, weight: FontWeight.w600),
                    ),
                  ],
                ],
              ),
            ),
          ),
          // Step jump strip
          Container(
            color: AppColors.adaptiveWarm(context),
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: ContentContainer(
              maxWidth: 820,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 760 ? 7 : constraints.maxWidth >= 560 ? 4 : constraints.maxWidth >= 360 ? 3 : 2;
                  const spacing = 8.0;
                  final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: List.generate(
                      stepLabels.length,
                      (i) => SizedBox(
                        width: w,
                        child: OutlinedButton(
                          onPressed: () => _jumpToStep(i),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: AppColors.adaptiveSurface(context),
                            foregroundColor: AppColors.adaptiveHeading(context),
                            side: BorderSide(color: AppColors.adaptiveBorder(context)),
                            minimumSize: const Size(0, 52),
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: Text(stepLabels[i], maxLines: 2, textAlign: TextAlign.center, style: AppTextStyles.body(13.5, color: AppColors.adaptiveHeading(context), weight: FontWeight.w600, height: 1.25)),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          // Optional Facebook companion photo if attached
          if (entry.facebook.photo != null &&
              entry.facebook.photo!.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 28),
              child: ContentContainer(
                maxWidth: 820,
                // Smaller photo at the side, below the headline.
                // At 380 centred it dominated the top of the page
                // and repeated the headline a third time at full
                // size. Wide screens sit it beside its caption,
                // narrow screens keep it left at 260.
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final caption = entry.facebook.photoAlt.trim().isEmpty
                        ? const SizedBox.shrink()
                        : Text(
                            entry.facebook.photoAlt,
                            style: AppTextStyles.body(
                              13.5,
                              color: AppColors.adaptiveInkSoft(context),
                              height: 1.5,
                            ),
                          );
                    final photo = EntryPhoto(
                      photo: entry.facebook.photo!,
                      alt: entry.facebook.photoAlt,
                      borderRadius: 14,
                      maxWidth: 260,
                      alignment: Alignment.centerLeft,
                    );
                    if (constraints.maxWidth >= 720) {
                      // Balance the row. Photo left, and the right
                      // side carries the caption plus the ayat facts,
                      // so no empty beige half is left beside it.
                      // Stretch both sides to the photo height and
                      // spread the facts top to bottom, so the
                      // lower right never sits empty beside it.
                      return IntrinsicHeight(
                        child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(width: 260, child: photo),
                          const SizedBox(width: 24),
                          Expanded(
                            child: Column(
                              key: const Key('ayat-photo-info'),
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                caption,
                                const SizedBox(height: 16),
                                Text(
                                  entry.reference,
                                  style: AppTextStyles.display(
                                    24,
                                    color: AppColors.adaptiveHeading(context),
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${entry.topic} · ${entry.statusLabel}',
                                  style: AppTextStyles.body(
                                    14.5,
                                    color: AppColors.adaptiveInkSoft(context),
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (final t in entry.topics.take(4))
                                      Chip(
                                        label: Text(t),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                  ],
                                ),
                                  ],
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: Container(
                                    key: const Key('ayat-photo-facts'),
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: AppColors.pine900,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Wrap(
                                      spacing: 18,
                                      runSpacing: 8,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.verified_outlined, size: 18, color: AppColors.sage300),
                                            const SizedBox(width: 8),
                                            Text(
                                              AppStrings.t('tafsirs_checked', {'count': entry.verifiedTafsirCount}),
                                              style: AppTextStyles.body(14, color: AppColors.onPine, weight: FontWeight.w600),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.lightbulb_outline_rounded, size: 18, color: AppColors.sage300),
                                            const SizedBox(width: 8),
                                            Text(
                                              '${AppStrings.t('lessons_title')} · ${entry.lessons.length}',
                                              style: AppTextStyles.body(14, color: AppColors.onPine, weight: FontWeight.w600),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        ),
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        photo,
                        const SizedBox(height: 10),
                        caption,
                      ],
                    );
                  },
                ),
              ),
            ),
          // STEP 1, The Question
          _StepWrapper(
            key: _stepKeys[0],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StepSectionHeading(number: 1, title: AppStrings.t('step_1')),
                const SizedBox(height: 18),
                // The headline already stands in the hero above and
                // in the post photo. Repeating it here made the same
                // words appear three times before the hook.
                Text(
                  CuratedStrings.entry(entry.slug, 'hook', entry.step1Question.hook),
                  style: AppTextStyles.body(
                    16,
                    color: AppColors.adaptiveInkSoft(context),
                  ),
                ),
              ],
            ),
          ),
          // STEP 2, The Ayat
          _StepWrapper(
            key: _stepKeys[1],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StepSectionHeading(number: 2, title: AppStrings.t('step_2')),
                const SizedBox(height: 14),
                // Chips wrap to the next line at large text sizes,
                // a segmented bar would cut the words off.
                // Real buttons, not chips: a chip tap could look dead
                // when its selected colour matched the page. Each
                // button is a full 48px target with a clear filled
                // deep green selected state and a stable key.
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (value, label) in [
                      (0, AppStrings.t('arabic_translation')),
                      (1, AppStrings.t('transliteration')),
                      (2, AppStrings.t('word_by_word')),
                    ])
                      Semantics(
                        button: true,
                        selected: _ayatViewTab == value,
                        child: OutlinedButton(
                          key: Key('ayat-view-tab-$value'),
                          onPressed: () =>
                              setState(() => _ayatViewTab = value),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            backgroundColor: _ayatViewTab == value
                                ? AppColors.pine900
                                : AppColors.adaptiveSurface(context),
                            foregroundColor: _ayatViewTab == value
                                ? AppColors.onPine
                                : AppColors.adaptiveHeading(context),
                            side: BorderSide(
                              color: _ayatViewTab == value
                                  ? AppColors.pine900
                                  : AppColors.adaptiveBorder(context),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            label,
                            style: AppTextStyles.body(
                              14,
                              color: _ayatViewTab == value
                                  ? AppColors.onPine
                                  : AppColors.adaptiveHeading(context),
                              weight: FontWeight.w700,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_ayatViewTab == 2)
                  Builder(
                    builder: (context) {
                      final words = WordByWord.bySlug[entry.slug];
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.adaptiveWarm(context),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.adaptiveBorder(context)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.t('word_by_word'),
                              style: AppTextStyles.display(
                                24,
                                color: AppColors.adaptiveHeading(context),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              words == null
                                  ? AppStrings.t('word_by_word_missing')
                                  : AppStrings.t('word_by_word_intro'),
                              style: AppTextStyles.body(
                                14,
                                color: AppColors.adaptiveInkSoft(context),
                              ),
                            ),
                            if (words != null) ...[
                              const SizedBox(height: 8),
                              // Ruled rows, not uniform tiles: the
                              // meaning leads, then how it sounds,
                              // then the root. Arabic sits at the
                              // right, where Arabic reading begins,
                              // with a small number for the order.
                              for (var wi = 0; wi < words.length; wi++) ...[
                                if (wi > 0)
                                  Divider(height: 1, color: AppColors.adaptiveBorder(context)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 26,
                                        height: 26,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppColors.sageTint,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text('${wi + 1}', style: AppTextStyles.body(13.5, color: AppColors.adaptiveAccent(context), weight: FontWeight.w700, height: 1.2)),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(words[wi].meaning, style: AppTextStyles.body(15.5, color: AppColors.adaptiveInk(context), weight: FontWeight.w700, height: 1.35)),
                                            const SizedBox(height: 2),
                                            Text(words[wi].translit, style: AppTextStyles.body(13.5, color: AppColors.adaptiveAccent(context), weight: FontWeight.w600, style: FontStyle.italic, height: 1.35)),
                                            if (words[wi].root.isNotEmpty)
                                              Text(AppStrings.t('root_label', {'root': words[wi].root}), style: AppTextStyles.body(13.5, color: AppColors.adaptiveInkSoft(context), height: 1.45)),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      SizedBox(
                                        width: 118,
                                        child: Text(
                                          words[wi].arabic,
                                          textDirection: TextDirection.rtl,
                                          textAlign: TextAlign.right,
                                          // Dark pine on ivory, ivory on dark:
                                          // the arabic() default is ivory and
                                          // vanished on the light card.
                                          style: AppTextStyles.arabic(30, color: AppColors.adaptiveHeading(context), weight: FontWeight.w600, height: 1.8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ],
                        ),
                      );
                    },
                  )
                else if (_ayatViewTab == 1)
                  Container(
                    padding: const EdgeInsets.all(26),
                    decoration: BoxDecoration(
                      color: AppColors.pine900,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.onPineBorder),
                    ),
                    child: Column(
                      children: [
                        Text(
                          AppStrings.t('how_it_sounds'),
                          style: AppTextStyles.eyebrow(color: AppColors.sage300),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          entry.step2Ayat.transliteration ??
                              AppStrings.t('transliteration_pending'),
                          textAlign: TextAlign.center,
                          style: AppTextStyles.display(
                            25,
                            color: AppColors.onPine,
                            style: FontStyle.italic,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '“${AppStrings.ayatTranslation(entry.slug)?.text ?? entry.step2Ayat.translation}”',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.body(
                            15,
                            color: AppColors.sage300,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 34,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.pine900,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.onPineBorder),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x3006231A),
                          blurRadius: 30,
                          offset: Offset(0, 14),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(
                            entry.step2Ayat.arabic,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.arabic(
                              44,
                              color: AppColors.onPine,
                              height: 2.3,
                            ),
                          ),
                        ),
                        if (entry.step2Ayat.transliteration != null) ...[
                          const SizedBox(height: 14),
                          Text(
                            entry.step2Ayat.transliteration!,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body(
                              15,
                              color: AppColors.onPineSoft,
                              style: FontStyle.italic,
                              height: 1.55,
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        Text(
                          '“${AppStrings.ayatTranslation(entry.slug)?.text ?? entry.step2Ayat.translation}”',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.display(
                            25,
                            color: AppColors.sage300,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          '${entry.step2Ayat.reference} · ${AppStrings.ayatTranslation(entry.slug)?.source ?? entry.step2Ayat.translationSource}',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.body(
                            13.5,
                            color: AppColors.onPineSoft,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (entry.step2Ayat.readingNote.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.adaptiveWarm(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.adaptiveBorder(context),
                      ),
                    ),
                    child: Text(
                      CuratedStrings.entry(entry.slug, 'readingNote', entry.step2Ayat.readingNote),
                      style: AppTextStyles.body(
                        14.5,
                        color: AppColors.adaptiveInkSoft(context),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.adaptiveSurface(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.adaptiveBorder(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.volume_up_outlined,
                            size: 20,
                            color: AppColors.adaptiveAccent(context),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                            AppStrings.t('listen_reciter'),
                            style: AppTextStyles.body(
                              13.5,
                              color: AppColors.adaptiveInkSoft(context),
                            ),
                            ),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (final speed in [0.75, 1.0, 1.25])
                            ChoiceChip(
                              showCheckmark: false,
                              label: Text('${speed}x'),
                              selected: _audioSpeed == speed,
                              onSelected: (_) {
                                setState(() => _audioSpeed = speed);
                                _player.setSpeed(speed);
                              },
                            ),
                          FilledButton.icon(
                            key: const Key('ayat-audio-play'),
                            onPressed: () async {
                              final url = entry.audioRecitationUrl ??
                                  ayatAudioUrl(
                                    entry.surahNumber,
                                    entry.ayahNumber,
                                  );
                              _player.onEnded = () {
                                if (mounted) {
                                  setState(() => _playing = false);
                                }
                              };
                              _player.onProgress = (position, duration) {
                                if (mounted) {
                                  setState(() {
                                    _audioPosition = position;
                                    _audioDuration = duration;
                                  });
                                }
                              };
                              final ok = await _player.toggle(
                                url,
                                _audioSpeed,
                              );
                              if (!mounted) return;
                              if (ok) {
                                setState(() => _playing = _player.playing);
                              } else {
                                await openExternalUrl(context, url);
                              }
                            },
                            icon: Icon(
                              _playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 18,
                            ),
                            label: Text(_playing ? AppStrings.t('pause') : AppStrings.t('play')),
                          ),
                        ],
                      ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            formatAudioTime(_audioPosition),
                            style: AppTextStyles.body(
                              12.5,
                              color: AppColors.adaptiveInkMuted(context),
                              weight: FontWeight.w600,
                            ),
                          ),
                          Expanded(
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(trackHeight: 4, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7), overlayShape: const RoundSliderOverlayShape(overlayRadius: 14)),
                              child: Slider(
                              key: const Key('ayat-audio-progress'),
                              value: _audioDuration == Duration.zero
                                  ? 0
                                  : (_audioPosition.inMilliseconds /
                                          _audioDuration.inMilliseconds)
                                      .clamp(0.0, 1.0).toDouble(),
                              onChanged: _audioDuration == Duration.zero
                                  ? null
                                  : (value) {
                                      _player.seekToFraction(value);
                                      setState(() {
                                        _audioPosition = Duration(
                                          milliseconds:
                                              (_audioDuration.inMilliseconds *
                                                      value)
                                                  .round(),
                                        );
                                      });
                                    },
                              semanticFormatterCallback: (value) =>
                                  'Audio position ${formatAudioTime(_audioPosition)} of ${_audioDuration == Duration.zero ? 'loading' : formatAudioTime(_audioDuration)}',
                              ),
                            ),
                          ),
                          Text(
                            _audioDuration == Duration.zero ? '--:--' : formatAudioTime(_audioDuration),
                            style: AppTextStyles.body(
                              12.5,
                              color: AppColors.adaptiveInkMuted(context),
                              weight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // STEP 3, The Context
          _StepWrapper(
            key: _stepKeys[2],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StepSectionHeading(number: 3, title: AppStrings.t('step_3')),
                const SizedBox(height: 18),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 600;
                    final periodCard = _ContextMetaBox(
                      label: AppStrings.t('context_when_where'),
                      value: CuratedStrings.entry(entry.slug, 'period', entry.step3Context.period),
                      badge: _certaintyLabel(
                        entry.step3Context.periodCertainty,
                      ),
                      uncertain:
                          entry.step3Context.periodCertainty == 'uncertain',
                    );
                    final reasonCard = _ContextMetaBox(
                      label: AppStrings.t('context_reason'),
                      value: _certaintyLabel(
                        entry.step3Context.reasonCertainty,
                      ),
                      badge: entry.step3Context.reasonCertainty == 'uncertain'
                          ? AppStrings.t('no_single_incident')
                          : AppStrings.t('see_historical_note'),
                      uncertain:
                          entry.step3Context.reasonCertainty == 'uncertain',
                    );
                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: periodCard),
                          const SizedBox(width: 14),
                          Expanded(child: reasonCard),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        periodCard,
                        const SizedBox(height: 12),
                        reasonCard,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                Text(
                  CuratedStrings.entry(entry.slug, 'context', entry.step3Context.summary),
                  style: AppTextStyles.body(
                    15.5,
                    color: AppColors.adaptiveInkSoft(context),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  CuratedStrings.entry(entry.slug, 'reason', entry.step3Context.reasonForRevelation),
                  style: AppTextStyles.body(
                    15.5,
                    color: AppColors.adaptiveInkSoft(context),
                  ),
                ),
                if (entry.step3Context.sources.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: entry.step3Context.sources
                        .map(
                          (s) => InkWell(
                            onTap: () => openExternalUrl(context, s.url),
                            child: Text(
                              s.label,
                              style: AppTextStyles.body(
                                13,
                                color: AppColors.adaptiveAccent(context),
                                weight: FontWeight.w600,
                              ).copyWith(
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
          // STEP 4, Five Tafsirs
          _StepWrapper(
            key: _stepKeys[3],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 300),
                      child: StepSectionHeading(
                        number: 4,
                        title: AppStrings.t('step_4'),
                      ),
                    ),
                    SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(value: false, label: Text(AppStrings.t('cards'))),
                        ButtonSegment(value: true, label: Text(AppStrings.t('compare_view'))),
                      ],
                      selected: {_compareView},
                      showSelectedIcon: false,
                      onSelectionChanged: (v) => setState(() => _compareView = v.first),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.t('tafsir_intro'),
                  style: AppTextStyles.body(14.5, color: AppColors.adaptiveInkSoft(context)),
                ),
                const SizedBox(height: 20),
                if (_compareView)
                  Column(
                    key: const Key('tafsir-compare-table'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        color: AppColors.adaptiveWarm(context),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 150,
                              child: Text(
                                AppStrings.t('step_4'),
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            SizedBox(
                              width: 110,
                              child: Text(
                                AppStrings.t('status'),
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                AppStrings.t('core_summary_citation'),
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),
                      for (final t in entry.step4Tafsirs)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: AppColors.adaptiveBorder(context),
                              ),
                            ),
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final summary = ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 680),
                                child: Text(
                                  '${_localizedTafsir(entry, t)}\n${AppStrings.t('source_label', {'source': t.citation})}',
                                  style: AppTextStyles.body(
                                    15,
                                    height: 1.7,
                                    color:
                                        AppColors.adaptiveInkSoft(context),
                                  ),
                                ),
                              );
                              final badge = t.isPending
                                  ? StatusBadge(
                                      label: AppStrings.t('pending'),
                                      tone: BadgeTone.pending,
                                    )
                                  : const SizedBox.shrink();
                              if (constraints.maxWidth < 560) {
                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 10,
                                      runSpacing: 6,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          t.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                          ),
                                        ),
                                        badge,
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    summary,
                                  ],
                                );
                              }
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: MediaQuery.sizeOf(context).width < 420 ? 132 : 150,
                                    child: Text(
                                      t.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 110, child: badge),
                                  Expanded(child: summary),
                                ],
                              );
                            },
                          ),
                        ),
                    ],
                  )
                else
                  for (var i = 0; i < entry.step4Tafsirs.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _TafsirCard(
                        tafsir: entry.step4Tafsirs[i],
                        summary: _localizedTafsir(
                          entry,
                          entry.step4Tafsirs[i],
                        ),
                        index: i,
                        total: entry.step4Tafsirs.length,
                      ),
                    ),
              ],
            ),
          ),
          // STEP 5, Where They Agree and Differ
          _StepWrapper(
            key: _stepKeys[4],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StepSectionHeading(
                  number: 5,
                  title: AppStrings.t('step_5'),
                ),
                const SizedBox(height: 18),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 620;
                    final agreeBox = _ComparisonBox(
                      title: AppStrings.t('agree_title'),
                      items: [for (var i = 0; i < entry.step5Comparison.agree.length; i++) CuratedStrings.entry(entry.slug, 'agree.$i', entry.step5Comparison.agree[i])],
                    );
                    final differBox = _ComparisonBox(
                      title: AppStrings.t('differ_title'),
                      items: [for (var i = 0; i < entry.step5Comparison.differ.length; i++) CuratedStrings.entry(entry.slug, 'differ.$i', entry.step5Comparison.differ[i])],
                    );
                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: agreeBox),
                          const SizedBox(width: 14),
                          Expanded(child: differBox),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        agreeBox,
                        const SizedBox(height: 14),
                        differBox,
                      ],
                    );
                  },
                ),
                if (entry.step5Comparison.note.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.adaptiveWarm(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.adaptiveBorder(context)),
                    ),
                    child: Text(
                      CuratedStrings.entry(entry.slug, 'compareNote', entry.step5Comparison.note),
                      style: AppTextStyles.body(13.5, color: AppColors.adaptiveInkSoft(context)),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // STEP 6, What This Means For You + Lessons from this Ayat
          _StepWrapper(
            key: _stepKeys[5],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StepSectionHeading(
                  number: 6,
                  title: AppStrings.t('step_6'),
                ),
                const SizedBox(height: 16),
                ...entry.step6Reflection.paragraphs.asMap().entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(
                      CuratedStrings.entry(entry.slug, 'reflection.${e.key}', e.value),
                      style: AppTextStyles.body(
                        16,
                        color: AppColors.adaptiveInkSoft(context),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Distinct Lessons from this Ayat card (3-5 short bullets from researched tafsirs only)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.adaptiveSurface(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.adaptiveBorder(context)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A06231A),
                        blurRadius: 18,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.t('lessons_title'),
                        style: AppTextStyles.display(
                          25,
                          color: AppColors.adaptiveHeading(context),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppStrings.t('lessons_intro'),
                        style: AppTextStyles.body(
                          13,
                          color: AppColors.adaptiveInkMuted(context),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...entry.lessons.asMap().entries.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsetsDirectional.only(top: 8, end: 12),
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.sage500,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      CuratedStrings.entry(entry.slug, 'lesson.${e.key}', e.value.text),
                                      style: AppTextStyles.body(
                                        15,
                                        color: AppColors.adaptiveInk(context),
                                        height: 1.55,
                                      ),
                                    ),
                                    if (e.value.sourceTafsirs.isNotEmpty)
                                      Text(
                                        AppStrings.t('source_label', {'source': e.value.sourceTafsirs}),
                                        style: AppTextStyles.body(
                                          12,
                                          color: AppColors.adaptiveInkMuted(context),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // STEP 7, Think About It + Facebook Companion + Prev/Next
          _StepWrapper(
            key: _stepKeys[6],
            showBorder: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StepSectionHeading(number: 7, title: AppStrings.t('step_7')),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 26,
                    vertical: 34,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.pine900,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.onPineBorder),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x3006231A),
                        blurRadius: 30,
                        offset: Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        CuratedStrings.entry(entry.slug, 'closing', entry.step7ClosingQuestion.question),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.display(
                          27,
                          color: AppColors.onPine,
                          style: FontStyle.italic,
                          height: 1.32,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        CuratedStrings.entry(entry.slug, 'invitation', entry.step7ClosingQuestion.invitation),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body(
                          14.5,
                          color: AppColors.sage300,
                        ),
                      ),
                      const SizedBox(height: 20),
                      OutlinedButton.icon(
                        onPressed: () => controller.markRead(entry.slug),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isRead
                              ? AppColors.pine950
                              : AppColors.onPine,
                          backgroundColor: isRead
                              ? AppColors.sage300
                              : Colors.transparent,
                          side: const BorderSide(color: Color(0x66CDE3D2)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: Icon(
                          isRead
                              ? Icons.check_circle_rounded
                              : Icons.done_rounded,
                          size: 17,
                        ),
                        label: Text(
                          isRead
                              ? AppStrings.t('saved_progress')
                              : AppStrings.t('mark_ayat_read'),
                        ),
                      ),
                    ],
                  ),
                ),
                if (entry.facebook.postUrl != null) ...[
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.adaptiveWarm(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.adaptiveBorder(context)),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        Text(
                          AppStrings.t('facebook_post_note'),
                          style: AppTextStyles.body(
                            14,
                            color: AppColors.adaptiveInkSoft(context),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => openExternalUrl(
                            context,
                            entry.facebook.postUrl!,
                          ),
                          icon: const Icon(Icons.open_in_new_rounded, size: 16),
                          label: Text(AppStrings.t('view_facebook_post')),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                // Related Ayat & Related Hadith (never invented)
                Container(
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    color: AppColors.adaptiveSurface(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.adaptiveBorder(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.t('related_title'),
                        style: AppTextStyles.display(
                          22,
                          color: AppColors.adaptiveHeading(context),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (entry.relatedAyatRefs.isEmpty &&
                          entry.relatedHadiths.isEmpty)
                        Text(
                          AppStrings.t('related_empty'),
                          style: AppTextStyles.body(
                            13.5,
                            color: AppColors.adaptiveInkMuted(context),
                          ),
                        )
                      else ...[
                        if (entry.relatedAyatRefs.isNotEmpty)
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: entry.relatedAyatRefs
                                .map((r) => Chip(label: Text(AppStrings.t('quran_ref', {'ref': r}))))
                                .toList(),
                          ),
                        ...entry.relatedHadiths.map(
                          (h) => Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(
                              '“${h.text}”, ${h.source} (${h.grade})',
                              style: AppTextStyles.body(
                                13.5,
                                color: AppColors.adaptiveInkSoft(context),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Bookmark Collections & Personal Notes
                Container(
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    color: AppColors.adaptiveSurface(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.adaptiveBorder(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.t('collection_notes_title'),
                        style: AppTextStyles.display(
                          22,
                          color: AppColors.adaptiveHeading(context),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: controller.bookmarkCollections.keys.map((col) {
                          final inCol = (controller.bookmarkCollections[col] ??
                                  const [])
                              .contains(entry.slug);
                          final dark = AppColors.isDark(context);
                          return FilterChip(
                            key: Key('collection-chip-$col'),
                            // Stored key stays English, words on
                            // screen follow the reader language.
                            label: Text(AppStrings.collectionLabel(col)),
                            selected: inCol,
                            backgroundColor:
                                dark ? AppColors.pine800 : AppColors.ivoryWarm,
                            selectedColor:
                                dark ? AppColors.sage300 : AppColors.pine900,
                            checkmarkColor:
                                dark ? AppColors.pine950 : AppColors.onPine,
                            side: BorderSide(
                              color: dark
                                  ? AppColors.sage400
                                  : AppColors.sage700,
                              width: 1.4,
                            ),
                            labelStyle: AppTextStyles.body(
                              13.5,
                              color: inCol
                                  ? (dark
                                      ? AppColors.pine950
                                      : AppColors.onPine)
                                  : (dark
                                      ? AppColors.onPine
                                      : AppColors.ink),
                              weight: FontWeight.w600,
                              height: 1.2,
                            ),
                            onSelected: (_) =>
                                controller.toggleCollectionMembership(
                              col,
                              entry.slug,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        AppStrings.t('personal_note_label'),
                        style: AppTextStyles.body(
                          13.5,
                          color: AppColors.adaptiveHeading(context),
                          weight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _noteCtrl,
                        maxLines: 3,
                        textInputAction: TextInputAction.done,
                        keyboardType: TextInputType.multiline,
                        decoration: InputDecoration(
                          hintText: AppStrings.t('personal_note_hint'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await controller.savePersonalNote(
                              entry.slug,
                              _noteCtrl.text,
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(AppStrings.t('personal_note_saved')),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.save_outlined, size: 16),
                          label: Text(AppStrings.t('save_note')),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                // Prev / Next links
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 560;
                    final prevCard = _PagerCard(
                      label: AppStrings.t('previous_ayat'),
                      entry: neighbors.prev,
                      alignEnd: false,
                      onTap: neighbors.prev == null
                          ? null
                          : () => widget.onSelectAyat(neighbors.prev!),
                    );
                    final nextCard = _PagerCard(
                      label: AppStrings.t('next_ayat'),
                      entry: neighbors.next,
                      alignEnd: wide,
                      onTap: neighbors.next == null
                          ? null
                          : () => widget.onSelectAyat(neighbors.next!),
                    );
                    if (wide) {
                      return Row(
                        children: [
                          Expanded(child: prevCard),
                          const SizedBox(width: 14),
                          Expanded(child: nextCard),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        prevCard,
                        const SizedBox(height: 12),
                        nextCard,
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const SiteFooter(),
        ],
      ),
    );
  }
}

class _StepWrapper extends StatelessWidget {
  const _StepWrapper({
    super.key,
    required this.child,
    this.showBorder = true,
  });

  final Widget child;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: showBorder
          ? const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            )
          : null,
      padding: const EdgeInsets.symmetric(vertical: 38),
      child: ContentContainer(maxWidth: 820, child: child),
    );
  }
}

class _ContextMetaBox extends StatelessWidget {
  const _ContextMetaBox({
    required this.label,
    required this.value,
    required this.badge,
    required this.uncertain,
  });

  final String label;
  final String value;
  final String badge;
  final bool uncertain;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.adaptiveSurface(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.adaptiveBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.body(
              11,
              color: AppColors.adaptiveInkMuted(context),
              weight: FontWeight.w600,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTextStyles.body(
              14.5,
              color: AppColors.adaptiveHeading(context),
              weight: FontWeight.w500,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 10),
          StatusBadge(
            label: badge,
            tone: uncertain ? BadgeTone.pending : BadgeTone.draft,
          ),
        ],
      ),
    );
  }
}

class _TafsirCard extends StatelessWidget {
  const _TafsirCard({
    required this.tafsir,
    required this.summary,
    required this.index,
    required this.total,
  });

  final TafsirCitation tafsir;

  /// Summary in the reader language, wired by the caller through
  /// _localizedTafsir. Never the raw English tafsir.summary here,
  /// or Bangla, Urdu, Hindi and Spanish readers see English cards
  /// while the compare table shows their language.
  final String summary;
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    final isPending = tafsir.isPending;
    // Editorial ruled passage, never a box.
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 4, 6),
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(
            color: AppColors.adaptiveAccent(context),
            width: 2.5,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tafsir.name,
                      style: AppTextStyles.display(
                        24,
                        color: AppColors.adaptiveHeading(context),
                        weight: FontWeight.w600,
                      ),
                    ),
              const SizedBox(height: 2),
              Text(
                '${tafsir.author} · ${tafsir.era}',
                style: AppTextStyles.body(
                  14,
                  color: AppColors.adaptiveInkSoft(context),
                  weight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.t(tafsir.textKindLabelKey),
                style: AppTextStyles.body(
                  13.5,
                  color: AppColors.adaptiveAccent(context),
                  weight: FontWeight.w700,
                  height: 1.45,
                ),
              ),
              if (isPending) ...[
                const SizedBox(height: 8),
                StatusBadge(label: AppStrings.t('research_pending'), tone: BadgeTone.pending),
              ],
            ],
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(
              summary,
              style: AppTextStyles.body(
                15.5,
                color: isPending
                    ? AppColors.adaptiveInkMuted(context)
                    : AppColors.adaptiveInkSoft(context),
                style: isPending ? FontStyle.italic : FontStyle.normal,
                height: 1.75,
              ),
            ),
          ),
          if (tafsir.quotedPhrase != null && tafsir.quotedPhrase!.isNotEmpty)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.adaptiveWarm(context),
                borderRadius: BorderRadius.circular(6),
                border: const BorderDirectional(
                  start: BorderSide(color: AppColors.sage500, width: 2.5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.t('tafsir_text_exact'),
                    style: AppTextStyles.body(12.5, color: AppColors.adaptiveAccent(context), weight: FontWeight.w700, height: 1.4),
                  ),
                  const SizedBox(height: 4),
                  Text(
                tafsir.quotedPhrase!,
                style: AppTextStyles.display(
                  19,
                  color: AppColors.adaptiveHeading(context),
                  style: FontStyle.italic,
                  height: 1.3,
                ),
                  ),
                ],
              ),
            ),
          Divider(height: 22, color: AppColors.adaptiveBorder(context)),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              Text(
                tafsir.citation,
                style: AppTextStyles.body(
                  14.5,
                  color: AppColors.adaptiveInk(context),
                  weight: FontWeight.w600,
                ),
              ),
              if (tafsir.sourceUrl != null && tafsir.sourceUrl!.isNotEmpty)
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => openExternalUrl(context, tafsir.sourceUrl!),
                  child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 44), child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                        AppStrings.t('open_source'),
                        style: AppTextStyles.body(
                          14.5,
                          color: AppColors.adaptiveAccent(context),
                          weight: FontWeight.w600,
                        ).copyWith(decoration: TextDecoration.underline),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.open_in_new_rounded,
                        size: 15,
                        color: AppColors.adaptiveAccent(context),
                      ),
                    ],
                  )),
                ),
            ],
          ),
          if (tafsir.sourceNote.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              tafsir.sourceNote,
              style: AppTextStyles.body(
                13,
                color: AppColors.adaptiveInkSoft(context),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ComparisonBox extends StatelessWidget {
  const _ComparisonBox({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.adaptiveSurface(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.adaptiveBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.display(
              23,
              color: AppColors.adaptiveHeading(context),
            ),
          ),
          const SizedBox(height: 12),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsetsDirectional.only(top: 8, end: 12),
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: AppColors.adaptiveAccent(context),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item,
                      style: AppTextStyles.body(
                        14.5,
                        color: AppColors.adaptiveInkSoft(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PagerCard extends StatelessWidget {
  const _PagerCard({
    required this.label,
    required this.entry,
    required this.alignEnd,
    this.onTap,
  });

  final String label;
  final AyatEntry? entry;
  final bool alignEnd;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = entry != null && onTap != null;
    return Material(
      color: enabled
          ? AppColors.adaptiveSurface(context)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.adaptiveBorder(context),
            ),
          ),
          child: Column(
            crossAxisAlignment:
                alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.body(
                  11,
                  color: enabled
                      ? AppColors.adaptiveAccent(context)
                      : AppColors.adaptiveInkMuted(context),
                  weight: FontWeight.w600,
                  letterSpacing: 0.9,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                enabled
                    ? '${entry!.surahName} ${entry!.shortRef}, ${entry!.topic}'
                     : AppStrings.t('more_entries_soon'),
                textAlign: alignEnd ? TextAlign.end : TextAlign.start,
                style: AppTextStyles.display(
                  20,
                  color: enabled
                      ? AppColors.adaptiveHeading(context)
                      : AppColors.adaptiveInkMuted(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
