class FeelingGuide {
  const FeelingGuide({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.reflection,
    required this.ayatSlug,
    required this.ayatRef,
    required this.ayatQuote,
  });

  final String id;
  final String label;
  final String subtitle;
  final String reflection;
  final String ayatSlug;
  final String ayatRef;
  final String ayatQuote;
}

class MisconceptionItem {
  const MisconceptionItem({
    required this.question,
    required this.answer,
    required this.reference,
    this.ayatSlug,
  });

  final String question;
  final String answer;
  final String reference;
  final String? ayatSlug;
}

class RelatedHadith {
  const RelatedHadith({
    required this.text,
    required this.source,
    required this.grade,
    this.url,
  });

  final String text;
  final String source;
  final String grade;
  final String? url;

  factory RelatedHadith.fromJson(Map<String, dynamic> json) {
    return RelatedHadith(
      text: (json['text'] ?? '').toString(),
      source: (json['source'] ?? '').toString(),
      grade: (json['grade'] ?? '').toString(),
      url: json['url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'text': text,
    'source': source,
    'grade': grade,
    'url': url,
  };
}

class GlossaryTerm {
  const GlossaryTerm({
    required this.term,
    required this.arabic,
    required this.meaning,
  });

  final String term;
  final String arabic;
  final String meaning;
}

class CommonFaq {
  const CommonFaq({required this.question, required this.answer});

  final String question;
  final String answer;
}

class GuidedJourney {
  const GuidedJourney({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.ayatSlugs,
    required this.statusNote,
  });

  final String id;
  final String title;
  final String subtitle;
  final String description;
  final List<String> ayatSlugs;
  final String statusNote;
}

class SurahIntro {
  const SurahIntro({
    required this.surahNumber,
    required this.name,
    required this.arabicName,
    required this.meaning,
    required this.period,
    required this.summary,
  });

  final int surahNumber;
  final String name;
  final String arabicName;
  final String meaning;
  final String period;
  final String summary;
}

class QuestionSubmission {
  const QuestionSubmission({
    required this.id,
    required this.question,
    this.email,
    this.relatedSlug,
    required this.createdAt,
    this.status = 'open',
  });

  final String id;
  final String question;
  final String? email;
  final String? relatedSlug;
  final String createdAt;
  final String status;

  Map<String, dynamic> toJson() => {
    'id': id,
    'question': question,
    'email': email,
    'relatedSlug': relatedSlug,
    'createdAt': createdAt,
    'status': status,
  };

  factory QuestionSubmission.fromJson(Map<String, dynamic> json) {
    return QuestionSubmission(
      id: (json['id'] ?? json[r'$id'] ?? '').toString(),
      question: (json['question'] ?? '').toString(),
      email: json['email']?.toString(),
      relatedSlug: json['relatedSlug']?.toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
      status: (json['status'] ?? 'open').toString(),
    );
  }
}

class ErrorReportSubmission {
  const ErrorReportSubmission({
    required this.id,
    required this.pageOrSlug,
    required this.description,
    this.contactEmail,
    required this.createdAt,
    this.status = 'open',
  });

  final String id;
  final String pageOrSlug;
  final String description;
  final String? contactEmail;
  final String createdAt;
  final String status;

  Map<String, dynamic> toJson() => {
    'id': id,
    'pageOrSlug': pageOrSlug,
    'description': description,
    'contactEmail': contactEmail,
    'createdAt': createdAt,
    'status': status,
  };

  factory ErrorReportSubmission.fromJson(Map<String, dynamic> json) {
    return ErrorReportSubmission(
      id: (json['id'] ?? json[r'$id'] ?? '').toString(),
      pageOrSlug: (json['pageOrSlug'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      contactEmail: json['contactEmail']?.toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
      status: (json['status'] ?? 'open').toString(),
    );
  }
}

class AuditLogEntry {
  const AuditLogEntry({
    required this.id,
    required this.action,
    required this.targetSlug,
    required this.actor,
    required this.timestamp,
    this.detail = '',
  });

  final String id;
  final String action;
  final String targetSlug;
  final String actor;
  final String timestamp;
  final String detail;

  Map<String, dynamic> toJson() => {
    'id': id,
    'action': action,
    'targetSlug': targetSlug,
    'actor': actor,
    'timestamp': timestamp,
    'detail': detail,
  };

  factory AuditLogEntry.fromJson(Map<String, dynamic> json) {
    return AuditLogEntry(
      id: (json['id'] ?? json[r'$id'] ?? '').toString(),
      action: (json['action'] ?? '').toString(),
      targetSlug: (json['targetSlug'] ?? '').toString(),
      actor: (json['actor'] ?? '').toString(),
      timestamp: (json['timestamp'] ?? '').toString(),
      detail: (json['detail'] ?? '').toString(),
    );
  }
}
