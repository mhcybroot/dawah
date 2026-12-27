import 'package:flutter/material.dart';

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
  bool _submitted = false;

  @override
  void dispose() {
    _questionCtrl.dispose();
    _emailCtrl.dispose();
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
        title: Text(feeling.label),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                feeling.reflection,
                style: AppTextStyles.body(15, color: AppColors.inkSoft),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.navy900,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      feeling.ayatRef,
                      style: AppTextStyles.body(
                        12.5,
                        color: AppColors.gold300,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '“${feeling.ayatQuote}”',
                      style: AppTextStyles.display(
                        20,
                        color: Colors.white,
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
            child: const Text('Close'),
          ),
          if (entry != null)
            FilledButton.icon(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                widget.onOpenAyat(entry);
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.navy900,
                foregroundColor: AppColors.onNavy,
              ),
              icon: const Icon(Icons.auto_stories_outlined, size: 17),
              label: const Text('Read all 7 steps'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 42),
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
              maxWidth: 960,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'EXPLORE',
                    style: AppTextStyles.eyebrow(color: AppColors.gold300),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Start gently, follow your curiosity',
                    style: AppTextStyles.display(38, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Beginner path, guided topic journeys, plain-English glossary, common questions, and a direct place to ask anything.',
                    style: AppTextStyles.body(15, color: AppColors.onNavySoft),
                  ),
                ],
              ),
            ),
          ),
          // 0. Feeling Finder — Anxious, Lonely, Grateful, Searching
          Container(
            color: AppColors.paperWarm,
            padding: const EdgeInsets.symmetric(vertical: 34),
            child: ContentContainer(
              maxWidth: 960,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('FEELING FINDER', style: AppTextStyles.eyebrow()),
                  const SizedBox(height: 6),
                  Text(
                    'How are you feeling right now?',
                    style: AppTextStyles.display(30, color: AppColors.navy900),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 680 ? 4 : 2;
                      const spacing = 12.0;
                      final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
                      IconData iconFor(String id) => switch (id) {
                            'anxious' => Icons.air_rounded,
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
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  child: InkWell(
                                    onTap: () => _openFeelingDialog(f),
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      padding: const EdgeInsets.all(18),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: AppColors.border),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            iconFor(f.id),
                                            size: 24,
                                            color: AppColors.gold600,
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            f.label,
                                            style: AppTextStyles.display(
                                              24,
                                              color: AppColors.navy900,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            f.subtitle,
                                            style: AppTextStyles.body(
                                              13,
                                              color: AppColors.inkMuted,
                                            ),
                                          ),
                                        ],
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
          // 0.5 Misconceptions Library
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 34),
            child: ContentContainer(
              maxWidth: 960,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('MISCONCEPTIONS LIBRARY', style: AppTextStyles.eyebrow()),
                  const SizedBox(height: 6),
                  Text(
                    'Honest answers with Quran references',
                    style: AppTextStyles.display(30, color: AppColors.navy900),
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
                        children: CuratedGuides.misconceptions.map((m) {
                          final entry = m.ayatSlug == null
                              ? null
                              : widget.controller.findBySlug(m.ayatSlug!);
                          return SizedBox(
                            width: w,
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    m.reference.toUpperCase(),
                                    style: AppTextStyles.body(
                                      12,
                                      color: AppColors.gold600,
                                      weight: FontWeight.w600,
                                      letterSpacing: 0.7,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    m.question,
                                    style: AppTextStyles.display(
                                      24,
                                      color: AppColors.navy900,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    m.answer,
                                    style: AppTextStyles.body(
                                      14,
                                      color: AppColors.inkSoft,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  if (entry != null)
                                    FilledButton.icon(
                                      onPressed: () => widget.onOpenAyat(entry),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppColors.navy900,
                                        foregroundColor: AppColors.onNavy,
                                        shape: const StadiumBorder(),
                                      ),
                                      icon: const Icon(
                                        Icons.auto_stories_outlined,
                                        size: 17,
                                      ),
                                      label: const Text('Read all 7 steps'),
                                    )
                                  else
                                    const StatusBadge(
                                      label: 'Coming in sequence',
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
            color: AppColors.paperWarm,
            padding: const EdgeInsets.symmetric(vertical: 34),
            child: ContentContainer(
              maxWidth: 960,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('NAMES OF ALLAH', style: AppTextStyles.eyebrow()),
                  const SizedBox(height: 6),
                  Text(
                    'Getting to know the Creator',
                    style: AppTextStyles.display(30, color: AppColors.navy900),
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
                        children: CuratedGuides.namesOfAllah.map((n) {
                          return SizedBox(
                            width: w,
                            child: Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        n.name,
                                        style: AppTextStyles.display(
                                          23,
                                          color: AppColors.navy900,
                                        ),
                                      ),
                                      Directionality(
                                        textDirection: TextDirection.rtl,
                                        child: Text(
                                          n.arabic,
                                          style: AppTextStyles.arabic(
                                            22,
                                            color: AppColors.gold600,
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    n.meaning,
                                    style: AppTextStyles.body(
                                      14,
                                      color: AppColors.inkSoft,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  StatusBadge(
                                    label: n.source,
                                    tone: n.pending
                                        ? BadgeTone.pending
                                        : BadgeTone.verified,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 30),
                  Text('DUA COLLECTION', style: AppTextStyles.eyebrow()),
                  const SizedBox(height: 6),
                  Text(
                    'Simple prayers (Research pending)',
                    style: AppTextStyles.display(28, color: AppColors.navy900),
                  ),
                  const SizedBox(height: 12),
                  ...CuratedGuides.duas.map(
                    (d) => Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                d.title,
                                style: AppTextStyles.body(
                                  15,
                                  color: AppColors.navy900,
                                  weight: FontWeight.w600,
                                ),
                              ),
                              const StatusBadge(
                                label: 'Research pending',
                                tone: BadgeTone.pending,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            d.note,
                            style: AppTextStyles.body(
                              13.5,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('HADITH OF THE DAY', style: AppTextStyles.eyebrow()),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.navy900,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          CuratedGuides.hadithOfTheDay.text,
                          style: AppTextStyles.display(
                            21,
                            color: Colors.white,
                            style: FontStyle.italic,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          CuratedGuides.hadithOfTheDay.source,
                          style: AppTextStyles.body(
                            12.5,
                            color: AppColors.gold300,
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
                            backgroundColor: AppColors.gold400,
                            foregroundColor: AppColors.navy950,
                            shape: const StadiumBorder(),
                          ),
                          icon: const Icon(
                            Icons.auto_stories_outlined,
                            size: 17,
                          ),
                          label: const Text('Read Quran 52:35'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 1. Beginner Path — 7 Thematic Opening Questions
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 38),
            child: ContentContainer(
              maxWidth: 960,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('BEGINNER PATH', style: AppTextStyles.eyebrow()),
                  const SizedBox(height: 6),
                  Text(
                    'The 7 opening questions before Al-Alaq 96:1',
                    style: AppTextStyles.display(30, color: AppColors.navy900),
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
                            ? AppColors.surface
                            : AppColors.paperWarm,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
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
                                    ? AppColors.gold600
                                    : AppColors.inkMuted,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  step.question,
                                  style: AppTextStyles.body(
                                    15,
                                    color: AppColors.navy900,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  step.status,
                                  style: AppTextStyles.body(
                                    12.5,
                                    color: AppColors.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (entry != null)
                            FilledButton(
                              onPressed: () => widget.onOpenAyat(entry),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.navy900,
                                foregroundColor: AppColors.onNavy,
                                shape: const StadiumBorder(),
                              ),
                              child: const Text('Read'),
                            )
                          else
                            const StatusBadge(
                              label: 'Upcoming',
                              tone: BadgeTone.pending,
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
            color: AppColors.paperWarm,
            padding: const EdgeInsets.symmetric(vertical: 38),
            child: ContentContainer(
              maxWidth: 960,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('GUIDED JOURNEYS', style: AppTextStyles.eyebrow()),
                  const SizedBox(height: 6),
                  Text(
                    'Explore by big life topic',
                    style: AppTextStyles.display(30, color: AppColors.navy900),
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
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        j.subtitle.toUpperCase(),
                                        style: AppTextStyles.body(
                                          11,
                                          color: AppColors.gold600,
                                          weight: FontWeight.w600,
                                          letterSpacing: 0.9,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        j.title,
                                        style: AppTextStyles.display(
                                          25,
                                          color: AppColors.navy900,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        j.description,
                                        style: AppTextStyles.body(
                                          14,
                                          color: AppColors.inkSoft,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        j.statusNote,
                                        style: AppTextStyles.body(
                                          12,
                                          color: AppColors.inkMuted,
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
            padding: const EdgeInsets.symmetric(vertical: 38),
            child: ContentContainer(
              maxWidth: 960,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SIMPLE GLOSSARY', style: AppTextStyles.eyebrow()),
                  const SizedBox(height: 6),
                  Text(
                    'Key words in plain English',
                    style: AppTextStyles.display(30, color: AppColors.navy900),
                  ),
                  const SizedBox(height: 16),
                  ...CuratedGuides.glossary.map(
                    (g) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  g.term,
                                  style: AppTextStyles.body(
                                    15,
                                    color: AppColors.navy900,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  g.meaning,
                                  style: AppTextStyles.body(
                                    14,
                                    color: AppColors.inkSoft,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Directionality(
                            textDirection: TextDirection.rtl,
                            child: Text(
                              g.arabic,
                              style: AppTextStyles.arabic(
                                22,
                                color: AppColors.navy900,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text('COMMON Q&A', style: AppTextStyles.eyebrow()),
                  const SizedBox(height: 6),
                  Text(
                    'Honest answers for first-time readers',
                    style: AppTextStyles.display(30, color: AppColors.navy900),
                  ),
                  const SizedBox(height: 12),
                  ...CuratedGuides.faqs.map(
                    (f) => Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: ExpansionTile(
                        title: Text(
                          f.question,
                          style: AppTextStyles.body(
                            14.5,
                            color: AppColors.navy900,
                            weight: FontWeight.w600,
                          ),
                        ),
                        childrenPadding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        children: [
                          Text(
                            f.answer,
                            style: AppTextStyles.body(
                              14,
                              color: AppColors.inkSoft,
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
            color: AppColors.paperWarm,
            padding: const EdgeInsets.symmetric(vertical: 38),
            child: ContentContainer(
              maxWidth: 720,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('ASK A QUESTION', style: AppTextStyles.eyebrow()),
                    const SizedBox(height: 6),
                    Text(
                      'Have a question we haven\'t covered yet?',
                      style: AppTextStyles.display(
                        28,
                        color: AppColors.navy900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Send it to ${AppConfig.contactEmail} or save it directly to our inbox. No question is too basic.',
                      style: AppTextStyles.body(14, color: AppColors.inkSoft),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _questionCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Your question',
                        hintText: 'Ask anything gently...',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Your email (optional, if you want a reply)',
                      ),
                    ),
                    if (_submitted) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Thank you! Your question has been recorded.',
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
                          label: const Text('Report an error'),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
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
                              child: const Text('Email directly'),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: _submitQuestion,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.navy900,
                                foregroundColor: AppColors.onNavy,
                              ),
                              child: const Text('Send question'),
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
          const SiteFooter(),
        ],
      ),
    );
  }
}
