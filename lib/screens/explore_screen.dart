import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../l10n/curated_strings.dart';
import 'package:flutter/services.dart';

import '../config/app_config.dart';
import '../data/curated_guides.dart';
import '../models/ayat_entry.dart';
import '../models/reader_extras.dart';
import '../services/link_helper.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/report_error_dialog.dart';

/// Explore screen for curious non-Muslims:
/// - Feeling Finder (Anxious, Lonely, Grateful, Searching)
/// - Beginner Path (7 thematic opening questions)
/// - Guided Topic Journeys (Who is God, Jesus in Islam, Life After Death, Purpose of Life)
/// - Simple-English Glossary
/// - Common Q&A
/// - Courses, live classes, certificates, teacher dashboard structure
/// - Ask a Question form (dawah@mhr.bd + local/Appwrite inbox)
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.controller,
    required this.onOpenAyat,
  });

  final AppController controller;
  final ValueChanged<AyatEntry> onOpenAyat;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _questionCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _gratitudeCtrl = TextEditingController();
  final Map<int, int> _quizAnswers = {};
  bool _submitted = false;
  bool _showAllNames = false;
  bool _showMoreSections = false;
  final _scrollController = ScrollController();
  final _feelingsKey = GlobalKey();
  final _duasKey = GlobalKey();
  final _answersKey = GlobalKey();
  final _namesKey = GlobalKey();
  final _questionsKey = GlobalKey();
  final _topicsKey = GlobalKey();
  final _coursesKey = GlobalKey();

  void _jumpTo(GlobalKey key) {
    if (!_showMoreSections && key != _feelingsKey && key != _duasKey) {
      setState(() => _showMoreSections = true);
      WidgetsBinding.instance.addPostFrameCallback((_) => _jumpTo(key));
      return;
    }
    final ctx = key.currentContext;
    if (ctx != null) {
      // Land the section below the reserved Show fewer bar with
      // clear air above it, never flush against the bar edge
      // where the first card line reads as clipped.
      Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 450), curve: Curves.easeOut, alignment: 0.06);
    }
  }

  void _showFewer() {
    setState(() => _showMoreSections = false);
    // Land back at the duas, just above where Show all sits, so
    // folding the long stack never strands the reader mid page.
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpTo(_duasKey));
  }

  @override
  void dispose() {
    _questionCtrl.dispose();
    _emailCtrl.dispose();
    _gratitudeCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _submitQuestion() async {
    final text = _questionCtrl.text.trim();
    if (text.isEmpty) return;
    await widget.controller.submitQuestion(
      question: text,
      email: _emailCtrl.text,
    );
    setState(() {
      _questionCtrl.clear();
      _submitted = true;
    });
  }

  void _openFeelingDialog(FeelingGuide feeling) {
    final entry = widget.controller.findBySlug(feeling.ayatSlug);
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(CuratedStrings.t('feeling.${feeling.id}.label', feeling.label)),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                CuratedStrings.t('feeling.${feeling.id}.reflection', feeling.reflection),
                style: AppTextStyles.body(15, color: AppColors.adaptiveInkSoft(context)),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.pine900,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      feeling.ayatRef,
                      style: AppTextStyles.body(
                        14,
                        color: AppColors.onPineSoft,
                        weight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '“${AppStrings.ayatTranslation(feeling.ayatSlug)?.text ?? feeling.ayatQuote}”',
                      style: AppTextStyles.display(
                        20,
                        color: AppColors.onPine,
                        style: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(AppStrings.t('close')),
          ),
          if (entry != null)
            FilledButton.icon(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                widget.onOpenAyat(entry);
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.pine900,
                foregroundColor: AppColors.onPine,
              ),
              icon: const Icon(Icons.auto_stories_outlined, size: 17),
              label: Text(AppStrings.t('read_ayat')),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Reserved bar, never an overlay. When the long stack is open,
    // Show fewer sits in its own strip above the scroll area, so it
    // can never float over and hide card text while reading.
    return Column(
      children: [
        if (_showMoreSections)
          Container(
            key: const Key('explore-show-fewer-bar'),
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.adaptiveSurface(context),
              border: Border(
                bottom: BorderSide(color: AppColors.adaptiveBorder(context)),
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Center(
              child: FilledButton.icon(
                key: const Key('explore-show-fewer-top'),
                onPressed: _showFewer,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.pine900,
                  foregroundColor: AppColors.onPine,
                  elevation: 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                    side: const BorderSide(color: AppColors.sage400),
                  ),
                ),
                icon: const Icon(Icons.expand_less_rounded, size: 20),
                label: Text(AppStrings.t('show_fewer')),
              ),
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
          key: const Key('explore-scroll'),
          controller: _scrollController,
          // Scroll padding at the top, only while the reserved
          // Show fewer bar is present, so the first content
          // never sits flush under the bar.
          padding: EdgeInsets.only(top: _showMoreSections ? 24 : 0),
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.pine950, AppColors.pine900],
              ),
              border: Border(
                bottom: BorderSide(color: Color(0x33A9CBB4)),
              ),
            ),
            child: ContentContainer(
              maxWidth: 880,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
Text(
                    AppStrings.t('explore_hero_title'),
                    style: AppTextStyles.display(42, color: AppColors.onPine, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    AppStrings.t('explore_hero_body'),
                    style: AppTextStyles.body(15, color: AppColors.onPineSoft),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (label, key) in <(String, GlobalKey)>[
                        (AppStrings.t('chip_feelings'), _feelingsKey),
                        (AppStrings.t('chip_duas'), _duasKey),
                        (AppStrings.t('chip_answers'), _answersKey),
                        (AppStrings.t('names_of_allah'), _namesKey),
                        (AppStrings.t('chip_questions7'), _questionsKey),
                        (AppStrings.t('topics'), _topicsKey),
                        (AppStrings.t('courses'), _coursesKey),
                      ])
                        ActionChip(
                          key: Key('explore-jump-$label'),
                          label: Text(label),
                          labelStyle: AppTextStyles.body(13.5, color: AppColors.onPine, weight: FontWeight.w600),
                          backgroundColor: AppColors.pine800,
                          side: const BorderSide(color: AppColors.sage400),
                          onPressed: () => _jumpTo(key),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // 0. Feeling Finder, Anxious, Lonely, Grateful, Searching
          Container(
            padding: const EdgeInsets.symmetric(vertical: 22),
            child: ContentContainer(
              maxWidth: 880,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.t('explore_feelings_title'),
                    key: _feelingsKey,
                    style: AppTextStyles.display(30, color: AppColors.adaptiveHeading(context), weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.t('explore_feelings_body'),
                    style: AppTextStyles.body(14.5, color: AppColors.adaptiveInkSoft(context)),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 680 ? 4 : constraints.maxWidth >= 420 ? 2 : 1;
                      const spacing = 12.0;
                      final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
                      IconData iconFor(String id) => switch (id) {
                            'anxious' => Icons.air_outlined,
                            'lonely' => Icons.nights_stay_outlined,
                            'grateful' => Icons.wb_sunny_outlined,
                            _ => Icons.explore_outlined,
                          };
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: CuratedGuides.feelings
                            .map(
                              (f) => SizedBox(
                                width: w,
                                child: Material(
                                  color: AppColors.adaptiveSurface(context),
                                  borderRadius: BorderRadius.circular(14),
                                  child: Semantics(
                                    button: true,
                                    label: '${CuratedStrings.t('feeling.${f.id}.label', f.label)}. ${CuratedStrings.t('feeling.${f.id}.subtitle', f.subtitle)}',
                                    child: InkWell(
                                    onTap: () => _openFeelingDialog(f),
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      constraints: const BoxConstraints(minHeight: 132),
                                      padding: const EdgeInsets.all(18),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: AppColors.adaptiveBorder(context)),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 44, height: 44,
                                            decoration: const BoxDecoration(color: AppColors.sageTint, shape: BoxShape.circle),
                                            child: Icon(iconFor(f.id), size: 22, color: AppColors.adaptiveAccent(context)),
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            CuratedStrings.t('feeling.${f.id}.label', f.label),
                                            style: AppTextStyles.display(
                                              24,
                                              color: AppColors.adaptiveHeading(context),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            CuratedStrings.t('feeling.${f.id}.subtitle', f.subtitle),
                                            style: AppTextStyles.body(
                                              13,
                                              color: AppColors.adaptiveInkMuted(context),
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                AppStrings.t('tap_to_read'),
                                                style: AppTextStyles.body(
                                                  13,
                                                  color: AppColors.adaptiveAccent(context),
                                                  weight: FontWeight.w600,
                                                ),
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              Icon(
                                                Icons.arrow_forward_outlined,
                                                size: 16,
                                                color: AppColors.adaptiveAccent(context),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    ),
                                  ),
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
          // Duas, visible near the top so a visitor finds them at once.
          Container(
            key: const Key('explore-duas-section'),
            color: AppColors.pine900,
            padding: const EdgeInsets.symmetric(vertical: 22),
            child: ContentContainer(
              maxWidth: 880,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.t('duas'),
                    key: _duasKey,
                    style: AppTextStyles.display(32, color: AppColors.onPine, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.t('duas_body'),
                    style: AppTextStyles.body(15, color: AppColors.onPineSoft),
                  ),
                  const SizedBox(height: 18),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 680 ? 2 : 1;
                      const spacing = 14.0;
                      final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: CuratedGuides.duas.asMap().entries.map((de) { final d = de.value; final di = de.key;
                          final lines = d.note.split('\n');
                          return SizedBox(
                            width: w,
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.adaptiveSurface(context),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.borderStrong),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(CuratedStrings.t('dua.$di.title', d.title), style: AppTextStyles.display(23, color: AppColors.adaptiveHeading(context), weight: FontWeight.w600)),
                                  const SizedBox(height: 14),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      lines[0],
                                      textDirection: TextDirection.rtl,
                                      textAlign: TextAlign.right,
                                      style: AppTextStyles.arabic(27, color: AppColors.adaptiveHeading(context), height: 2.05),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(lines[1], key: Key('dua-transliteration'), style: AppTextStyles.body(15.5, color: AppColors.adaptiveHeading(context), weight: FontWeight.w600, style: FontStyle.italic, height: 1.55)),
                                  const SizedBox(height: 8),
                                  Text(CuratedStrings.t('dua.$di.meaning', lines[2]), style: AppTextStyles.body(15.5, color: AppColors.adaptiveInk(context))),
                                  const SizedBox(height: 14),
                                  Text(CuratedStrings.t('dua.$di.source', lines[3]), style: AppTextStyles.body(14, color: AppColors.adaptiveAccent(context), weight: FontWeight.w700)),
                                  if (d.pending) ...[
                                    const SizedBox(height: 10),
                                    StatusBadge(label: AppStrings.t('research_pending'), tone: BadgeTone.pending),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          if (!_showMoreSections)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: ContentContainer(
                maxWidth: 880,
                child: Center(
                  child: FilledButton.icon(
                    key: const Key('explore-show-more'),
                    onPressed: () => setState(() => _showMoreSections = true),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.pine900,
                      foregroundColor: AppColors.onPine,
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                    ),
                    icon: const Icon(Icons.expand_more_rounded, size: 20),
                    label: Text(AppStrings.t('show_all')),
                  ),
                ),
              ),
            )
          else ...[
          // 0.5 Misconceptions Library
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 22),
            child: ContentContainer(
              maxWidth: 880,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.t('answers_refs_title'),
                    key: _answersKey,
                    style: AppTextStyles.display(30, color: AppColors.adaptiveHeading(context), weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 680 ? 2 : 1;
                      const spacing = 14.0;
                      final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: CuratedGuides.misconceptions.asMap().entries.map((me) { final m = me.value; final mi = me.key;
                          final entry = m.ayatSlug == null
                              ? null
                              : widget.controller.findBySlug(m.ayatSlug!);
                          return SizedBox(
                            width: w,
                            child: Container(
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
                                    m.reference,
                                    style: AppTextStyles.body(
                                      12,
                                      color: AppColors.adaptiveAccent(context),
                                      weight: FontWeight.w700,
                                      letterSpacing: 0.1,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    CuratedStrings.t('misc.$mi.q', m.question),
                                    style: AppTextStyles.display(
                                      24,
                                      color: AppColors.adaptiveHeading(context),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    CuratedStrings.t('misc.$mi.a', m.answer),
                                    style: AppTextStyles.body(
                                      14,
                                      color: AppColors.adaptiveInkSoft(context),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  if (entry != null)
                                    FilledButton.icon(
                                      onPressed: () => widget.onOpenAyat(entry),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppColors.pine900,
                                        foregroundColor: AppColors.onPine,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                      icon: const Icon(
                                        Icons.auto_stories_outlined,
                                        size: 17,
                                      ),
                                      label: Text(AppStrings.t('read_ayat')),
                                    )
                                  else
                                    StatusBadge(
                                      label: AppStrings.t('coming_sequence'),
                                      tone: BadgeTone.pending,
                                    ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          // 0.75 Names of Allah, Dua Collection, Hadith of the Day
          Container(
            padding: const EdgeInsets.symmetric(vertical: 22),
            child: ContentContainer(
              maxWidth: 880,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.t('names_heading'),
                    key: _namesKey,
                    style: AppTextStyles.display(30, color: AppColors.adaptiveHeading(context), weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.t('names_note', {'count': CuratedGuides.namesOfAllah.where((n) => !n.pending).length}),
                    style: AppTextStyles.body(15, color: AppColors.adaptiveInkSoft(context)),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 680 ? 2 : 1;
                      const spacing = 12.0;
                      final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: (_showAllNames ? CuratedGuides.namesOfAllah.where((n) => !n.pending) : CuratedGuides.namesOfAllah.where((n) => !n.pending).take(8)).map((n) {
                          return SizedBox(
                            width: w,
                            child: Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: AppColors.adaptiveSurface(context),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.adaptiveBorder(context)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                        n.name,
                                        style: AppTextStyles.display(
                                          23,
                                          color: AppColors.adaptiveHeading(context),
                                        ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Flexible(
                                        child: Directionality(
                                        textDirection: TextDirection.rtl,
                                        child: Text(
                                          n.arabic,
                                          style: AppTextStyles.arabic(
                                            22,
                                            color: AppColors.adaptiveAccent(context),
                                            height: 1.4,
                                          ),
                                        ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    CuratedStrings.t('name.${n.name}', n.meaning),
                                    style: AppTextStyles.body(
                                      15,
                                      color: AppColors.adaptiveInkSoft(context),
                                      height: 1.55,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(AppStrings.t('source_named', {'source': n.source}), style: AppTextStyles.body(15, color: AppColors.adaptiveAccent(context), weight: FontWeight.w700, height: 1.4)),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    onPressed: () =>
                        setState(() => _showAllNames = !_showAllNames),
                    icon: Icon(_showAllNames
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded),
                    label: Text(_showAllNames
                        ? AppStrings.t('show_fewer_names')
                        : AppStrings.t('show_all_names_count', {'count': CuratedGuides.namesOfAllah.where((n) => !n.pending).length})),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.pine900,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          CuratedStrings.t('hadith.text', CuratedGuides.hadithOfTheDay.text),
                          style: AppTextStyles.display(
                            21,
                            color: AppColors.onPine,
                            style: FontStyle.italic,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          CuratedStrings.t('hadith.source', CuratedGuides.hadithOfTheDay.source),
                          style: AppTextStyles.body(
                            14,
                            color: AppColors.onPineSoft,
                            weight: FontWeight.w700,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () {
                            final entry = widget.controller.findBySlug(
                              CuratedGuides.hadithOfTheDay.ayatSlug,
                            );
                            if (entry != null) widget.onOpenAyat(entry);
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.sage400,
                            foregroundColor: AppColors.pine950,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(
                            Icons.auto_stories_outlined,
                            size: 17,
                          ),
                          label: Text(AppStrings.t('read_quran_ref', {'ref': '52:35'})),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Quiz & Reflection (from seeded ayat only)
                  Text(
                    AppStrings.t('quiz_title'),
                    style: AppTextStyles.display(28, color: AppColors.adaptiveHeading(context)),
                  ),
                  const SizedBox(height: 12),
                  ...[
                    (
                      q: AppStrings.t('quiz_q1'),
                      options: [
                        AppStrings.t('quiz_q1_a'),
                        AppStrings.t('quiz_q1_b'),
                      ],
                      correct: 0,
                    ),
                    (
                      q: AppStrings.t('quiz_q2'),
                      options: [
                        AppStrings.t('quiz_q2_a'),
                        AppStrings.t('quiz_q2_b'),
                      ],
                      correct: 0,
                    ),
                  ].asMap().entries.map((entry) {
                    final idx = entry.key;
                    final item = entry.value;
                    final picked = _quizAnswers[idx];
                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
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
                            item.q,
                            style: AppTextStyles.body(
                              14.5,
                              color: AppColors.adaptiveHeading(context),
                              weight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...item.options.asMap().entries.map((opt) {
                            final selected = picked == opt.key;
                            final isRight = opt.key == item.correct;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    setState(() => _quizAnswers[idx] = opt.key),
                                style: OutlinedButton.styleFrom(
                                  alignment: Alignment.centerLeft,
                                  backgroundColor: selected
                                      ? (isRight
                                          ? AppColors.verifiedBg
                                          : AppColors.pendingBg)
                                      : null,
                                ),
                                icon: Icon(
                                  selected
                                      ? (isRight
                                          ? Icons.check_circle_outline
                                          : Icons.info_outline)
                                      : Icons.radio_button_unchecked,
                                  size: 18,
                                ),
                                label: Text(opt.value),
                              ),
                            );
                          }),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 20),
                  // Gratitude Journal (local save)
                  Text(
                    AppStrings.t('gratitude_title'),
                    style: AppTextStyles.display(28, color: AppColors.adaptiveHeading(context)),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.adaptiveSurface(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.adaptiveBorder(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _gratitudeCtrl,
                          maxLines: 2,
                          textInputAction: TextInputAction.done,
                          keyboardType: TextInputType.multiline,
                          decoration: InputDecoration(
                            labelText: AppStrings.t('gratitude_label'),
                            hintText: AppStrings.t('gratitude_hint'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: () async {
                              await widget.controller
                                  .addGratitudeEntry(_gratitudeCtrl.text);
                              _gratitudeCtrl.clear();
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.pine900,
                              foregroundColor: AppColors.onPine,
                            ),
                            icon: const Icon(Icons.favorite_border_outlined, size: 17),
                            label: Text(AppStrings.t('save_gratitude')),
                          ),
                        ),
                        if (widget.controller.gratitudeEntries.isNotEmpty) ...[
                          const Divider(height: 22),
                          ...widget.controller.gratitudeEntries.take(5).map(
                            (g) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(
                                      top: 7,
                                      right: 10,
                                    ),
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: AppColors.adaptiveAccent(context),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      g,
                                      style: AppTextStyles.body(
                                        13.5,
                                        color: AppColors.adaptiveInkSoft(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Reading Together invite card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.pine900,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.t('reading_together'),
                              style: AppTextStyles.eyebrow(
                                color: AppColors.onPineSoft,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppStrings.t('invite_friend'),
                              style: AppTextStyles.body(
                                14.5,
                                color: AppColors.onPine,
                                weight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: AppStrings.t('invite_text', {'url': AppConfig.canonicalBase})),
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(AppStrings.t('invite_copied')),
                                ),
                              );
                            }
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.sage400,
                            foregroundColor: AppColors.pine950,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(Icons.group_add_outlined, size: 18),
                          label: Text(AppStrings.t('copy_invite')),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 1. Beginner Path, 7 Thematic Opening Questions
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: ContentContainer(
              maxWidth: 880,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.t('opening7_title'),
                    key: _questionsKey,
                    style: AppTextStyles.display(30, color: AppColors.adaptiveHeading(context), weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  ...CuratedGuides.beginnerPath.map((step) {
                    final entry = step.slug == null
                        ? null
                        : widget.controller.findBySlug(step.slug!);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: entry != null
                            ? AppColors.adaptiveSurface(context)
                            : AppColors.adaptiveWarm(context),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.adaptiveBorder(context)),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 34,
                            child: Text(
                              '0${step.number}',
                              style: AppTextStyles.display(
                                22,
                                color: entry != null
                                    ? AppColors.adaptiveAccent(context)
                                    : AppColors.adaptiveInkMuted(context),
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  CuratedStrings.t('beginner.${step.number}.question', step.question),
                                  style: AppTextStyles.body(
                                    15,
                                    color: AppColors.adaptiveHeading(context),
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  CuratedStrings.t('beginner.${step.number}.status', step.status),
                                  style: AppTextStyles.body(
                                    12.5,
                                    color: AppColors.adaptiveInkMuted(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (entry != null)
                            Flexible(
                              child: FilledButton(
                              onPressed: () => widget.onOpenAyat(entry),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.pine900,
                                foregroundColor: AppColors.onPine,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                                child: Text(AppStrings.t('read_now')),
                              ),
                            )
                          else
                            Flexible(
                              child: StatusBadge(
                                label: AppStrings.t('coming_soon'),
                                tone: BadgeTone.pending,
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          // 2. Guided Topic Journeys
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: ContentContainer(
              maxWidth: 880,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.t('explore_topics_title'),
                    key: _topicsKey,
                    style: AppTextStyles.display(30, color: AppColors.adaptiveHeading(context), weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppStrings.t('topics_body'),
                    style: AppTextStyles.body(13, color: AppColors.adaptiveInkMuted(context)),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 680 ? 2 : 1;
                      const spacing = 14.0;
                      final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: CuratedGuides.journeys
                            .map(
                              (j) => SizedBox(
                                width: w,
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: AppColors.adaptiveSurface(context),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: AppColors.adaptiveBorder(context)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        CuratedStrings.t('journey.${j.id}.subtitle', j.subtitle).toUpperCase(),
                                        style: AppTextStyles.body(
                                          11,
                                          color: AppColors.adaptiveAccent(context),
                                          weight: FontWeight.w600,
                                          letterSpacing: 0.9,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        CuratedStrings.t('journey.${j.id}.title', j.title),
                                        style: AppTextStyles.display(
                                          25,
                                          color: AppColors.adaptiveHeading(context),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        CuratedStrings.t('journey.${j.id}.description', j.description),
                                        style: AppTextStyles.body(
                                          14,
                                          color: AppColors.adaptiveInkSoft(context),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        CuratedStrings.t('journey.${j.id}.status', j.statusNote),
                                        style: AppTextStyles.body(
                                          12,
                                          color: AppColors.adaptiveInkMuted(context),
                                        ),
                                      ),
                                      if (j.ayatSlugs.isNotEmpty) ...[
                                        const SizedBox(height: 12),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: j.ayatSlugs.map((slug) {
                                            final entry = widget.controller
                                                .findBySlug(slug);
                                            if (entry == null) {
                                              return const SizedBox.shrink();
                                            }
                                            return ActionChip(
                                              label: Text(
                                                '${entry.surahName} ${entry.shortRef}',
                                              ),
                                              onPressed: () =>
                                                  widget.onOpenAyat(entry),
                                            );
                                          }).toList(),
                                        ),
                                      ],
                                    ],
                                  ),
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
          // 3. Simple-English Glossary & Common Q&A
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: ContentContainer(
              maxWidth: 880,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.t('explore_glossary_title'),
                    style: AppTextStyles.display(30, color: AppColors.adaptiveHeading(context), weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppStrings.t('glossary_body'),
                    style: AppTextStyles.body(13, color: AppColors.adaptiveInkMuted(context)),
                  ),
                  const SizedBox(height: 16),
                  ...CuratedGuides.glossary.asMap().entries.map(
                    (ge) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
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
                            ge.value.term,
                                  style: AppTextStyles.body(
                                    15,
                                    color: AppColors.adaptiveHeading(context),
                                    weight: FontWeight.w600,
                                  ),
                                ),
                          const SizedBox(height: 4),
                          Text(
                            CuratedStrings.t('glossary.${ge.key}.meaning', ge.value.meaning),
                            style: AppTextStyles.body(
                              14,
                              color: AppColors.adaptiveInkSoft(context),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Directionality(
                            textDirection: TextDirection.rtl,
                            child: Text(
                              ge.value.arabic,
                              style: AppTextStyles.arabic(
                                22,
                                color: AppColors.adaptiveHeading(context),
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    AppStrings.t('explore_answers_title'),
                    style: AppTextStyles.display(30, color: AppColors.adaptiveHeading(context), weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.t('answers_tap'),
                    style: AppTextStyles.body(14, color: AppColors.adaptiveInkMuted(context)),
                  ),
                  const SizedBox(height: 12),
                  ...CuratedGuides.faqs.asMap().entries.map(
                    (fe) => Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: AppColors.adaptiveBorder(context)),
                      ),
                      child: ExpansionTile(
                        title: Text(
                          CuratedStrings.t('faq.${fe.key}.q', fe.value.question),
                          style: AppTextStyles.body(
                            14.5,
                            color: AppColors.adaptiveHeading(context),
                            weight: FontWeight.w600,
                          ),
                        ),
                        childrenPadding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        children: [
                          Text(
                            CuratedStrings.t('faq.${fe.key}.a', fe.value.answer),
                            style: AppTextStyles.body(
                              14,
                              color: AppColors.adaptiveInkSoft(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 4. Ask a Question Form
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: ContentContainer(
              maxWidth: 720,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.adaptiveSurface(context),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.adaptiveBorder(context)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      AppStrings.t('ask_uncovered'),
                      style: AppTextStyles.display(
                        28,
                        color: AppColors.adaptiveHeading(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppStrings.t('ask_send_body', {'email': AppConfig.contactEmail}),
                      style: AppTextStyles.body(14, color: AppColors.adaptiveInkSoft(context)),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _questionCtrl,
                      maxLines: 3,
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.multiline,
                      decoration: InputDecoration(
                        labelText: AppStrings.t('ask_label'),
                        hintText: AppStrings.t('ask_hint'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.email],
                      decoration: InputDecoration(
                        labelText: AppStrings.t('ask_email_label'),
                      ),
                    ),
                    if (_submitted) ...[
                      const SizedBox(height: 12),
                      Text(
                        AppStrings.t('ask_thanks'),
                        style: AppTextStyles.body(
                          13.5,
                          color: AppColors.verifiedInk,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        TextButton.icon(
                          onPressed: () => showReportErrorDialog(
                            context,
                            controller: widget.controller,
                            pageOrSlug: 'explore',
                          ),
                          icon: const Icon(Icons.flag_outlined, size: 17),
                          label: Text(AppStrings.t('report_error')),
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton(
                              onPressed: () {
                                final body = Uri.encodeComponent(
                                  _questionCtrl.text.trim(),
                                );
                                openExternalUrl(
                                  context,
                                  'mailto:${AppConfig.contactEmail}?subject=Question%20from%20Reader&body=$body',
                                );
                              },
                              child: Text(AppStrings.t('email_directly')),
                            ),
                            FilledButton(
                              onPressed: _submitQuestion,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.pine900,
                                foregroundColor: AppColors.onPine,
                              ),
                              child: Text(AppStrings.t('send_question')),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.volunteer_activism_outlined,
                          size: 20,
                          color: AppColors.adaptiveAccent(context),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            AppStrings.t('explore_guide_title'),
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppStrings.t('guide_body'),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 14),
                    ...CuratedGuides.newMuslimStarterGuide.asMap().entries.map(
                      (ge2) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outlineVariant,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                CuratedStrings.t('guide.${ge2.key}.title', ge2.value.title),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                CuratedStrings.t('guide.${ge2.key}.summary', ge2.value.summary),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  CuratedStrings.t('guide.${ge2.key}.status', ge2.value.statusNote),
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => openExternalUrl(
                          context,
                          'mailto:${AppConfig.contactEmail}?subject=New%20Muslim%20Mentor%20Request',
                        ),
                        icon: const Icon(Icons.mail_outline),
                        label: Text(AppStrings.t('mentor_request')),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.pine900,
                          foregroundColor: AppColors.onPine,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // 5. Courses and classes structure. Content stays research
          // pending until each lesson and rule is verified.
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: ContentContainer(
              maxWidth: 880,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.t('explore_courses_title'),
                    key: _coursesKey,
                    style: AppTextStyles.display(30, color: AppColors.adaptiveHeading(context), weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.t('courses_body'),
                    style: AppTextStyles.body(14, color: AppColors.adaptiveInkSoft(context)),
                  ),
                  const SizedBox(height: 18),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cardWidth = constraints.maxWidth >= 720
                          ? (constraints.maxWidth - 14) / 2
                          : constraints.maxWidth;
                      const icons = [
                        Icons.school_outlined,
                        Icons.live_tv_outlined,
                        Icons.workspace_premium_outlined,
                        Icons.dashboard_outlined,
                      ];
                      return Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          for (final entry
                              in CuratedGuides.learningPrograms.asMap().entries)
                            SizedBox(
                              width: cardWidth,
                              child: Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: AppColors.adaptiveSurface(context),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.adaptiveBorder(context)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          icons[entry.key],
                                          size: 26,
                                          color: AppColors.adaptiveAccent(context),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            CuratedStrings.t('course.${entry.key}.title', entry.value.title),
                                            style: AppTextStyles.body(
                                              17,
                                              color: AppColors.adaptiveHeading(context),
                                              weight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      CuratedStrings.t('course.${entry.key}.summary', entry.value.summary),
                                      style: AppTextStyles.body(
                                        14,
                                        color: AppColors.adaptiveInkSoft(context),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.adaptiveSurface(context),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        CuratedStrings.t('course.${entry.key}.status', entry.value.statusNote),
                                        style: AppTextStyles.body(
                                          12,
                                          color: AppColors.adaptiveInkMuted(context),
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          // 6. Street dawah kit structure. Pamphlet and poster text
          // stays research pending until sources are verified.
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: ContentContainer(
              maxWidth: 880,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.t('explore_kit_title'),
                    style: AppTextStyles.display(30, color: AppColors.adaptiveHeading(context), weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.t('kit_body'),
                    style: AppTextStyles.body(14, color: AppColors.adaptiveInkSoft(context)),
                  ),
                  const SizedBox(height: 18),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cardWidth = constraints.maxWidth >= 720
                          ? (constraints.maxWidth - 14) / 2
                          : constraints.maxWidth;
                      const icons = [
                        Icons.description_outlined,
                        Icons.qr_code_2_outlined,
                        Icons.campaign_outlined,
                        Icons.backpack_outlined,
                      ];
                      return Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          for (final entry
                              in CuratedGuides.streetDawahKit.asMap().entries)
                            SizedBox(
                              width: cardWidth,
                              child: Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: AppColors.adaptiveSurface(context),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.adaptiveBorder(context)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          icons[entry.key],
                                          size: 26,
                                          color: AppColors.adaptiveAccent(context),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            CuratedStrings.t('kit.${entry.key}.title', entry.value.title),
                                            style: AppTextStyles.body(
                                              17,
                                              color: AppColors.adaptiveHeading(context),
                                              weight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      CuratedStrings.t('kit.${entry.key}.summary', entry.value.summary),
                                      style: AppTextStyles.body(
                                        14,
                                        color: AppColors.adaptiveInkSoft(context),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.adaptiveSurface(context),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        CuratedStrings.t('kit.${entry.key}.status', entry.value.statusNote),
                                        style: AppTextStyles.body(
                                          12,
                                          color: AppColors.adaptiveInkMuted(context),
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          // 7. Social sharing structure. Calendar, reel, podcast, and
          // newsletter content stays research pending until verified.
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: ContentContainer(
              maxWidth: 880,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.t('share_title'),
                    style: AppTextStyles.display(30, color: AppColors.adaptiveHeading(context), weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.t('share_body'),
                    style: AppTextStyles.body(14, color: AppColors.adaptiveInkSoft(context)),
                  ),
                  const SizedBox(height: 18),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cardWidth = constraints.maxWidth >= 720
                          ? (constraints.maxWidth - 14) / 2
                          : constraints.maxWidth;
                      const icons = [
                        Icons.calendar_month_outlined,
                        Icons.smart_display_outlined,
                        Icons.podcasts_outlined,
                        Icons.mark_email_unread_outlined,
                      ];
                      return Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          for (final entry
                              in CuratedGuides.socialChannels.asMap().entries)
                            SizedBox(
                              width: cardWidth,
                              child: Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: AppColors.adaptiveSurface(context),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.adaptiveBorder(context)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          icons[entry.key],
                                          size: 26,
                                          color: AppColors.adaptiveAccent(context),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            CuratedStrings.t('social.${entry.key}.title', entry.value.title),
                                            style: AppTextStyles.body(
                                              17,
                                              color: AppColors.adaptiveHeading(context),
                                              weight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      CuratedStrings.t('social.${entry.key}.summary', entry.value.summary),
                                      style: AppTextStyles.body(
                                        14,
                                        color: AppColors.adaptiveInkSoft(context),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.adaptiveSurface(context),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        CuratedStrings.t('social.${entry.key}.status', entry.value.statusNote),
                                        style: AppTextStyles.body(
                                          12,
                                          color: AppColors.adaptiveInkMuted(context),
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: ContentContainer(
              maxWidth: 880,
              child: Center(
                child: OutlinedButton.icon(
                  key: const Key('explore-show-fewer'),
                  onPressed: _showFewer,
                  icon: const Icon(Icons.expand_less_rounded, size: 20),
                  label: Text(AppStrings.t('show_fewer')),
                ),
              ),
            ),
          ),
          ],
          const SiteFooter(),
          ],
          ),
          ),
        ),
      ],
    );
  }
}
