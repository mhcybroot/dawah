import 'dart:convert';

import 'package:appwrite/models.dart' as models;
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import '../l10n/app_strings.dart';
import '../models/ayat_entry.dart';
import '../models/reader_extras.dart';
import '../repositories/ayat_repository.dart';
import '../repositories/reader_state_repository.dart';
import '../services/appwrite_service.dart';

/// Application state coordinating reader entries, onboarding, bookmarks &
/// collections, personal notes, streak, offline cache, theme/font/reminder
/// settings, optional reader sync, questions/error reports, and web-only admin.
class AppController extends ChangeNotifier {
  AppController({
    AyatRepository? repository,
    ReaderStateRepository? readerStateRepository,
    AppwriteService? appwriteService,
  })  : appwriteService =
            appwriteService ?? (AppConfig.useAppwrite ? AppwriteService() : null),
        _readerStateRepo = readerStateRepository ?? ReaderStateRepository() {
    this.repository = repository ??
        (this.appwriteService != null
            ? AppwriteAyatRepository(this.appwriteService!)
            : SeedAyatRepository());
  }

  late final AyatRepository repository;
  final ReaderStateRepository _readerStateRepo;
  final AppwriteService? appwriteService;

  bool isLoading = true;
  bool isOfflineFallback = false;
  bool hasSeenOnboarding = true;
  String? errorMessage;
  List<AyatEntry> entries = const [];
  List<String> topics = const [];

  Set<String> bookmarkedSlugs = <String>{};
  Map<String, List<String>> bookmarkCollections = {
    'Favorites': [],
    'To Revisit': [],
    'Share with Friends': [],
  };
  Set<String> readSlugs = <String>{};
  Map<String, String> notesBySlug = <String, String>{};

  int streakDays = 0;
  String? lastReadDate;
  bool isDarkMode = false;
  double fontScale = 1.0;
  bool dailyReminderEnabled = false;
  String dailyReminderTime = '08:00';
  String dailyReminderTopic = 'Any topic';
  String languageCode = 'en';
  bool reduceMotion = false;
  bool signLanguage = false;
  bool brailleExport = false;
  bool audioNavigation = false;
  final Map<String, AyatEntry> _offlineCache = {};

  // Reader feedback & Admin operational logs
  List<QuestionSubmission> questionsInbox = [];
  List<ErrorReportSubmission> errorReports = [];
  List<AuditLogEntry> auditLogs = [];
  List<String> gratitudeEntries = [];

  // Optional reader sync & web-only admin user
  models.User? currentUser;
  bool isAdminChecked = false;

  bool get isAdminSignedIn =>
      appwriteService != null && (appwriteService!.isAdminUser(currentUser));
  bool get isReaderSignedIn => appwriteService != null && currentUser != null;
  bool get isUsingAppwrite => repository.isRemote;

  AyatEntry? get featuredEntry {
    if (entries.isEmpty) return null;
    return entries.lastWhere(
      (e) => e.isPublished || e.isApprovedDraft,
      orElse: () => entries.last,
    );
  }

  AyatEntry? get startEntry => entries.isEmpty ? null : entries.first;

  int get publishedCount => entries.where((e) => e.isPublished).length;
  int get approvedDraftCount => entries.where((e) => e.isApprovedDraft).length;
  int get draftCount => entries.where((e) => e.status == 'draft').length;
  int get seededOrLiveCount => entries.length;
  int get readCount =>
      entries.where((e) => readSlugs.contains(e.slug)).length;
  int get bookmarkCount =>
      entries.where((e) => bookmarkedSlugs.contains(e.slug)).length;
  int get offlineCachedCount => _offlineCache.length;
  int get totalVerifiedTafsirs =>
      entries.fold(0, (sum, e) => sum + e.verifiedTafsirCount);
  int get totalPendingTafsirs =>
      entries.fold(0, (sum, e) => sum + e.pendingTafsirCount);

  bool get isTodayUnread {
    final today = _todayIso();
    return featuredEntry != null && lastReadDate != today;
  }

  AyatEntry? findBySlug(String slug) {
    for (final entry in entries) {
      if (entry.slug == slug) return entry;
    }
    return _offlineCache[slug];
  }

  ({AyatEntry? prev, AyatEntry? next}) neighbors(String slug) {
    final idx = entries.indexWhere((e) => e.slug == slug);
    if (idx == -1) return (prev: null, next: null);
    return (
      prev: idx > 0 ? entries[idx - 1] : null,
      next: idx < entries.length - 1 ? entries[idx + 1] : null,
    );
  }

  List<String> collectionsForSlug(String slug) {
    return bookmarkCollections.entries
        .where((e) => e.value.contains(slug))
        .map((e) => e.key)
        .toList();
  }

  Future<void> initialize() async {
    isLoading = true;
    isOfflineFallback = false;
    errorMessage = null;
    notifyListeners();

    try {
      final snap = await _readerStateRepo.load();
      hasSeenOnboarding = snap.hasSeenOnboarding;
      bookmarkedSlugs = snap.bookmarks;
      bookmarkCollections = snap.collections;
      readSlugs = snap.read;
      notesBySlug = snap.notes;
      streakDays = snap.streakDays;
      lastReadDate = snap.lastReadDate;
      isDarkMode = snap.isDarkMode;
      fontScale = snap.fontScale;
      dailyReminderEnabled = snap.dailyReminderEnabled;
      dailyReminderTime = snap.dailyReminderTime;
      dailyReminderTopic = snap.dailyReminderTopic;
      languageCode =
          AppStrings.isSupported(snap.languageCode) ? snap.languageCode : 'en';
      AppStrings.setLocale(languageCode);
      reduceMotion = snap.reduceMotion;
      signLanguage = snap.signLanguage;
      brailleExport = snap.brailleExport;
      audioNavigation = snap.audioNavigation;
      questionsInbox = snap.localQuestions;
      errorReports = snap.localErrorReports;
      auditLogs = snap.localAuditLogs;
      gratitudeEntries = snap.gratitudeEntries;
      for (final cached in snap.cachedEntries) {
        _offlineCache[cached.slug] = cached;
      }

      entries = await repository.fetchEntries(
        includeDrafts: kIsWeb && isAdminSignedIn,
      );
      if (entries.isEmpty) {
        entries = await SeedAyatRepository().fetchEntries(
          includeDrafts: true,
        );
      }
      topics = _deriveTopics(entries, await repository.fetchTopics());
      await _syncOfflineCacheForReadAndBookmarked();
    } catch (e) {
      if (_offlineCache.isNotEmpty) {
        entries = sortEntries(_offlineCache.values.toList());
        topics = _deriveTopics(entries, const []);
        isOfflineFallback = true;
      } else {
        errorMessage = 'Could not load ayat entries: $e';
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> completeOnboarding() async {
    hasSeenOnboarding = true;
    notifyListeners();
    await _readerStateRepo.saveOnboardingSeen(true);
  }

  Future<void> reopenOnboarding() async {
    hasSeenOnboarding = false;
    notifyListeners();
    await _readerStateRepo.saveOnboardingSeen(false);
  }

  Future<void> refreshEntries({bool includeDrafts = false}) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      entries = await repository.fetchEntries(includeDrafts: includeDrafts);
      if (entries.isEmpty) {
        entries = await SeedAyatRepository().fetchEntries(
          includeDrafts: true,
        );
      }
      topics = _deriveTopics(entries, await repository.fetchTopics());
      isOfflineFallback = false;
      await _syncOfflineCacheForReadAndBookmarked();
    } catch (e) {
      errorMessage = 'Could not refresh entries: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleBookmark(String slug) async {
    if (bookmarkedSlugs.contains(slug)) {
      bookmarkedSlugs = {...bookmarkedSlugs}..remove(slug);
    } else {
      bookmarkedSlugs = {...bookmarkedSlugs, slug};
    }
    notifyListeners();
    await _readerStateRepo.saveBookmarksAndCollections(
      bookmarkedSlugs,
      bookmarkCollections,
    );
    await _syncOfflineCacheForReadAndBookmarked();
  }

  Future<void> toggleCollectionMembership(String collectionName, String slug) async {
    final current = List<String>.from(bookmarkCollections[collectionName] ?? []);
    if (current.contains(slug)) {
      current.remove(slug);
    } else {
      current.add(slug);
      bookmarkedSlugs = {...bookmarkedSlugs, slug};
    }
    bookmarkCollections = {...bookmarkCollections, collectionName: current};
    notifyListeners();
    await _readerStateRepo.saveBookmarksAndCollections(
      bookmarkedSlugs,
      bookmarkCollections,
    );
    await _syncOfflineCacheForReadAndBookmarked();
  }

  Future<void> savePersonalNote(String slug, String note) async {
    final trimmed = note.trim();
    if (trimmed.isEmpty) {
      notesBySlug = {...notesBySlug}..remove(slug);
    } else {
      notesBySlug = {...notesBySlug, slug: trimmed};
    }
    notifyListeners();
    await _readerStateRepo.saveNotes(notesBySlug);
  }

  Future<void> toggleRead(String slug) async {
    if (readSlugs.contains(slug)) {
      readSlugs = {...readSlugs}..remove(slug);
    } else {
      readSlugs = {...readSlugs, slug};
      _bumpStreak();
    }
    notifyListeners();
    await _readerStateRepo.saveReadAndStreak(
      slugs: readSlugs,
      streakDays: streakDays,
      lastReadDate: lastReadDate,
    );
    await _syncOfflineCacheForReadAndBookmarked();
  }

  Future<void> markRead(String slug) async {
    if (readSlugs.contains(slug)) return;
    readSlugs = {...readSlugs, slug};
    _bumpStreak();
    notifyListeners();
    await _readerStateRepo.saveReadAndStreak(
      slugs: readSlugs,
      streakDays: streakDays,
      lastReadDate: lastReadDate,
    );
    await _syncOfflineCacheForReadAndBookmarked();
  }

  Future<void> setDarkMode(bool dark) async {
    isDarkMode = dark;
    notifyListeners();
    await _savePrefs();
  }

  Future<void> setFontScale(double scale) async {
    fontScale = scale.clamp(0.9, 1.3);
    notifyListeners();
    await _savePrefs();
  }

  Future<void> setLanguage(String code) async {
    languageCode = AppStrings.isSupported(code) ? code : 'en';
    AppStrings.setLocale(languageCode);
    notifyListeners();
    await _savePrefs();
  }

  Future<void> setAccessibility({
    bool? reduceMotion,
    bool? signLanguage,
    bool? brailleExport,
    bool? audioNavigation,
  }) async {
    if (reduceMotion != null) this.reduceMotion = reduceMotion;
    if (signLanguage != null) this.signLanguage = signLanguage;
    if (brailleExport != null) this.brailleExport = brailleExport;
    if (audioNavigation != null) this.audioNavigation = audioNavigation;
    notifyListeners();
    await _savePrefs();
  }

  Future<void> setDailyReminder({
    required bool enabled,
    String? time,
    String? topic,
  }) async {
    dailyReminderEnabled = enabled;
    if (time != null) dailyReminderTime = time;
    if (topic != null) dailyReminderTopic = topic;
    notifyListeners();
    await _savePrefs();
  }

  Future<void> submitQuestion({
    required String question,
    String? email,
    String? relatedSlug,
  }) async {
    final item = QuestionSubmission(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      question: question.trim(),
      email: email?.trim().isEmpty == true ? null : email?.trim(),
      relatedSlug: relatedSlug,
      createdAt: DateTime.now().toIso8601String(),
    );
    questionsInbox = [item, ...questionsInbox];
    notifyListeners();
    await _readerStateRepo.saveQuestions(questionsInbox);
  }

  Future<void> addGratitudeEntry(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final date = _todayIso();
    gratitudeEntries = ['$date · $trimmed', ...gratitudeEntries];
    notifyListeners();
    await _readerStateRepo.saveGratitudeEntries(gratitudeEntries);
  }

  Future<void> submitErrorReport({
    required String pageOrSlug,
    required String description,
    String? contactEmail,
  }) async {
    final item = ErrorReportSubmission(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      pageOrSlug: pageOrSlug,
      description: description.trim(),
      contactEmail:
          contactEmail?.trim().isEmpty == true ? null : contactEmail?.trim(),
      createdAt: DateTime.now().toIso8601String(),
    );
    errorReports = [item, ...errorReports];
    notifyListeners();
    await _readerStateRepo.saveErrorReports(errorReports);
  }

  Future<void> logAdminAction({
    required String action,
    required String targetSlug,
    String detail = '',
  }) async {
    final entry = AuditLogEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      action: action,
      targetSlug: targetSlug,
      actor: currentUser?.email ?? 'admin',
      timestamp: DateTime.now().toIso8601String(),
      detail: detail,
    );
    auditLogs = [entry, ...auditLogs];
    notifyListeners();
    await _readerStateRepo.saveAuditLogs(auditLogs);
  }

  String exportEntriesAsJson() {
    return const JsonEncoder.withIndent('  ')
        .convert(entries.map((e) => e.toJson()).toList());
  }

  Future<void> _savePrefs() {
    return _readerStateRepo.savePreferences(
      isDarkMode: isDarkMode,
      fontScale: fontScale,
      dailyReminderEnabled: dailyReminderEnabled,
      dailyReminderTime: dailyReminderTime,
      dailyReminderTopic: dailyReminderTopic,
      languageCode: languageCode,
      reduceMotion: reduceMotion,
      signLanguage: signLanguage,
      brailleExport: brailleExport,
      audioNavigation: audioNavigation,
    );
  }

  /// Save every loaded ayat on this device for offline reading.
  Future<void> saveAllOffline() async {
    for (final entry in entries) {
      _offlineCache[entry.slug] = entry;
    }
    await _readerStateRepo.saveOfflineCache(_offlineCache.values.toList());
    notifyListeners();
  }

  Future<void> _syncOfflineCacheForReadAndBookmarked() async {
    var changed = false;
    for (final entry in entries) {
      if (readSlugs.contains(entry.slug) ||
          bookmarkedSlugs.contains(entry.slug)) {
        _offlineCache[entry.slug] = entry;
        changed = true;
      }
    }
    if (changed) {
      await _readerStateRepo.saveOfflineCache(_offlineCache.values.toList());
    }
  }

  void _bumpStreak() {
    final today = _todayIso();
    if (lastReadDate == today) return;
    final yesterday = DateTime.now()
        .subtract(const Duration(days: 1))
        .toIso8601String()
        .substring(0, 10);
    if (lastReadDate == yesterday) {
      streakDays = streakDays + 1;
    } else {
      streakDays = 1;
    }
    lastReadDate = today;
  }

  String _todayIso() => DateTime.now().toIso8601String().substring(0, 10);

  Future<void> checkAdminSession() async {
    if (appwriteService == null) {
      isAdminChecked = true;
      notifyListeners();
      return;
    }
    final user = await appwriteService!.getCurrentUser();
    currentUser = appwriteService!.isAdminUser(user) ? user : null;
    isAdminChecked = true;
    notifyListeners();
  }

  Future<void> signInAdmin({
    required String email,
    required String password,
  }) async {
    final service = appwriteService;
    if (service == null) {
      throw StateError('Appwrite is not configured in this build.');
    }
    currentUser = await service.signInAdmin(email: email, password: password);
    await refreshEntries(includeDrafts: true);
  }

  Future<void> signOutAdmin() async {
    await appwriteService?.signOut();
    currentUser = null;
    await refreshEntries(includeDrafts: false);
  }

  Future<void> saveEntry(AyatEntry entry) async {
    await repository.upsertEntry(entry);
    await logAdminAction(
      action: 'UPSERT_AYAT',
      targetSlug: entry.slug,
      detail: 'Status: ${entry.status}',
    );
    await refreshEntries(includeDrafts: true);
  }

  Future<void> deleteEntry(String slug) async {
    await repository.deleteEntry(slug);
    await logAdminAction(action: 'DELETE_AYAT', targetSlug: slug);
    await refreshEntries(includeDrafts: true);
  }

  List<String> _deriveTopics(List<AyatEntry> list, List<String> remoteTopics) {
    final set = <String>{...remoteTopics};
    for (final entry in list) {
      set.addAll(entry.topics);
    }
    return set.toList()..sort();
  }
}
