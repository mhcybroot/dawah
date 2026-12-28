import '../l10n/app_strings.dart';
import 'dart:convert';

import 'reader_extras.dart';

class SourceLink {
  const SourceLink({required this.label, required this.url});

  final String label;
  final String url;

  factory SourceLink.fromJson(Map<String, dynamic> json) {
    return SourceLink(
      label: (json['label'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {'label': label, 'url': url};
}

class TafsirCitation {
  const TafsirCitation({
    required this.name,
    required this.author,
    required this.era,
    required this.status,
    required this.summary,
    this.quotedPhrase,
    required this.citation,
    this.sourceUrl,
    this.sourceNote = '',
    this.textKind = 'faithful',
    this.id,
  });

  final String? id;
  final String name;
  final String author;
  final String era;
  final String status; // 'verified' | 'pending'
  final String summary;
  final String? quotedPhrase;
  final String citation;
  final String? sourceUrl;
  final String sourceNote;

  /// How the words on this site relate to the source book:
  /// 'exact' word for word, 'faithful' full meaning in our words,
  /// 'summary' short summary only. Never claim exact when it is not.
  final String textKind;

  bool get isExactText => textKind == 'exact';

  /// True when the words actually shown carry the full meaning
  /// section, whatever an older Appwrite row stored as textKind.
  /// The reader label must describe the text on screen, never a
  /// stale stored value, so a full meaning can never be labelled
  /// as a short summary still to add.
  bool get hasFullMeaning {
    final lower = summary.toLowerCase();
    return lower.contains('full tafsir meaning') ||
        lower.contains('full meaning of this tafsir') ||
        lower.contains('full tafsir text');
  }

  bool get isSummaryOnly => !hasFullMeaning && textKind == 'summary';
  String get textKindLabelKey => switch (textKind) {
        'exact' => 'tafsir_text_exact',
        'summary' when !hasFullMeaning => 'tafsir_text_summary',
        _ => 'tafsir_text_faithful',
      };

  bool get isVerified => status == 'verified';
  bool get isPending => !isVerified;

  TafsirCitation copyWith({
    String? id,
    String? name,
    String? author,
    String? era,
    String? status,
    String? summary,
    String? quotedPhrase,
    String? citation,
    String? sourceUrl,
    String? sourceNote,
    String? textKind,
  }) {
    return TafsirCitation(
      id: id ?? this.id,
      name: name ?? this.name,
      author: author ?? this.author,
      era: era ?? this.era,
      status: status ?? this.status,
      summary: summary ?? this.summary,
      quotedPhrase: quotedPhrase ?? this.quotedPhrase,
      citation: citation ?? this.citation,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      sourceNote: sourceNote ?? this.sourceNote,
      textKind: textKind ?? this.textKind,
    );
  }

  factory TafsirCitation.fromJson(Map<String, dynamic> json) {
    final quote = json['quotedPhrase']?.toString().trim();
    final url = json['sourceUrl']?.toString().trim();
    return TafsirCitation(
      id: json[r'$id']?.toString() ?? json['id']?.toString(),
      name: (json['name'] ?? '').toString(),
      author: (json['author'] ?? '').toString(),
      era: (json['era'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
      summary: (json['summary'] ?? '').toString(),
      quotedPhrase: (quote == null || quote.isEmpty) ? null : quote,
      citation: (json['citation'] ?? '').toString(),
      sourceUrl: (url == null || url.isEmpty) ? null : url,
      sourceNote: (json['sourceNote'] ?? '').toString(),
      textKind: _normalizedTextKind(json),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'author': author,
    'era': era,
    'status': status,
    'summary': summary,
    'quotedPhrase': quotedPhrase,
    'citation': citation,
    'sourceUrl': sourceUrl,
    'sourceNote': sourceNote,
    'textKind': textKind,
  };

  /// Appwrite payload. textKind stays out until that column exists
  /// in the live collection, unknown attributes break admin save.
  Map<String, dynamic> toAppwriteJson() => toJson()..remove('textKind');
}

String _normalizedTextKind(Map<String, dynamic> json) {
  final stored = (json['textKind'] ?? '').toString().trim().toLowerCase();
  if (stored == 'exact') return 'exact';
  final summary = (json['summary'] ?? '').toString().toLowerCase();
  final hasFull = summary.contains('full tafsir meaning') ||
      summary.contains('full meaning of this tafsir') ||
      summary.contains('full tafsir text');
  if (hasFull) return 'faithful';
  if (stored == 'faithful' || stored == 'summary') return stored;
  return 'summary';
}

class LessonItem {
  const LessonItem({required this.text, required this.sourceTafsirs});

  final String text;
  final String sourceTafsirs;

  factory LessonItem.fromJson(Map<String, dynamic> json) {
    return LessonItem(
      text: (json['text'] ?? '').toString(),
      sourceTafsirs: (json['sourceTafsirs'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'text': text,
    'sourceTafsirs': sourceTafsirs,
  };
}

class Step1Question {
  const Step1Question({required this.headline, required this.hook});

  final String headline;
  final String hook;

  factory Step1Question.fromJson(Map<String, dynamic> json) {
    return Step1Question(
      headline: (json['headline'] ?? '').toString(),
      hook: (json['hook'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {'headline': headline, 'hook': hook};
}

class Step2Ayat {
  const Step2Ayat({
    required this.arabic,
    this.transliteration,
    required this.translation,
    required this.translationSource,
    required this.reference,
    this.readingNote = '',
  });

  final String arabic;
  final String? transliteration;
  final String translation;
  final String translationSource;
  final String reference;
  final String readingNote;

  factory Step2Ayat.fromJson(Map<String, dynamic> json) {
    final translit = json['transliteration']?.toString().trim();
    return Step2Ayat(
      arabic: (json['arabic'] ?? '').toString(),
      transliteration: (translit == null || translit.isEmpty) ? null : translit,
      translation: (json['translation'] ?? '').toString(),
      translationSource: (json['translationSource'] ?? '').toString(),
      reference: (json['reference'] ?? '').toString(),
      readingNote: (json['readingNote'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'arabic': arabic,
    'transliteration': transliteration,
    'translation': translation,
    'translationSource': translationSource,
    'reference': reference,
    'readingNote': readingNote,
  };
}

class Step3Context {
  const Step3Context({
    required this.period,
    required this.periodCertainty,
    required this.summary,
    required this.reasonForRevelation,
    required this.reasonCertainty,
    required this.sources,
  });

  final String period;
  final String periodCertainty;
  final String summary;
  final String reasonForRevelation;
  final String reasonCertainty;
  final List<SourceLink> sources;

  factory Step3Context.fromJson(Map<String, dynamic> json) {
    final rawSources = json['sources'];
    final parsedSources = <SourceLink>[];
    if (rawSources is List) {
      for (final item in rawSources) {
        if (item is Map<String, dynamic>) {
          parsedSources.add(SourceLink.fromJson(item));
        }
      }
    }
    return Step3Context(
      period: (json['period'] ?? '').toString(),
      periodCertainty: (json['periodCertainty'] ?? 'uncertain').toString(),
      summary: (json['summary'] ?? '').toString(),
      reasonForRevelation: (json['reasonForRevelation'] ?? '').toString(),
      reasonCertainty: (json['reasonCertainty'] ?? 'uncertain').toString(),
      sources: parsedSources,
    );
  }

  Map<String, dynamic> toJson() => {
    'period': period,
    'periodCertainty': periodCertainty,
    'summary': summary,
    'reasonForRevelation': reasonForRevelation,
    'reasonCertainty': reasonCertainty,
    'sources': sources.map((s) => s.toJson()).toList(),
  };
}

class Step5Comparison {
  const Step5Comparison({
    required this.agree,
    required this.differ,
    required this.note,
  });

  final List<String> agree;
  final List<String> differ;
  final String note;

  factory Step5Comparison.fromJson(Map<String, dynamic> json) {
    return Step5Comparison(
      agree: AyatEntry._toStringList(json['agree']),
      differ: AyatEntry._toStringList(json['differ']),
      note: (json['note'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'agree': agree,
    'differ': differ,
    'note': note,
  };
}

class Step6Reflection {
  const Step6Reflection({required this.paragraphs});

  final List<String> paragraphs;

  factory Step6Reflection.fromJson(Map<String, dynamic> json) {
    return Step6Reflection(
      paragraphs: AyatEntry._toStringList(json['paragraphs']),
    );
  }

  Map<String, dynamic> toJson() => {'paragraphs': paragraphs};
}

class Step7ClosingQuestion {
  const Step7ClosingQuestion({required this.question, required this.invitation});

  final String question;
  final String invitation;

  factory Step7ClosingQuestion.fromJson(Map<String, dynamic> json) {
    return Step7ClosingQuestion(
      question: (json['question'] ?? '').toString(),
      invitation: (json['invitation'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'question': question,
    'invitation': invitation,
  };
}

class FacebookInfo {
  const FacebookInfo({this.postUrl, this.photo, this.photoAlt = ''});

  final String? postUrl;
  final String? photo;
  final String photoAlt;

  factory FacebookInfo.fromJson(Map<String, dynamic> json) {
    final post = json['postUrl']?.toString().trim();
    final photo = json['photo']?.toString().trim();
    return FacebookInfo(
      postUrl: (post == null || post.isEmpty) ? null : post,
      photo: (photo == null || photo.isEmpty) ? null : photo,
      photoAlt: (json['photoAlt'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'postUrl': postUrl,
    'photo': photo,
    'photoAlt': photoAlt,
  };
}

/// Complete domain record for a single Quran ayat page in 7 ordered steps.
class AyatEntry {
  const AyatEntry({
    required this.slug,
    required this.surahNumber,
    required this.surahName,
    required this.surahArabicName,
    required this.ayahNumber,
    required this.reference,
    required this.topic,
    required this.topics,
    required this.keywords,
    required this.status,
    required this.statusLabel,
    required this.publishedDate,
    this.isPinned = false,
    required this.isThematicOpening,
    required this.publicationOrder,
    this.revelationOrder,
    this.revelationOrderNote = '',
    required this.facebook,
    required this.metaDescription,
    required this.step1Question,
    required this.step2Ayat,
    required this.step3Context,
    required this.step4Tafsirs,
    required this.step5Comparison,
    required this.step6Reflection,
    required this.lessons,
    required this.step7ClosingQuestion,
    this.photoFileId,
    this.audioRecitationUrl,
    this.audioReciter,
    this.relatedAyatRefs = const [],
    this.relatedHadiths = const [],
    this.dawahAngle = '',
    this.dawahFormat = '',
  });

  final String slug;
  final int surahNumber;
  final String surahName;
  final String surahArabicName;
  final int ayahNumber;
  final String reference;
  final String topic;
  final List<String> topics;
  final List<String> keywords;
  final String status; // 'published' | 'approved-draft' | 'draft'
  final String statusLabel;
  final String publishedDate;
  final bool isPinned;
  final bool isThematicOpening;
  final int publicationOrder;
  final int? revelationOrder;
  final String revelationOrderNote;
  final FacebookInfo facebook;
  final String metaDescription;
  final Step1Question step1Question;
  final Step2Ayat step2Ayat;
  final Step3Context step3Context;
  final List<TafsirCitation> step4Tafsirs;
  final Step5Comparison step5Comparison;
  final Step6Reflection step6Reflection;
  final List<LessonItem> lessons;
  final Step7ClosingQuestion step7ClosingQuestion;
  final String? photoFileId;
  final String? audioRecitationUrl;
  final String? audioReciter;
  final List<String> relatedAyatRefs;
  final List<RelatedHadith> relatedHadiths;
  final String dawahAngle;
  final String dawahFormat;

  String get normalizedStatus =>
      status.trim().toLowerCase().replaceAll('_', '-').replaceAll(' ', '-');
  bool get isPublished =>
      normalizedStatus == 'published' ||
      (facebook.postUrl != null && facebook.postUrl!.trim().isNotEmpty);
  bool get isApprovedDraft =>
      normalizedStatus == 'approved-draft' || normalizedStatus == 'approved';
  String get shortRef => '$surahNumber:$ayahNumber';

  String get displayOrderLabel => localizedOrderLabel;
  String get localizedOrderLabel {
    if (revelationOrder != null) {
      return AppStrings.t('order_revelation', {'n': revelationOrder});
    }
    return AppStrings.t(
        isThematicOpening ? 'order_opening' : 'order_entry',
        {'n': publicationOrder});
  }

  int get verifiedTafsirCount =>
      step4Tafsirs.where((t) => t.isVerified).length;

  int get pendingTafsirCount =>
      step4Tafsirs.where((t) => t.isPending).length;

  /// Search haystack matching surah, ayat number, topic, keywords, question,
  /// translation, tafsir names, and lessons.
  String get searchText {
    final parts = <String>[
      slug,
      shortRef,
      '$surahNumber',
      '$ayahNumber',
      surahName,
      surahArabicName,
      reference,
      topic,
      topics.join(' '),
      keywords.join(' '),
      step1Question.headline,
      step1Question.hook,
      step2Ayat.translation,
      step2Ayat.arabic,
      lessons.map((l) => l.text).join(' '),
    ];
    return parts.join(' ').toLowerCase();
  }

  AyatEntry copyWith({
    String? slug,
    int? surahNumber,
    String? surahName,
    String? surahArabicName,
    int? ayahNumber,
    String? reference,
    String? topic,
    List<String>? topics,
    List<String>? keywords,
    String? status,
    String? statusLabel,
    String? publishedDate,
    bool? isPinned,
    bool? isThematicOpening,
    int? publicationOrder,
    int? revelationOrder,
    String? revelationOrderNote,
    FacebookInfo? facebook,
    String? metaDescription,
    Step1Question? step1Question,
    Step2Ayat? step2Ayat,
    Step3Context? step3Context,
    List<TafsirCitation>? step4Tafsirs,
    Step5Comparison? step5Comparison,
    Step6Reflection? step6Reflection,
    List<LessonItem>? lessons,
    Step7ClosingQuestion? step7ClosingQuestion,
    String? photoFileId,
    String? audioRecitationUrl,
    String? audioReciter,
    List<String>? relatedAyatRefs,
    List<RelatedHadith>? relatedHadiths,
    String? dawahAngle,
    String? dawahFormat,
  }) {
    return AyatEntry(
      slug: slug ?? this.slug,
      surahNumber: surahNumber ?? this.surahNumber,
      surahName: surahName ?? this.surahName,
      surahArabicName: surahArabicName ?? this.surahArabicName,
      ayahNumber: ayahNumber ?? this.ayahNumber,
      reference: reference ?? this.reference,
      topic: topic ?? this.topic,
      topics: topics ?? this.topics,
      keywords: keywords ?? this.keywords,
      status: status ?? this.status,
      statusLabel: statusLabel ?? this.statusLabel,
      publishedDate: publishedDate ?? this.publishedDate,
      isPinned: isPinned ?? this.isPinned,
      isThematicOpening: isThematicOpening ?? this.isThematicOpening,
      publicationOrder: publicationOrder ?? this.publicationOrder,
      revelationOrder: revelationOrder ?? this.revelationOrder,
      revelationOrderNote: revelationOrderNote ?? this.revelationOrderNote,
      facebook: facebook ?? this.facebook,
      metaDescription: metaDescription ?? this.metaDescription,
      step1Question: step1Question ?? this.step1Question,
      step2Ayat: step2Ayat ?? this.step2Ayat,
      step3Context: step3Context ?? this.step3Context,
      step4Tafsirs: step4Tafsirs ?? this.step4Tafsirs,
      step5Comparison: step5Comparison ?? this.step5Comparison,
      step6Reflection: step6Reflection ?? this.step6Reflection,
      lessons: lessons ?? this.lessons,
      step7ClosingQuestion: step7ClosingQuestion ?? this.step7ClosingQuestion,
      photoFileId: photoFileId ?? this.photoFileId,
      audioRecitationUrl: audioRecitationUrl ?? this.audioRecitationUrl,
      audioReciter: audioReciter ?? this.audioReciter,
      relatedAyatRefs: relatedAyatRefs ?? this.relatedAyatRefs,
      relatedHadiths: relatedHadiths ?? this.relatedHadiths,
      dawahAngle: dawahAngle ?? this.dawahAngle,
      dawahFormat: dawahFormat ?? this.dawahFormat,
    );
  }

  /// Parses nested seed JSON (`assets/seed/*.json`).
  factory AyatEntry.fromJson(Map<String, dynamic> json) {
    final rawTafsirs = json['step4Tafsirs'];
    final tafsirs = <TafsirCitation>[];
    if (rawTafsirs is List) {
      for (final item in rawTafsirs) {
        if (item is Map<String, dynamic>) {
          tafsirs.add(TafsirCitation.fromJson(item));
        }
      }
    }

    final rawLessons = json['lessons'];
    final lessons = <LessonItem>[];
    if (rawLessons is List) {
      for (final item in rawLessons) {
        if (item is Map<String, dynamic>) {
          lessons.add(LessonItem.fromJson(item));
        }
      }
    }

    final hadiths = _decodeListOfMaps(json['relatedHadiths'])
        .map(RelatedHadith.fromJson)
        .toList();

    return AyatEntry(
      slug: (json['slug'] ?? '').toString(),
      surahNumber: _toInt(json['surahNumber']),
      surahName: (json['surahName'] ?? '').toString(),
      surahArabicName: (json['surahArabicName'] ?? '').toString(),
      ayahNumber: _toInt(json['ayahNumber']),
      reference: (json['reference'] ?? '').toString(),
      topic: (json['topic'] ?? '').toString(),
      topics: _toStringList(json['topics']),
      keywords: _toStringList(json['keywords']),
      status: (json['status'] ?? 'draft').toString(),
      statusLabel: (json['statusLabel'] ?? '').toString(),
      publishedDate: (json['publishedDate'] ?? '').toString(),
      isPinned: json['isPinned'] == true,
      isThematicOpening: json['isThematicOpening'] == true,
      publicationOrder: _toInt(json['publicationOrder'], fallback: 1),
      revelationOrder: json['revelationOrder'] == null
          ? null
          : _toInt(json['revelationOrder']),
      revelationOrderNote: (json['revelationOrderNote'] ?? '').toString(),
      facebook: FacebookInfo.fromJson(
        _asMap(json['facebook']),
      ),
      metaDescription: (json['metaDescription'] ?? '').toString(),
      step1Question: Step1Question.fromJson(_asMap(json['step1Question'])),
      step2Ayat: Step2Ayat.fromJson(_asMap(json['step2Ayat'])),
      step3Context: Step3Context.fromJson(_asMap(json['step3Context'])),
      step4Tafsirs: tafsirs,
      step5Comparison: Step5Comparison.fromJson(
        _asMap(json['step5Comparison']),
      ),
      step6Reflection: Step6Reflection.fromJson(
        _asMap(json['step6Reflection']),
      ),
      lessons: lessons,
      step7ClosingQuestion: Step7ClosingQuestion.fromJson(
        _asMap(json['step7ClosingQuestion']),
      ),
      photoFileId: json['photoFileId']?.toString(),
      audioRecitationUrl: _nonEmpty(json['audioRecitationUrl']),
      audioReciter: _nonEmpty(json['audioReciter']),
      relatedAyatRefs: _toStringList(json['relatedAyatRefs']),
      relatedHadiths: hadiths,
      dawahAngle: (json['dawahAngle'] ?? '').toString(),
      dawahFormat: (json['dawahFormat'] ?? '').toString(),
    );
  }

  /// Parses flat Appwrite document + linked `tafsir_citations` rows.
  factory AyatEntry.fromAppwriteDocument(
    Map<String, dynamic> doc,
    List<TafsirCitation> linkedTafsirs,
  ) {
    final sources = _decodeListOfMaps(doc['contextSourcesJson'])
        .map(SourceLink.fromJson)
        .toList();
    final lessons = _decodeListOfMaps(doc['lessonsJson'])
        .map(LessonItem.fromJson)
        .toList();
    final hadiths = _decodeListOfMaps(doc['relatedHadithsJson'])
        .map(RelatedHadith.fromJson)
        .toList();

    return AyatEntry(
      slug: (doc['slug'] ?? doc[r'$id'] ?? '').toString(),
      surahNumber: _toInt(doc['surahNumber']),
      surahName: (doc['surahName'] ?? '').toString(),
      surahArabicName: (doc['surahArabicName'] ?? '').toString(),
      ayahNumber: _toInt(doc['ayahNumber']),
      reference: (doc['reference'] ?? '').toString(),
      topic: (doc['topic'] ?? '').toString(),
      topics: _toStringList(doc['topics']),
      keywords: _toStringList(doc['keywords']),
      status: (doc['status'] ?? 'draft').toString(),
      statusLabel: (doc['statusLabel'] ?? '').toString(),
      publishedDate: (doc['publishedDate'] ?? '').toString(),
      isPinned: doc['isPinned'] == true,
      isThematicOpening: doc['isThematicOpening'] == true,
      publicationOrder: _toInt(doc['publicationOrder'], fallback: 1),
      revelationOrder: doc['revelationOrder'] == null
          ? null
          : _toInt(doc['revelationOrder']),
      revelationOrderNote: (doc['revelationOrderNote'] ?? '').toString(),
      facebook: FacebookInfo(
        postUrl: _nonEmpty(doc['facebookPostUrl']),
        photo: _nonEmpty(doc['photoUrl']),
        photoAlt: (doc['photoAlt'] ?? '').toString(),
      ),
      metaDescription: (doc['metaDescription'] ?? '').toString(),
      step1Question: Step1Question(
        headline: (doc['questionHeadline'] ?? '').toString(),
        hook: (doc['questionHook'] ?? '').toString(),
      ),
      step2Ayat: Step2Ayat(
        arabic: (doc['arabicText'] ?? '').toString(),
        transliteration: _nonEmpty(doc['transliteration']),
        translation: (doc['englishTranslation'] ?? '').toString(),
        translationSource: (doc['translationSource'] ?? '').toString(),
        reference: (doc['reference'] ?? '').toString(),
        readingNote: (doc['readingNote'] ?? '').toString(),
      ),
      step3Context: Step3Context(
        period: (doc['contextPeriod'] ?? '').toString(),
        periodCertainty: (doc['periodCertainty'] ?? 'uncertain').toString(),
        summary: (doc['contextSummary'] ?? '').toString(),
        reasonForRevelation: (doc['reasonForRevelation'] ?? '').toString(),
        reasonCertainty: (doc['reasonCertainty'] ?? 'uncertain').toString(),
        sources: sources,
      ),
      step4Tafsirs: linkedTafsirs,
      step5Comparison: Step5Comparison(
        agree: _toStringList(doc['comparisonAgree']),
        differ: _toStringList(doc['comparisonDiffer']),
        note: (doc['comparisonNote'] ?? '').toString(),
      ),
      step6Reflection: Step6Reflection(
        paragraphs: _toStringList(doc['reflectionParagraphs']),
      ),
      lessons: lessons,
      step7ClosingQuestion: Step7ClosingQuestion(
        question: (doc['closingQuestion'] ?? '').toString(),
        invitation: (doc['closingInvitation'] ?? '').toString(),
      ),
      photoFileId: _nonEmpty(doc['photoFileId']),
      audioRecitationUrl: _nonEmpty(doc['audioRecitationUrl']),
      audioReciter: _nonEmpty(doc['audioReciter']),
      relatedAyatRefs: _toStringList(doc['relatedAyatRefs']),
      relatedHadiths: hadiths,
      dawahAngle: (doc['dawahAngle'] ?? '').toString(),
      dawahFormat: (doc['dawahFormat'] ?? '').toString(),
    );
  }

  /// Flat document map matching `appwrite/collections.json` -> `ayat_entries`.
  /// Local-only fields (audio, related refs, dawah angle) stay out: Appwrite
  /// rejects unknown attributes, which broke admin save.
  Map<String, dynamic> toAppwriteDocument() => {
    'slug': slug,
    'surahNumber': surahNumber,
    'surahName': surahName,
    'surahArabicName': surahArabicName,
    'ayahNumber': ayahNumber,
    'reference': reference,
    'topic': topic,
    'topics': topics,
    'keywords': keywords,
    'status': status,
    'statusLabel': statusLabel,
    'publishedDate': publishedDate,
    'isPinned': isPinned,
    'isThematicOpening': isThematicOpening,
    'publicationOrder': publicationOrder,
    'revelationOrder': revelationOrder,
    'revelationOrderNote': revelationOrderNote,
    'facebookPostUrl': facebook.postUrl,
    'photoFileId': photoFileId,
    'photoUrl': facebook.photo,
    'photoAlt': facebook.photoAlt,
    'metaDescription': metaDescription,
    'questionHeadline': step1Question.headline,
    'questionHook': step1Question.hook,
    'arabicText': step2Ayat.arabic,
    'transliteration': step2Ayat.transliteration,
    'englishTranslation': step2Ayat.translation,
    'translationSource': step2Ayat.translationSource,
    'readingNote': step2Ayat.readingNote,
    'contextPeriod': step3Context.period,
    'periodCertainty': step3Context.periodCertainty,
    'contextSummary': step3Context.summary,
    'reasonForRevelation': step3Context.reasonForRevelation,
    'reasonCertainty': step3Context.reasonCertainty,
    'contextSourcesJson': jsonEncode(
      step3Context.sources.map((s) => s.toJson()).toList(),
    ),
    'comparisonAgree': step5Comparison.agree,
    'comparisonDiffer': step5Comparison.differ,
    'comparisonNote': step5Comparison.note,
    'reflectionParagraphs': step6Reflection.paragraphs,
    'lessonsJson': jsonEncode(lessons.map((l) => l.toJson()).toList()),
    'closingQuestion': step7ClosingQuestion.question,
    'closingInvitation': step7ClosingQuestion.invitation,
  };

  Map<String, dynamic> toJson() => {
    'slug': slug,
    'surahNumber': surahNumber,
    'surahName': surahName,
    'surahArabicName': surahArabicName,
    'ayahNumber': ayahNumber,
    'reference': reference,
    'topic': topic,
    'topics': topics,
    'keywords': keywords,
    'status': status,
    'statusLabel': statusLabel,
    'publishedDate': publishedDate,
    'isPinned': isPinned,
    'isThematicOpening': isThematicOpening,
    'publicationOrder': publicationOrder,
    'revelationOrder': revelationOrder,
    'revelationOrderNote': revelationOrderNote,
    'facebook': facebook.toJson(),
    'metaDescription': metaDescription,
    'step1Question': step1Question.toJson(),
    'step2Ayat': step2Ayat.toJson(),
    'step3Context': step3Context.toJson(),
    'step4Tafsirs': step4Tafsirs.map((t) => t.toJson()).toList(),
    'step5Comparison': step5Comparison.toJson(),
    'step6Reflection': step6Reflection.toJson(),
    'lessons': lessons.map((l) => l.toJson()).toList(),
    'step7ClosingQuestion': step7ClosingQuestion.toJson(),
    if (audioRecitationUrl != null) 'audioRecitationUrl': audioRecitationUrl,
    if (audioReciter != null) 'audioReciter': audioReciter,
    if (relatedAyatRefs.isNotEmpty) 'relatedAyatRefs': relatedAyatRefs,
    if (relatedHadiths.isNotEmpty)
      'relatedHadiths': relatedHadiths.map((h) => h.toJson()).toList(),
    if (dawahAngle.isNotEmpty) 'dawahAngle': dawahAngle,
    if (dawahFormat.isNotEmpty) 'dawahFormat': dawahFormat,
  };

  static int _toInt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static List<String> _toStringList(dynamic value) {
    if (value is List) {
      return value
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return const [];
  }

  static Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    return const {};
  }

  static List<Map<String, dynamic>> _decodeListOfMaps(dynamic raw) {
    if (raw is List) {
      return raw.whereType<Map<String, dynamic>>().toList();
    }
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          return decoded.whereType<Map<String, dynamic>>().toList();
        }
      } catch (_) {
        return const [];
      }
    }
    return const [];
  }

  static String? _nonEmpty(dynamic value) {
    final s = value?.toString().trim();
    return (s == null || s.isEmpty) ? null : s;
  }
}
