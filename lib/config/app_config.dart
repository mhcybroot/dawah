/// Compile-time configuration for Appwrite and site identity.
///
/// Never hardcode or commit API keys, passwords, or private credentials.
/// Provide public Appwrite identifiers at build time via `--dart-define`:
///
/// ```bash
/// flutter build web \
///   --dart-define=APPWRITE_ENDPOINT=https://cloud.appwrite.io/v1 \
///   --dart-define=APPWRITE_PROJECT_ID=your-project-id \
///   --dart-define=APPWRITE_DATABASE_ID=dawah_db \
///   --dart-define=APPWRITE_AYAT_COLLECTION_ID=ayat_entries \
///   --dart-define=APPWRITE_TAFSIR_COLLECTION_ID=tafsir_citations \
///   --dart-define=APPWRITE_TOPICS_COLLECTION_ID=topics \
///   --dart-define=APPWRITE_BUCKET_ID=ayat_photos \
///   --dart-define=APPWRITE_ADMIN_LABEL=admin
/// ```
abstract final class AppConfig {
  // Public identity (no business phone, address, location, or opening hours).
  static const String appTitle = 'Why Are We Here?';
  static const String tagline = 'Discover Islam, one question at a time.';
  static const String subtitle = 'For curious minds. No pressure.';
  static const String canonicalBase = 'https://dawah.mhr.bd';
  static const String contactEmail = 'dawah@mhr.bd';
  static const String facebookUrl =
      'https://www.facebook.com/WhyAreWeHereQuestions';
  static const String facebookHandle = 'WhyAreWeHereQuestions';

  // Journey constants.
  static const int totalQuranAyat = 6236;
  static const int openingPostsCount = 7;
  static const int journeyYears = 17;
  static const String firstRevelationRef = 'Al-Alaq 96:1';

  // Ordered standard list of 5 tafsirs researched per ayat.
  static const List<String> requiredTafsirs = [
    'Tafsir Ibn Kathir',
    'Maariful Quran',
    'Tafsir al-Jalalayn',
    "Tafsir as-Sa'di",
    'Tafsir Ahsanul Bayan',
  ];

  // Appwrite environment placeholders (empty string = local seed mode).
  static const String appwriteEndpoint = String.fromEnvironment(
    'APPWRITE_ENDPOINT',
    defaultValue: '',
  );
  static const String appwriteProjectId = String.fromEnvironment(
    'APPWRITE_PROJECT_ID',
    defaultValue: '',
  );
  static const String appwriteDatabaseId = String.fromEnvironment(
    'APPWRITE_DATABASE_ID',
    defaultValue: 'dawah_db',
  );
  static const String appwriteAyatCollectionId = String.fromEnvironment(
    'APPWRITE_AYAT_COLLECTION_ID',
    defaultValue: 'ayat_entries',
  );
  static const String appwriteTafsirCollectionId = String.fromEnvironment(
    'APPWRITE_TAFSIR_COLLECTION_ID',
    defaultValue: 'tafsir_citations',
  );
  static const String appwriteTopicsCollectionId = String.fromEnvironment(
    'APPWRITE_TOPICS_COLLECTION_ID',
    defaultValue: 'topics',
  );
  static const String appwriteQuestionsCollectionId = String.fromEnvironment(
    'APPWRITE_QUESTIONS_COLLECTION_ID',
    defaultValue: 'questions_inbox',
  );
  static const String appwriteErrorReportsCollectionId = String.fromEnvironment(
    'APPWRITE_ERROR_REPORTS_COLLECTION_ID',
    defaultValue: 'error_reports',
  );
  static const String appwriteAuditLogsCollectionId = String.fromEnvironment(
    'APPWRITE_AUDIT_LOGS_COLLECTION_ID',
    defaultValue: 'audit_logs',
  );
  static const String appwriteMediaCollectionId = String.fromEnvironment(
    'APPWRITE_MEDIA_COLLECTION_ID',
    defaultValue: 'media_assets',
  );
  static const String appwriteReaderSyncCollectionId = String.fromEnvironment(
    'APPWRITE_READER_SYNC_COLLECTION_ID',
    defaultValue: 'reader_sync',
  );
  static const String appwriteBucketId = String.fromEnvironment(
    'APPWRITE_BUCKET_ID',
    defaultValue: 'ayat_photos',
  );
  static const String appwriteAdminLabel = String.fromEnvironment(
    'APPWRITE_ADMIN_LABEL',
    defaultValue: 'admin',
  );

  /// Clean switch: returns true only when Appwrite endpoint and project ID
  /// have been supplied at build/run time. Otherwise the app runs cleanly
  /// from local seed data (`assets/seed/`).
  static bool get useAppwrite =>
      appwriteEndpoint.trim().isNotEmpty && appwriteProjectId.trim().isNotEmpty;
}
