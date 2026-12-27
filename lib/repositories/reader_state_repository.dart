import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/ayat_entry.dart';
import '../models/reader_extras.dart';

class ReaderPrefsSnapshot {
  const ReaderPrefsSnapshot({
    required this.hasSeenOnboarding,
    required this.bookmarks,
    required this.collections,
    required this.read,
    required this.notes,
    required this.streakDays,
    required this.lastReadDate,
    required this.isDarkMode,
    required this.fontScale,
    required this.dailyReminderEnabled,
    required this.dailyReminderTime,
    required this.dailyReminderTopic,
    required this.cachedEntries,
    required this.localQuestions,
    required this.localErrorReports,
    required this.localAuditLogs,
    this.gratitudeEntries = const [],
    this.languageCode = 'en',
    this.reduceMotion = false,
    this.signLanguage = false,
    this.brailleExport = false,
    this.audioNavigation = false,
  });

  final bool hasSeenOnboarding;
  final Set<String> bookmarks;
  final Map<String, List<String>> collections;
  final Set<String> read;
  final Map<String, String> notes;
  final int streakDays;
  final String? lastReadDate;
  final bool isDarkMode;
  final double fontScale;
  final bool dailyReminderEnabled;
  final String dailyReminderTime;
  final String dailyReminderTopic;
  final List<AyatEntry> cachedEntries;
  final List<QuestionSubmission> localQuestions;
  final List<ErrorReportSubmission> localErrorReports;
  final List<AuditLogEntry> localAuditLogs;
  final List<String> gratitudeEntries;
  final String languageCode;
  final bool reduceMotion;
  final bool signLanguage;
  final bool brailleExport;
  final bool audioNavigation;
}

/// Persists onboarding flag, bookmarks & collections, personal notes,
/// reading progress, streak, theme/font preferences, daily reminder topic,
/// offline cache, and local fallback inbox/reports/audit logs.
class ReaderStateRepository {
  static const String _gratitudeKey = 'dawah_gratitude_journal_v1';
  static const String _onboardingKey = 'dawah_onboarding_seen_v1';
  static const String _bookmarksKey = 'dawah_bookmarked_slugs_v1';
  static const String _collectionsKey = 'dawah_bookmark_collections_v1';
  static const String _readKey = 'dawah_read_slugs_v1';
  static const String _notesKey = 'dawah_personal_notes_v1';
  static const String _streakKey = 'dawah_streak_days_v1';
  static const String _lastReadDateKey = 'dawah_last_read_date_v1';
  static const String _darkModeKey = 'dawah_dark_mode_v1';
  static const String _fontScaleKey = 'dawah_font_scale_v1';
  static const String _reminderEnabledKey = 'dawah_daily_reminder_enabled_v1';
  static const String _reminderTimeKey = 'dawah_daily_reminder_time_v1';
  static const String _reminderTopicKey = 'dawah_daily_reminder_topic_v1';
  static const String _offlineCacheKey = 'dawah_offline_ayat_cache_v1';
  static const String _questionsKey = 'dawah_questions_inbox_v1';
  static const String _errorReportsKey = 'dawah_error_reports_v1';
  static const String _auditLogsKey = 'dawah_audit_logs_v1';
  static const String _languageKey = 'dawah_language_code_v1';
  static const String _reduceMotionKey = 'dawah_reduce_motion_v1';
  static const String _signLanguageKey = 'dawah_sign_language_v1';
  static const String _brailleKey = 'dawah_braille_export_v1';
  static const String _audioNavKey = 'dawah_audio_navigation_v1';

  Future<ReaderPrefsSnapshot> load() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool(_onboardingKey) ?? false;
    final bookmarks = (prefs.getStringList(_bookmarksKey) ?? const []).toSet();
    final read = (prefs.getStringList(_readKey) ?? const []).toSet();

    final collections = <String, List<String>>{
      'Favorites': [],
      'To Revisit': [],
      'Share with Friends': [],
    };
    final rawCols = prefs.getString(_collectionsKey);
    if (rawCols != null && rawCols.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawCols) as Map<String, dynamic>;
        for (final entry in decoded.entries) {
          collections[entry.key] = (entry.value as List<dynamic>)
              .map((e) => e.toString())
              .toList();
        }
      } catch (_) {}
    }

    final notes = <String, String>{};
    final rawNotes = prefs.getString(_notesKey);
    if (rawNotes != null && rawNotes.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawNotes) as Map<String, dynamic>;
        for (final entry in decoded.entries) {
          notes[entry.key] = entry.value.toString();
        }
      } catch (_) {}
    }

    final streakDays = prefs.getInt(_streakKey) ?? 0;
    final lastReadDate = prefs.getString(_lastReadDateKey);
    final isDarkMode = prefs.getBool(_darkModeKey) ?? false;
    final fontScale = prefs.getDouble(_fontScaleKey) ?? 1.0;
    final dailyReminderEnabled = prefs.getBool(_reminderEnabledKey) ?? false;
    final dailyReminderTime = prefs.getString(_reminderTimeKey) ?? '08:00';
    final dailyReminderTopic = prefs.getString(_reminderTopicKey) ?? 'Any topic';

    final cachedEntries = <AyatEntry>[];
    for (final raw in prefs.getStringList(_offlineCacheKey) ?? const []) {
      try {
        cachedEntries.add(
          AyatEntry.fromJson(jsonDecode(raw) as Map<String, dynamic>),
        );
      } catch (_) {}
    }

    final localQuestions = _decodeList(
      prefs.getStringList(_questionsKey),
      QuestionSubmission.fromJson,
    );
    final localErrorReports = _decodeList(
      prefs.getStringList(_errorReportsKey),
      ErrorReportSubmission.fromJson,
    );
    final localAuditLogs = _decodeList(
      prefs.getStringList(_auditLogsKey),
      AuditLogEntry.fromJson,
    );

    return ReaderPrefsSnapshot(
      hasSeenOnboarding: hasSeenOnboarding,
      bookmarks: bookmarks,
      collections: collections,
      read: read,
      notes: notes,
      streakDays: streakDays,
      lastReadDate: lastReadDate,
      isDarkMode: isDarkMode,
      fontScale: fontScale,
      dailyReminderEnabled: dailyReminderEnabled,
      dailyReminderTime: dailyReminderTime,
      dailyReminderTopic: dailyReminderTopic,
      cachedEntries: cachedEntries,
      localQuestions: localQuestions,
      localErrorReports: localErrorReports,
      localAuditLogs: localAuditLogs,
      gratitudeEntries: prefs.getStringList(_gratitudeKey) ?? const [],
      languageCode: prefs.getString(_languageKey) ?? 'en',
      reduceMotion: prefs.getBool(_reduceMotionKey) ?? false,
      signLanguage: prefs.getBool(_signLanguageKey) ?? false,
      brailleExport: prefs.getBool(_brailleKey) ?? false,
      audioNavigation: prefs.getBool(_audioNavKey) ?? false,
    );
  }

  Future<void> saveGratitudeEntries(List<String> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_gratitudeKey, items);
  }

  Future<void> saveOnboardingSeen(bool seen) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, seen);
  }

  Future<void> saveBookmarksAndCollections(
    Set<String> slugs,
    Map<String, List<String>> collections,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_bookmarksKey, slugs.toList()..sort());
    await prefs.setString(_collectionsKey, jsonEncode(collections));
  }

  Future<void> saveNotes(Map<String, String> notes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_notesKey, jsonEncode(notes));
  }

  Future<void> saveReadAndStreak({
    required Set<String> slugs,
    required int streakDays,
    required String? lastReadDate,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_readKey, slugs.toList()..sort());
    await prefs.setInt(_streakKey, streakDays);
    if (lastReadDate != null) {
      await prefs.setString(_lastReadDateKey, lastReadDate);
    }
  }

  Future<void> savePreferences({
    required bool isDarkMode,
    required double fontScale,
    required bool dailyReminderEnabled,
    required String dailyReminderTime,
    required String dailyReminderTopic,
    required String languageCode,
    required bool reduceMotion,
    required bool signLanguage,
    required bool brailleExport,
    required bool audioNavigation,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);
    await prefs.setBool(_reduceMotionKey, reduceMotion);
    await prefs.setBool(_signLanguageKey, signLanguage);
    await prefs.setBool(_brailleKey, brailleExport);
    await prefs.setBool(_audioNavKey, audioNavigation);
    await prefs.setBool(_darkModeKey, isDarkMode);
    await prefs.setDouble(_fontScaleKey, fontScale);
    await prefs.setBool(_reminderEnabledKey, dailyReminderEnabled);
    await prefs.setString(_reminderTimeKey, dailyReminderTime);
    await prefs.setString(_reminderTopicKey, dailyReminderTopic);
  }

  Future<void> saveOfflineCache(List<AyatEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _offlineCacheKey,
      entries.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  Future<void> saveQuestions(List<QuestionSubmission> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _questionsKey,
      items.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  Future<void> saveErrorReports(List<ErrorReportSubmission> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _errorReportsKey,
      items.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  Future<void> saveAuditLogs(List<AuditLogEntry> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _auditLogsKey,
      items.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  List<T> _decodeList<T>(
    List<String>? rawList,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final out = <T>[];
    for (final raw in rawList ?? const []) {
      try {
        out.add(fromJson(jsonDecode(raw) as Map<String, dynamic>));
      } catch (_) {}
    }
    return out;
  }
}
