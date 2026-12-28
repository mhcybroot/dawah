import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../config/app_config.dart';
import '../../models/ayat_entry.dart';
import '../../state/app_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'admin_ops_panel.dart';

/// Web-only CRUD editor for daily ayat entries (all 7 steps, 5 tafsir citations,
/// 3-5 lessons, topic tags, Appwrite Storage photo upload, and Facebook post URL).
class AdminEditorScreen extends StatefulWidget {
  const AdminEditorScreen({
    super.key,
    required this.controller,
    required this.onExitAdmin,
  });

  final AppController controller;
  final VoidCallback onExitAdmin;

  @override
  State<AdminEditorScreen> createState() => _AdminEditorScreenState();
}

class _AdminEditorScreenState extends State<AdminEditorScreen> {
  final _formKey = GlobalKey<FormState>();

  final _adminSearch = TextEditingController();
  bool _saving = false;
  bool _uploadingPhoto = false;
  String? _selectedSlug;
  int _adminStep = 0;
  final _scrollController = ScrollController();
  static const _stepLabels = ['Details','1 Question','2 Ayat','3 Context','4 Tafsirs','5 Compare','6 Lessons','7 Think','Tools'];

  // Core metadata
  final _surahNum = TextEditingController();
  final _surahName = TextEditingController();
  final _surahArabic = TextEditingController();
  final _ayahNum = TextEditingController();
  final _topic = TextEditingController();
  final _topicsCsv = TextEditingController();
  final _keywordsCsv = TextEditingController();
  final _statusLabel = TextEditingController();
  final _publishedDate = TextEditingController();
  final _pubOrder = TextEditingController();
  final _revOrder = TextEditingController();
  final _revOrderNote = TextEditingController();
  final _metaDesc = TextEditingController();
  final _fbPostUrl = TextEditingController();
  final _photoUrl = TextEditingController();
  final _photoAlt = TextEditingController();
  String? _photoFileId;
  String _status = 'draft';
  bool _isThematicOpening = false;

  // Steps 1-3, 5-7
  final _qHeadline = TextEditingController();
  final _qHook = TextEditingController();
  final _arabic = TextEditingController();
  final _translit = TextEditingController();
  final _translation = TextEditingController();
  final _translationSrc = TextEditingController();
  final _readingNote = TextEditingController();
  final _ctxPeriod = TextEditingController();
  String _ctxPeriodCertainty = 'uncertain';
  final _ctxSummary = TextEditingController();
  final _ctxReason = TextEditingController();
  String _ctxReasonCertainty = 'uncertain';
  final _agreeLines = TextEditingController();
  final _differLines = TextEditingController();
  final _compareNote = TextEditingController();
  final _reflectionLines = TextEditingController();
  final _closingQ = TextEditingController();
  final _closingInv = TextEditingController();

  // Step 4: exactly 5 tafsir controllers
  late final List<_TafsirFields> _tafsirs;
  // Step 6: Lessons (up to 5, min 3 required)
  late final List<_LessonFields> _lessons;

  @override
  void initState() {
    super.initState();
    _tafsirs = List.generate(
      AppConfig.requiredTafsirs.length,
      (i) => _TafsirFields(name: AppConfig.requiredTafsirs[i]),
    );
    _lessons = List.generate(5, (_) => _LessonFields());
    _loadBlank();
  }

  @override
  void dispose() {
    _adminSearch.dispose();
    _scrollController.dispose();
    for (final c in [
      _surahNum,
      _surahName,
      _surahArabic,
      _ayahNum,
      _topic,
      _topicsCsv,
      _keywordsCsv,
      _statusLabel,
      _publishedDate,
      _pubOrder,
      _revOrder,
      _revOrderNote,
      _metaDesc,
      _fbPostUrl,
      _photoUrl,
      _photoAlt,
      _qHeadline,
      _qHook,
      _arabic,
      _translit,
      _translation,
      _translationSrc,
      _readingNote,
      _ctxPeriod,
      _ctxSummary,
      _ctxReason,
      _agreeLines,
      _differLines,
      _compareNote,
      _reflectionLines,
      _closingQ,
      _closingInv,
    ]) {
      c.dispose();
    }
    for (final t in _tafsirs) {
      t.dispose();
    }
    for (final l in _lessons) {
      l.dispose();
    }
    super.dispose();
  }

  // Step navigation only changes which part is shown. It must never
  // load, clear, or replace the entry being edited.
  void _goToStep(int step) {
    setState(() => _adminStep = step < 0 ? 0 : (step >= _stepLabels.length ? _stepLabels.length - 1 : step));
    // A shorter part must not inherit a long part's scroll offset,
    // which left a blank tail under Tools.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) _scrollController.jumpTo(0);
    });
  }

  Future<void> _confirmStartNew() async {
    if (_selectedSlug != null) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Start a new ayat?'),
          content: Text('You are editing ayat $_selectedSlug. Starting new clears this form. Save first if you need these changes.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep editing')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Start new')),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    _loadBlank();
  }

  void _loadBlank() {
    setState(() {
      _selectedSlug = null;
      _status = 'draft';
      _isThematicOpening = false;
      _photoFileId = null;
      _surahNum.clear();
      _surahName.clear();
      _surahArabic.clear();
      _ayahNum.clear();
      _topic.clear();
      _topicsCsv.clear();
      _keywordsCsv.clear();
      _statusLabel.text = 'Draft';
      _publishedDate.text = DateTime.now().toIso8601String().substring(0, 10);
      _pubOrder.text = '${widget.controller.entries.length + 1}';
      _revOrder.clear();
      _revOrderNote.clear();
      _metaDesc.clear();
      _fbPostUrl.clear();
      _photoUrl.clear();
      _photoAlt.clear();
      _qHeadline.clear();
      _qHook.clear();
      _arabic.clear();
      _translit.clear();
      _translation.clear();
      _translationSrc.clear();
      _readingNote.clear();
      _ctxPeriod.clear();
      _ctxPeriodCertainty = 'uncertain';
      _ctxSummary.clear();
      _ctxReason.clear();
      _ctxReasonCertainty = 'uncertain';
      _agreeLines.clear();
      _differLines.clear();
      _compareNote.clear();
      _reflectionLines.clear();
      _closingQ.clear();
      _closingInv.clear();
      for (final t in _tafsirs) {
        t.reset();
      }
      for (final l in _lessons) {
        l.reset();
      }
    });
  }

  void _loadEntry(AyatEntry e) {
    setState(() {
      _selectedSlug = e.slug;
      _status = e.status;
      _isThematicOpening = e.isThematicOpening;
      _photoFileId = e.photoFileId;
      _surahNum.text = '${e.surahNumber}';
      _surahName.text = e.surahName;
      _surahArabic.text = e.surahArabicName;
      _ayahNum.text = '${e.ayahNumber}';
      _topic.text = e.topic;
      _topicsCsv.text = e.topics.join(', ');
      _keywordsCsv.text = e.keywords.join(', ');
      _statusLabel.text = e.statusLabel;
      _publishedDate.text = e.publishedDate;
      _pubOrder.text = '${e.publicationOrder}';
      _revOrder.text = e.revelationOrder?.toString() ?? '';
      _revOrderNote.text = e.revelationOrderNote;
      _metaDesc.text = e.metaDescription;
      _fbPostUrl.text = e.facebook.postUrl ?? '';
      _photoUrl.text = e.facebook.photo ?? '';
      _photoAlt.text = e.facebook.photoAlt;
      _qHeadline.text = e.step1Question.headline;
      _qHook.text = e.step1Question.hook;
      _arabic.text = e.step2Ayat.arabic;
      _translit.text = e.step2Ayat.transliteration ?? '';
      _translation.text = e.step2Ayat.translation;
      _translationSrc.text = e.step2Ayat.translationSource;
      _readingNote.text = e.step2Ayat.readingNote;
      _ctxPeriod.text = e.step3Context.period;
      _ctxPeriodCertainty = e.step3Context.periodCertainty;
      _ctxSummary.text = e.step3Context.summary;
      _ctxReason.text = e.step3Context.reasonForRevelation;
      _ctxReasonCertainty = e.step3Context.reasonCertainty;
      _agreeLines.text = e.step5Comparison.agree.join('\n');
      _differLines.text = e.step5Comparison.differ.join('\n');
      _compareNote.text = e.step5Comparison.note;
      _reflectionLines.text = e.step6Reflection.paragraphs.join('\n\n');
      _closingQ.text = e.step7ClosingQuestion.question;
      _closingInv.text = e.step7ClosingQuestion.invitation;

      for (final tf in _tafsirs) {
        final match = e.step4Tafsirs
            .where((t) => t.name == tf.name)
            .firstOrNull;
        if (match != null) {
          tf.load(match);
        } else {
          tf.reset();
        }
      }
      for (var i = 0; i < _lessons.length; i++) {
        if (i < e.lessons.length) {
          _lessons[i].text.text = e.lessons[i].text;
          _lessons[i].sources.text = e.lessons[i].sourceTafsirs;
        } else {
          _lessons[i].reset();
        }
      }
    });
  }

  Future<void> _pickAndUploadPhoto() async {
    final service = widget.controller.appwriteService;
    if (service == null) return;
    setState(() => _uploadingPhoto = true);
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.image,
      );
      if (picked.isEmpty) return;
      final file = picked.first;
      final bytes = await file.readAsBytes();
      final res = await service.uploadPhoto(
        fileName: file.name,
        bytes: bytes,
      );
      setState(() {
        _photoFileId = res.fileId;
        _photoUrl.text = res.viewUrl;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photo uploaded to Appwrite Storage.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Photo upload failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  Future<void> _save() async {
    final requiredByStep = <int, List<TextEditingController>>{
      0: [_surahNum,_ayahNum,_surahName,_topic,_topicsCsv,_publishedDate,_statusLabel],
      1: [_qHeadline,_qHook],
      2: [_arabic,_translation,_translationSrc],
      3: [_ctxPeriod,_ctxSummary,_ctxReason],
      5: [_agreeLines,_differLines],
      6: [_reflectionLines],
      7: [_closingQ,_closingInv],
    };
    for (final e in requiredByStep.entries) {
      if (e.value.any((c) => c.text.trim().isEmpty)) {
        setState(() => _adminStep = e.key);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fill the required fields in ${_stepLabels[e.key]} first.')));
        return;
      }
    }
    if (!_formKey.currentState!.validate()) return;

    final lessons = _lessons
        .where((l) => l.text.text.trim().isNotEmpty)
        .map(
          (l) => LessonItem(
            text: l.text.text.trim(),
            sourceTafsirs: l.sources.text.trim(),
          ),
        )
        .toList();

    if (lessons.length < 3 || lessons.length > 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Include between 3 and 5 short Lessons from this Ayat drawn from researched tafsirs.',
          ),
        ),
      );
      return;
    }

    final surah = int.parse(_surahNum.text.trim());
    final ayah = int.parse(_ayahNum.text.trim());
    final slug = '$surah-$ayah';
    final reference = 'Quran $surah:$ayah (Surah ${_surahName.text.trim()})';

    final entry = AyatEntry(
      slug: slug,
      surahNumber: surah,
      surahName: _surahName.text.trim(),
      surahArabicName: _surahArabic.text.trim(),
      ayahNumber: ayah,
      reference: reference,
      topic: _topic.text.trim(),
      topics: _topicsCsv.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      keywords: _keywordsCsv.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      status: _status,
      statusLabel: _statusLabel.text.trim(),
      publishedDate: _publishedDate.text.trim(),
      isThematicOpening: _isThematicOpening,
      publicationOrder: int.tryParse(_pubOrder.text.trim()) ?? 1,
      revelationOrder: int.tryParse(_revOrder.text.trim()),
      revelationOrderNote: _revOrderNote.text.trim(),
      facebook: FacebookInfo(
        postUrl: _fbPostUrl.text.trim().isEmpty ? null : _fbPostUrl.text.trim(),
        photo: _photoUrl.text.trim().isEmpty ? null : _photoUrl.text.trim(),
        photoAlt: _photoAlt.text.trim(),
      ),
      metaDescription: _metaDesc.text.trim(),
      step1Question: Step1Question(
        headline: _qHeadline.text.trim(),
        hook: _qHook.text.trim(),
      ),
      step2Ayat: Step2Ayat(
        arabic: _arabic.text.trim(),
        transliteration:
            _translit.text.trim().isEmpty ? null : _translit.text.trim(),
        translation: _translation.text.trim(),
        translationSource: _translationSrc.text.trim(),
        reference: reference,
        readingNote: _readingNote.text.trim(),
      ),
      step3Context: Step3Context(
        period: _ctxPeriod.text.trim(),
        periodCertainty: _ctxPeriodCertainty,
        summary: _ctxSummary.text.trim(),
        reasonForRevelation: _ctxReason.text.trim(),
        reasonCertainty: _ctxReasonCertainty,
        sources: const [],
      ),
      step4Tafsirs: _tafsirs.map((t) => t.toCitation()).toList(),
      step5Comparison: Step5Comparison(
        agree: _splitLines(_agreeLines.text),
        differ: _splitLines(_differLines.text),
        note: _compareNote.text.trim(),
      ),
      step6Reflection: Step6Reflection(
        paragraphs: _reflectionLines.text
            .split(RegExp(r'\n\s*\n'))
            .map((p) => p.trim())
            .where((p) => p.isNotEmpty)
            .toList(),
      ),
      lessons: lessons,
      step7ClosingQuestion: Step7ClosingQuestion(
        question: _closingQ.text.trim(),
        invitation: _closingInv.text.trim(),
      ),
      photoFileId: _photoFileId,
    );

    setState(() => _saving = true);
    try {
      await widget.controller.saveEntry(entry);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved Quran $surah:$ayah to Appwrite.')),
        );
      }
      _selectedSlug = slug;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  List<String> _splitLines(String raw) => raw
      .split('\n')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  @override
  Widget build(BuildContext context) {
    // The save bar stays fixed under the scrolling form, so saving is
    // always one tap away, however long the ayat entry is.
    return Column(
      children: [
        // Sticky search: finding an ayat stays one tap away while the
        // long form scrolls. At narrow widths (555 and below) the row
        // compacts, the hint shortens and entry chips scroll sideways
        // in one line instead of stacking and pushing the form down.
        Container(
          key: const Key('admin-sticky-search'),
          width: double.infinity,
          decoration: BoxDecoration(color: AppColors.adaptiveSurface(context), border: Border(bottom: BorderSide(color: AppColors.adaptiveBorder(context)))),
          padding: EdgeInsets.fromLTRB(MediaQuery.sizeOf(context).width < 600 ? 12 : 20, 8, MediaQuery.sizeOf(context).width < 600 ? 12 : 20, 2),
          child: ContentContainer(
            maxWidth: 1020,
            padding: EdgeInsets.zero,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 600;
                final entries = widget.controller.entries.where((e) {
                  final q = _adminSearch.text.trim().toLowerCase();
                  return q.isEmpty || e.searchText.contains(q);
                }).toList();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!narrow) ...[
                                Text(
                                  'Find an ayat',
                                  style: AppTextStyles.body(13.5, color: AppColors.adaptiveHeading(context), weight: FontWeight.w600),
                                ),
                                const SizedBox(height: 6),
                              ],
                              TextField(
                                controller: _adminSearch,
                                textInputAction: TextInputAction.search,
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: AppColors.adaptiveSurface(context),
                                  isDense: narrow,
                                  hintText: narrow ? 'Surah, 52:35, or topic' : 'Type a surah name, number like 52:35, or topic',
                                  prefixIcon: const Icon(Icons.search_rounded),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilledButton.icon(
                          onPressed: _confirmStartNew,
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: Text(narrow ? 'New' : 'Start a new ayat'),
                        ),
                      ],
                    ),
                    if (entries.isNotEmpty && (!narrow || _adminSearch.text.trim().isNotEmpty))
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.only(top: 8, bottom: 6),
                        child: Row(
                          children: [
                            for (final e in entries)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text('${e.shortRef} ${e.surahName} (${e.status})'),
                                  selected: _selectedSlug == e.slug,
                                  onSelected: (_) => _loadEntry(e),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
        // Sticky step tabs: every part stays in sight, never cut off
        // at the right edge. Wide screens get one row of nine equal
        // tabs, narrow screens two rows of five, small phones three
        // rows of three, so no sideways scrolling is ever needed.
        Container(
          key: const Key('admin-step-tabs'),
          width: double.infinity,
          decoration: BoxDecoration(color: AppColors.adaptiveSurface(context), border: Border(bottom: BorderSide(color: AppColors.adaptiveBorder(context)))),
          padding: EdgeInsets.fromLTRB(MediaQuery.sizeOf(context).width < 600 ? 12 : 20, 6, MediaQuery.sizeOf(context).width < 600 ? 12 : 20, 6),
          child: ContentContainer(
            maxWidth: 1020,
            padding: EdgeInsets.zero,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 900 ? 9 : constraints.maxWidth >= 480 ? 5 : 3;
                const spacing = 6.0;
                final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (var i = 0; i < _stepLabels.length; i++)
                      SizedBox(
                        width: w,
                        height: 40,
                        child: Semantics(
                          button: true,
                          selected: _adminStep == i,
                          child: OutlinedButton(
                            onPressed: () => _goToStep(i),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: _adminStep == i ? AppColors.pine900 : AppColors.adaptiveSurface(context),
                              foregroundColor: _adminStep == i ? AppColors.onPine : AppColors.adaptiveHeading(context),
                              side: BorderSide(color: _adminStep == i ? AppColors.pine900 : AppColors.adaptiveBorder(context)),
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(_stepLabels[i], maxLines: 1, style: AppTextStyles.body(13.5, color: _adminStep == i ? AppColors.onPine : AppColors.adaptiveHeading(context), weight: FontWeight.w700, height: 1.2)),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            key: const Key('admin-scroll'),
            controller: _scrollController,
            // Compact top padding brings Status above the fold.
            // Generous bottom padding lets the last fields scroll
            // fully clear of the save bar at the bottom.
            padding: const EdgeInsets.fromLTRB(0, 12, 0, 72),
            child: Column(
              children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.pine950, AppColors.pine900],
              ),
            ),
            child: ContentContainer(
              maxWidth: 1020,
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Admin editor',
                          style: AppTextStyles.body(13.5, color: AppColors.sage300, weight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Add or edit one ayat',
                          style: AppTextStyles.display(30, color: AppColors.onPine),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: widget.controller.signOutAdmin,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.onPineSoft,
                    ),
                    child: const Text('Sign out of admin'),
                  ),
                  OutlinedButton(
                    onPressed: widget.onExitAdmin,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.sage300,
                      side: const BorderSide(color: Color(0x66CDE3D2)),
                    ),
                    child: const Text('See reader page'),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
            child: ContentContainer(
              maxWidth: 1020,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AdminSummaryStrip(
                    entries: widget.controller.seededOrLiveCount,
                    published: widget.controller.publishedCount,
                    approved: widget.controller.approvedDraftCount,
                    drafts: widget.controller.draftCount,
                    verified: widget.controller.totalVerifiedTafsirs,
                    pending: widget.controller.totalPendingTafsirs,
                    isLoading: widget.controller.isLoading && widget.controller.entries.isEmpty,
                  ),
                  const SizedBox(height: 12),
                  Form(
                    key: _formKey,
                    // Every part stays alive so typed values survive tab
                    // moves, but only the active part sets the height.
                    // IndexedStack sized to the tallest part, leaving a
                    // blank tail under short parts and under Tools.
                    child: _ActiveOnlyStack(
                      key: const Key('admin-form-sections'),
                      index: _adminStep,
                      children: [
                        _EditorCard(
                          title: 'Ayat details and Facebook link',
                          children: [
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                _field(_surahNum, 'Surah #', required: true, width: 110),
                                _field(_ayahNum, 'Ayah #', required: true, width: 110),
                                _field(_surahName, 'Surah name', required: true, width: 220),
                                _field(_surahArabic, 'Surah Arabic name', width: 200, rtl: true),
                                _field(_topic, 'Primary topic', required: true, width: 220),
                                _field(_topicsCsv, 'Topic tags (comma-separated)', required: true, width: 320),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Column(
                                  key: const Key('admin-status-field'),
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Status',
                                      style: AppTextStyles.body(
                                        13.5,
                                        color: AppColors.adaptiveHeading(context),
                                        weight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(width: 260, child: DropdownButtonFormField<String>(
                                      isExpanded: true,
                                      menuMaxHeight: 240,
                                      value: _status,
                                      decoration: const InputDecoration(isDense: true),
                                  items: const [
                                    DropdownMenuItem(value: 'draft', child: Text('Draft')),
                                    DropdownMenuItem(value: 'approved-draft', child: Text('Approved Draft')),
                                    DropdownMenuItem(value: 'published', child: Text('Published')),
                                  ],
                                      onChanged: (v) => setState(
                                        () => _status = v ?? 'draft',
                                      ),
                                    )),
                                  ],
                                ),
                                InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () => setState(() => _isThematicOpening = !_isThematicOpening),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(minHeight: 48),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Checkbox(
                                          value: _isThematicOpening,
                                          onChanged: (v) => setState(() => _isThematicOpening = v ?? false),
                                        ),
                                        const Flexible(child: Text('Opening question ayat (first 7 days)')),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _field(_statusLabel, 'Status label', required: true),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                _field(_keywordsCsv, 'Keywords (comma-separated)', width: 320),
                                _field(_publishedDate, 'Date (YYYY-MM-DD)', required: true, width: 180),
                                _field(_pubOrder, 'Publication order #', width: 160),
                                _field(_revOrder, 'Revelation rank (optional)', width: 190),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _field(_metaDesc, 'SEO / Open Graph summary'),
                            const SizedBox(height: 10),
                            _field(_fbPostUrl, 'Facebook post URL'),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 12,
                              runSpacing: 10,
                              crossAxisAlignment: WrapCrossAlignment.end,
                              children: [
                                SizedBox(
                                  width: 340,
                                  child: _field(_photoUrl, 'Companion photo URL (Appwrite Storage)'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: _uploadingPhoto ? null : _pickAndUploadPhoto,
                                  icon: const Icon(Icons.upload_rounded, size: 17),
                                  label: Text(
                                    _uploadingPhoto ? 'Uploading...' : 'Upload photo',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _field(_photoAlt, 'Photo alt text'),
                          ],
                        ),
                        _EditorCard(
                          title: 'Step 1: The Question',
                          children: [
                            _field(_qHeadline, 'Headline question', required: true),
                            const SizedBox(height: 10),
                            _field(_qHook, 'Opening hook', maxLines: 3, required: true),
                          ],
                        ),
                        _EditorCard(
                          title: 'Step 2: The Ayat',
                          children: [
                            _field(_arabic, 'Arabic text (RTL)', maxLines: 2, required: true, rtl: true),
                            const SizedBox(height: 10),
                            _field(_translit, 'Transliteration (optional)'),
                            const SizedBox(height: 10),
                            _field(_translation, 'Simple English translation', maxLines: 2, required: true),
                            const SizedBox(height: 10),
                            _field(_translationSrc, 'Translation source note', required: true),
                            const SizedBox(height: 10),
                            _field(_readingNote, 'Optional reading note', maxLines: 2),
                          ],
                        ),
                        _EditorCard(
                          title: 'Step 3: The Context',
                          children: [
                            _field(_ctxPeriod, 'Period / location', required: true),
                            const SizedBox(height: 10),
                            _field(_ctxSummary, 'Context summary', maxLines: 3, required: true),
                            const SizedBox(height: 10),
                            _field(_ctxReason, 'Reason for revelation (mark uncertain when unconfirmed)', maxLines: 3, required: true),
                          ],
                        ),
                        _EditorCard(
                          title: 'Step 4: Five Tafsirs (with Citations)',
                          children: _tafsirs
                              .map(
                                (tf) => Container(
                                  margin: const EdgeInsets.only(bottom: 14),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: AppColors.adaptiveSurface(context),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.adaptiveBorder(context)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 16,
                                        runSpacing: 10,
                                        crossAxisAlignment: WrapCrossAlignment.start,
                                        children: [
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(maxWidth: 300),
                                            child: Text(
                                              tf.name,
                                              style: AppTextStyles.display(
                                                21,
                                                color: AppColors.adaptiveHeading(context),
                                              ),
                                            ),
                                          ),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                'Tafsir status',
                                                style: AppTextStyles.body(
                                                  13,
                                                  color: AppColors.adaptiveHeading(context),
                                                  weight: FontWeight.w600,
                                                ),
                                              ),
                                              SizedBox(width: 220, child: DropdownButtonFormField<String>(
                                                value: tf.status,
                                                decoration: const InputDecoration(isDense: true),
                                                items: const [
                                                  DropdownMenuItem(value: 'verified', child: Text('Verified')),
                                                  DropdownMenuItem(value: 'pending', child: Text('Research pending')),
                                                ],
                                                onChanged: (v) => setState(() => tf.status = v ?? 'pending'),
                                              )),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      _field(tf.summary, 'Summary, then Full tafsir meaning in this site (no PDF)', maxLines: 8),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Words on this site',
                                        style: AppTextStyles.body(
                                          13,
                                          color: AppColors.adaptiveHeading(context),
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                                      DropdownButtonFormField<String>(
                                        value: tf.textKind,
                                        decoration: const InputDecoration(isDense: true),
                                        items: const [
                                          DropdownMenuItem(value: 'exact', child: Text('Exact words from the book')),
                                          DropdownMenuItem(value: 'faithful', child: Text('Full meaning in our words')),
                                          DropdownMenuItem(value: 'summary', child: Text('Short summary only')),
                                        ],
                                        onChanged: (v) => setState(() => tf.textKind = v ?? 'faithful'),
                                      ),
                                      const SizedBox(height: 8),
                                      _field(tf.quotedPhrase, 'Short quoted phrase (optional)'),
                                      const SizedBox(height: 8),
                                      _field(tf.citation, 'Citation'),
                                      const SizedBox(height: 8),
                                      _field(tf.sourceUrl, 'Verified source URL'),
                                      const SizedBox(height: 8),
                                      _field(tf.sourceNote, 'Source note (how the text was checked)'),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        _EditorCard(
                          title: 'Step 5: Where They Agree and Differ',
                          children: [
                            _field(_agreeLines, 'Points of agreement (one per line)', maxLines: 3, required: true),
                            const SizedBox(height: 10),
                            _field(_differLines, 'Differences in focus (one per line)', maxLines: 3, required: true),
                            const SizedBox(height: 10),
                            _field(_compareNote, 'Research transparency note', maxLines: 2),
                          ],
                        ),
                        _EditorCard(
                          title: 'Step 6: What This Means For You & Lessons (3-5 bullets)',
                          children: [
                            _field(_reflectionLines, 'Reflection paragraphs (blank line between paragraphs)', maxLines: 5, required: true),
                            const SizedBox(height: 14),
                            Text(
                              'Lessons from this Ayat (3 to 5 bullets from researched tafsirs only)',
                              style: AppTextStyles.body(
                                13.5,
                                color: AppColors.adaptiveHeading(context),
                                weight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...List.generate(
                              _lessons.length,
                              (i) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: _field(_lessons[i].text, 'Lesson ${i + 1}'),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      flex: 2,
                                      child: _field(_lessons[i].sources, 'Source tafsir(s)'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        _EditorCard(
                          title: 'Step 7: Think About It',
                          children: [
                            _field(_closingQ, 'Closing question', maxLines: 2, required: true),
                            const SizedBox(height: 10),
                            _field(_closingInv, 'Closing invitation', required: true),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (_adminStep == 8) ...[
                    const SizedBox(height: 4),
                    Text('Tools', style: AppTextStyles.display(28, color: AppColors.adaptiveHeading(context))),
                    const SizedBox(height: 4),
                    Text('Checks, caption, queue and inbox. Nothing here changes the 7 steps.', style: AppTextStyles.body(14.5, color: AppColors.adaptiveInkSoft(context), height: 1.45)),
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: AppColors.borderStrong),
                    const SizedBox(height: 18),
                  ],
                  if (_adminStep == 8) AdminOpsPanel(
                    controller: widget.controller,
                    activeEntry: _selectedSlug == null
                        ? null
                        : widget.controller.findBySlug(_selectedSlug!),
                    onSelectEntry: _loadEntry,
                  ),
                ],
              ),
            ),
          ),
                const SizedBox(height: 8),
                const SiteFooter(),
              ],
            ),
          ),
        ),
        Container(
          key: const Key('admin-save-bar'),
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.adaptiveSurface(context),
            border: Border(top: BorderSide(color: AppColors.adaptiveBorder(context))),
            boxShadow: [BoxShadow(color: Color(0x1A06231A), blurRadius: 18, offset: Offset(0, -6))],
          ),
          padding: EdgeInsets.fromLTRB(MediaQuery.sizeOf(context).width < 600 ? 12 : 20, 8, MediaQuery.sizeOf(context).width < 600 ? 12 : 20, 8 + MediaQuery.paddingOf(context).bottom),
          child: ContentContainer(
            maxWidth: 1020,
            padding: EdgeInsets.zero,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 14,
              runSpacing: 8,
              children: [
                Text(
                  _selectedSlug == null
                      ? (MediaQuery.sizeOf(context).width < 600 ? 'New ayat' : 'New ayat, not saved yet')
                      : MediaQuery.sizeOf(context).width < 600 ? 'Ayat $_selectedSlug' : 'Editing ayat $_selectedSlug',
                  style: AppTextStyles.body(
                    14,
                    color: AppColors.adaptiveInk(context),
                    weight: FontWeight.w600,
                  ),
                ),
                Wrap(spacing: 8, children: [
                  OutlinedButton(onPressed: _adminStep == 0 ? null : () => _goToStep(_adminStep - 1), child: const Text('Back')),
                  OutlinedButton(onPressed: _adminStep >= _stepLabels.length - 1 ? null : () => _goToStep(_adminStep + 1), child: Text(MediaQuery.sizeOf(context).width < 600 ? 'Next' : 'Next part')),
                ]),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.pine900,
                    foregroundColor: AppColors.onPine,
                    padding: EdgeInsets.symmetric(
                      horizontal: MediaQuery.sizeOf(context).width < 600 ? 18 : 28,
                      vertical: MediaQuery.sizeOf(context).width < 600 ? 12 : 16,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.save_outlined, size: 18),
                  label: Text(
                    _saving ? 'Saving...' : (MediaQuery.sizeOf(context).width < 600 ? 'Save' : 'Save this ayat'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    bool required = false,
    bool rtl = false,
    double? width,
  }) {
    // The label always sits above the field, in plain sight, so it can
    // never hide behind typed text or shrink into the border.
    final field = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          required ? '$label *' : label,
          style: AppTextStyles.body(
            13.5,
            color: AppColors.adaptiveHeading(context),
            weight: FontWeight.w600,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          style: rtl
              ? AppTextStyles.arabic(20, color: AppColors.adaptiveHeading(context), height: 1.7)
              : null,
          // Focused fields scroll clear of the sticky search and
          // tabs above and the save bar below.
          scrollPadding: const EdgeInsets.fromLTRB(0, 96, 0, 160),
          decoration: const InputDecoration(isDense: true),
          validator: required
              ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
              : null,
        ),
      ],
    );
    if (width != null) {
      return SizedBox(width: width, child: field);
    }
    return field;
  }
}

/// Keeps every child alive (field state survives) while only the
/// active child contributes height. An index past the last child,
/// such as Tools, shows none of them and takes no height.
class _ActiveOnlyStack extends StatelessWidget {
  const _ActiveOnlyStack({super.key, required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        for (var i = 0; i < children.length; i++)
          Offstage(
            offstage: i != index,
            child: TickerMode(enabled: i == index, child: children[i]),
          ),
      ],
    );
  }
}

class _EditorCard extends StatefulWidget {
  const _EditorCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  State<_EditorCard> createState() => _EditorCardState();
}

class _EditorCardState extends State<_EditorCard> {
  bool _open = true;

  @override
  void initState() {
    super.initState();
    _open = PageStorage.of(context).readState(context, identifier: widget.title) as bool? ?? true;
  }

  void _toggle() {
    setState(() => _open = !_open);
    PageStorage.of(context).writeState(context, _open, identifier: widget.title);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.adaptiveSurface(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.adaptiveBorder(context)),
        boxShadow: const [
          BoxShadow(color: Color(0x1406231A), blurRadius: 14, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _toggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: AppTextStyles.body(15.5,
                          color: AppColors.adaptiveHeading(context), weight: FontWeight.w700),
                    ),
                  ),
                  Text(_open ? 'Hide' : 'Show',
                      style: AppTextStyles.body(14,
                          color: AppColors.adaptiveAccent(context),
                          weight: FontWeight.w700)),
                  const SizedBox(width: 4),
                  Icon(_open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                      color: AppColors.adaptiveAccent(context), size: 24),
                ],
              ),
            ),
          ),
          if (_open) ...[
            Divider(height: 1, color: AppColors.adaptiveBorder(context)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: widget.children,
              ),
            ),
          ],
        ],
      ),
    );
  }
}


class _AdminSummaryStrip extends StatelessWidget {
  const _AdminSummaryStrip({
    required this.entries,
    required this.published,
    required this.approved,
    required this.drafts,
    required this.verified,
    required this.pending,
    this.isLoading = false,
  });

  final int entries;
  final int published;
  final int approved;
  final int drafts;
  final int verified;
  final int pending;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    Widget item(String label, String value) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: AppTextStyles.body(13.5,
                  color: AppColors.adaptiveAccent(context),
                  weight: FontWeight.w700,
                  letterSpacing: 0.1)),
          const SizedBox(height: 2),
          Text(value, style: AppTextStyles.display(20, color: AppColors.adaptiveHeading(context), weight: FontWeight.w600)),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.adaptiveSurface(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.adaptiveBorder(context)),
      ),
      child: Wrap(
        spacing: 28,
        runSpacing: 10,
        children: [
          item('Entries', isLoading ? 'Loading' : '$entries / 6,236'),
          item('Published', isLoading ? '…' : '$published'),
          item('Approved', isLoading ? '…' : '$approved'),
          item('Drafts', isLoading ? '…' : '$drafts'),
          item('Tafsirs checked', isLoading ? 'Loading' : '$verified checked, $pending pending'),
        ],
      ),
    );
  }
}

class _TafsirFields {
  _TafsirFields({required this.name});

  final String name;
  String? id;
  String status = 'pending';
  String textKind = 'faithful';
  final summary = TextEditingController();
  final quotedPhrase = TextEditingController();
  final citation = TextEditingController();
  final sourceUrl = TextEditingController();
  final sourceNote = TextEditingController();

  void reset() {
    id = null;
    status = 'pending';
    textKind = 'faithful';
    summary.clear();
    quotedPhrase.clear();
    citation.clear();
    sourceUrl.clear();
    sourceNote.clear();
  }

  void load(TafsirCitation c) {
    id = c.id;
    status = c.status;
    textKind = c.textKind;
    summary.text = c.summary;
    quotedPhrase.text = c.quotedPhrase ?? '';
    citation.text = c.citation;
    sourceUrl.text = c.sourceUrl ?? '';
    sourceNote.text = c.sourceNote;
  }

  TafsirCitation toCitation() {
    final (author, era) = switch (name) {
      'Tafsir Ibn Kathir' => ("Isma'il ibn Kathir", '14th century CE'),
      'Maariful Quran' => ('Mufti Muhammad Shafi Usmani', '20th century CE'),
      'Tafsir al-Jalalayn' => (
        'Jalal al-Din al-Mahalli & Jalal al-Din al-Suyuti',
        '15th-16th century CE'
      ),
      "Tafsir as-Sa'di" => ("Abd ar-Rahman ibn Nasir as-Sa'di", '20th century CE'),
      _ => ('Hafiz Salahuddin Yusuf', '20th century CE'),
    };
    return TafsirCitation(
      id: id,
      name: name,
      author: author,
      era: era,
      status: status,
      summary: summary.text.trim(),
      quotedPhrase:
          quotedPhrase.text.trim().isEmpty ? null : quotedPhrase.text.trim(),
      citation: citation.text.trim(),
      sourceUrl: sourceUrl.text.trim().isEmpty ? null : sourceUrl.text.trim(),
      sourceNote: sourceNote.text.trim(),
      textKind: textKind,
    );
  }

  void dispose() {
    summary.dispose();
    quotedPhrase.dispose();
    citation.dispose();
    sourceUrl.dispose();
    sourceNote.dispose();
  }
}

class _LessonFields {
  final text = TextEditingController();
  final sources = TextEditingController();

  void reset() {
    text.clear();
    sources.clear();
  }

  void dispose() {
    text.dispose();
    sources.dispose();
  }
}
