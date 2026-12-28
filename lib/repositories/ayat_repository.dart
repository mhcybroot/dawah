import 'dart:convert';

import 'package:appwrite/appwrite.dart';
import 'package:flutter/services.dart';

import '../config/app_config.dart';
import '../models/ayat_entry.dart';
import '../services/appwrite_service.dart';

/// Single interface allowing a clean switch between local seed data
/// and live Appwrite collections (`ayat_entries`, `tafsir_citations`, `topics`).
abstract interface class AyatRepository {
  String get sourceLabel;
  bool get isRemote;

  Future<List<AyatEntry>> fetchEntries({bool includeDrafts = false});
  Future<List<String>> fetchTopics();
  Future<void> upsertEntry(AyatEntry entry);
  Future<void> deleteEntry(String slug);
}

/// Reads the two real seed entries (`51:56` and `52:35`) bundled inside the app
/// so the reader UI renders cleanly before Appwrite is connected.
class SeedAyatRepository implements AyatRepository {
  @override
  String get sourceLabel => 'Local Seed Data (Appwrite not yet connected)';

  @override
  bool get isRemote => false;

  @override
  Future<List<AyatEntry>> fetchEntries({bool includeDrafts = false}) async {
    final manifestRaw = await rootBundle.loadString('assets/seed/index.json');
    final manifest = jsonDecode(manifestRaw) as Map<String, dynamic>;
    final paths = (manifest['entries'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList();

    final entries = <AyatEntry>[];
    for (final path in paths) {
      try {
        final raw = await rootBundle.loadString(path);
        final json = jsonDecode(raw) as Map<String, dynamic>;
        final entry = AyatEntry.fromJson(json);
        if (includeDrafts || entry.status != 'draft') {
          entries.add(entry);
        }
      } catch (_) {
        // One bad seed file must never hide the other published ayat.
        continue;
      }
    }
    return sortEntries(entries);
  }

  @override
  Future<List<String>> fetchTopics() async {
    final entries = await fetchEntries(includeDrafts: true);
    final topics = <String>{};
    for (final entry in entries) {
      topics.addAll(entry.topics);
    }
    return topics.toList()..sort();
  }

  @override
  Future<void> upsertEntry(AyatEntry entry) {
    throw UnsupportedError(
      'Saving requires an Appwrite connection. Configure APPWRITE_ENDPOINT and APPWRITE_PROJECT_ID.',
    );
  }

  @override
  Future<void> deleteEntry(String slug) {
    throw UnsupportedError(
      'Deleting requires an Appwrite connection. Configure APPWRITE_ENDPOINT and APPWRITE_PROJECT_ID.',
    );
  }
}

/// Appwrite-backed repository reading/writing `ayat_entries`,
/// `tafsir_citations`, and `topics`.
class AppwriteAyatRepository implements AyatRepository {
  AppwriteAyatRepository(this._service);

  final AppwriteService _service;
  final SeedAyatRepository _seed = SeedAyatRepository();

  @override
  String get sourceLabel => 'Appwrite';

  @override
  bool get isRemote => true;

  /// Appwrite is the source when rows exist. Until the collections are
  /// seeded, or if Appwrite cannot be reached, fall back to the bundled
  /// seed entries (51:56 published, 52:35 approved draft) so the reader
  /// never shows 0 published on an empty backend.
  @override
  Future<List<AyatEntry>> fetchEntries({bool includeDrafts = false}) async {
    try {
      final entries = await _fetchEntriesFromAppwrite(
        includeDrafts: includeDrafts,
      );
      if (entries.isNotEmpty) {
        // Merge bundled seed entries Appwrite does not have yet, so the
        // published 51:56 and approved draft 52:35 always count.
        final seed = await _seed.fetchEntries(includeDrafts: includeDrafts);
        final slugs = entries.map((e) => e.slug).toSet();
        final seedBySlug = {for (final e in seed) e.slug: e};
        // Appwrite rows saved before photos were attached carry no
        // photo. Fill only that gap from the bundled seed entry, so
        // the reader sees the entry photo without an admin re-save.
        final enriched = entries.map((e) {
          final seedEntry = seedBySlug[e.slug];
          final seedPhoto = seedEntry?.facebook.photo;
          var result = e;
          if ((e.facebook.photo ?? '').trim().isEmpty &&
              seedPhoto != null &&
              seedPhoto.trim().isNotEmpty) {
            result = result.copyWith(
              facebook: FacebookInfo(
                postUrl: e.facebook.postUrl,
                photo: seedPhoto,
                photoAlt: e.facebook.photoAlt.isNotEmpty
                    ? e.facebook.photoAlt
                    : seedEntry!.facebook.photoAlt,
              ),
            );
          }
          // Appwrite rows saved before the full tafsir meaning was
          // researched carry only a short summary. Fill that gap
          // from the bundled seed entry, same name by same name, so
          // the reader gets summary plus full meaning in this site
          // without an admin re-save. A row that already carries
          // the full meaning is never overwritten.
          if (seedEntry != null) {
            String normName(String n) => n
                .toLowerCase()
                .replaceFirst(RegExp(r'^tafsir\s+'), '')
                .replaceAll(RegExp(r'[^a-z]'), '');
            final seedTafsirs = {
              for (final t in seedEntry.step4Tafsirs) normName(t.name): t,
            };
            var filled = false;
            final tafsirs = result.step4Tafsirs.map((t) {
              final seedTafsir = seedTafsirs[normName(t.name)];
              if (t.hasFullMeaning) {
                // Full meaning already shown. Repair a stale stored
                // kind so the label can never say summary only, and
                // fill a missing short exact excerpt from seed.
                final quoteGap = (t.quotedPhrase ?? '').trim().isEmpty &&
                    (seedTafsir?.quotedPhrase ?? '').trim().isNotEmpty;
                if (t.textKind == 'summary' || quoteGap) {
                  filled = true;
                  return t.copyWith(
                    textKind: t.textKind == 'summary' ? 'faithful' : t.textKind,
                    quotedPhrase: quoteGap ? seedTafsir!.quotedPhrase : t.quotedPhrase,
                  );
                }
                return t;
              }
              if (seedTafsir == null || !seedTafsir.hasFullMeaning) {
                return t;
              }
              filled = true;
              return t.copyWith(
                summary: seedTafsir.summary,
                sourceUrl: seedTafsir.sourceUrl,
                sourceNote: seedTafsir.sourceNote,
                textKind: seedTafsir.textKind,
                quotedPhrase: (t.quotedPhrase ?? '').trim().isEmpty
                    ? seedTafsir.quotedPhrase
                    : t.quotedPhrase,
              );
            }).toList();
            if (filled) result = result.copyWith(step4Tafsirs: tafsirs);
          }
          return result;
        }).toList();
        final merged = [
          ...enriched,
          ...seed.where((e) => !slugs.contains(e.slug)),
        ];
        return sortEntries(merged);
      }
    } catch (_) {
      // Fall through to seed below.
    }
    final seed = await _seed.fetchEntries(includeDrafts: includeDrafts);
    if (seed.isNotEmpty) return seed;
    // Last guard: approved seed entries must show even if a status filter
    // above ever excludes them.
    final allSeed = await _seed.fetchEntries(includeDrafts: true);
    return allSeed
        .where((e) => includeDrafts || e.isPublished || e.isApprovedDraft)
        .toList();
  }

  Future<List<AyatEntry>> _fetchEntriesFromAppwrite({
    bool includeDrafts = false,
  }) async {
    final ayatDocs = await _service.databases.listDocuments(
      databaseId: AppConfig.appwriteDatabaseId,
      collectionId: AppConfig.appwriteAyatCollectionId,
      queries: [
        if (!includeDrafts) Query.notEqual('status', 'draft'),
        Query.limit(200),
      ],
    );

    final tafsirDocs = await _service.databases.listDocuments(
      databaseId: AppConfig.appwriteDatabaseId,
      collectionId: AppConfig.appwriteTafsirCollectionId,
      queries: [Query.limit(1000)],
    );

    final bySlug = <String, List<TafsirCitation>>{};
    for (final doc in tafsirDocs.documents) {
      final data = doc.data;
      final slug = (data['ayatSlug'] ?? '').toString();
      if (slug.isEmpty) continue;
      final citation = TafsirCitation.fromJson({
        ...data,
        r'$id': doc.$id,
      });
      bySlug.putIfAbsent(slug, () => []).add(citation);
    }

    final entries = <AyatEntry>[];
    for (final doc in ayatDocs.documents) {
      final slug = (doc.data['slug'] ?? doc.$id).toString();
      final linked = bySlug[slug] ?? const <TafsirCitation>[];
      // Preserve canonical 5-tafsir order.
      linked.sort((a, b) {
        final ai = AppConfig.requiredTafsirs.indexOf(a.name);
        final bi = AppConfig.requiredTafsirs.indexOf(b.name);
        return (ai == -1 ? 99 : ai).compareTo(bi == -1 ? 99 : bi);
      });
      entries.add(AyatEntry.fromAppwriteDocument(doc.data, linked));
    }

    return sortEntries(entries);
  }

  @override
  Future<List<String>> fetchTopics() async {
    try {
      final docs = await _service.databases.listDocuments(
        databaseId: AppConfig.appwriteDatabaseId,
        collectionId: AppConfig.appwriteTopicsCollectionId,
        queries: [Query.orderAsc('name'), Query.limit(100)],
      );
      final topics = docs.documents
          .map((d) => (d.data['name'] ?? '').toString().trim())
          .where((name) => name.isNotEmpty)
          .toList();
      if (topics.isNotEmpty) return topics;
    } catch (_) {
      // Fall through to seed topics below.
    }
    return _seed.fetchTopics();
  }

  @override
  Future<void> upsertEntry(AyatEntry entry) async {
    final docId = entry.slug;
    final data = entry.toAppwriteDocument();

    final permissions = [
      if (entry.status != 'draft') Permission.read(Role.any()),
      Permission.read(Role.label(AppConfig.appwriteAdminLabel)),
      Permission.update(Role.label(AppConfig.appwriteAdminLabel)),
      Permission.delete(Role.label(AppConfig.appwriteAdminLabel)),
    ];

    await _service.databases.upsertDocument(
      databaseId: AppConfig.appwriteDatabaseId,
      collectionId: AppConfig.appwriteAyatCollectionId,
      documentId: docId,
      data: data,
      permissions: permissions,
    );

    // Upsert all 5 tafsir citation documents linked by `ayatSlug`.
    for (var i = 0; i < entry.step4Tafsirs.length; i++) {
      final tafsir = entry.step4Tafsirs[i];
      final tDocId = tafsir.id ?? '${entry.slug}-t${i + 1}';
      await _service.databases.upsertDocument(
        databaseId: AppConfig.appwriteDatabaseId,
        collectionId: AppConfig.appwriteTafsirCollectionId,
        documentId: tDocId,
        data: {
          ...tafsir.toAppwriteJson(),
          'ayatSlug': entry.slug,
          'sortOrder': i + 1,
        },
        permissions: permissions,
      );
    }

    // Ensure topics exist in `topics` collection.
    for (final topicName in entry.topics) {
      final topicId = topicName
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
          .replaceAll(RegExp(r'^-|-$'), '');
      if (topicId.isEmpty) continue;
      await _service.databases.upsertDocument(
        databaseId: AppConfig.appwriteDatabaseId,
        collectionId: AppConfig.appwriteTopicsCollectionId,
        documentId: topicId,
        data: {'name': topicName, 'slug': topicId},
        permissions: [
          Permission.read(Role.any()),
          Permission.update(Role.label(AppConfig.appwriteAdminLabel)),
          Permission.delete(Role.label(AppConfig.appwriteAdminLabel)),
        ],
      );
    }
  }

  @override
  Future<void> deleteEntry(String slug) async {
    final linked = await _service.databases.listDocuments(
      databaseId: AppConfig.appwriteDatabaseId,
      collectionId: AppConfig.appwriteTafsirCollectionId,
      queries: [Query.equal('ayatSlug', slug), Query.limit(20)],
    );
    for (final doc in linked.documents) {
      await _service.databases.deleteDocument(
        databaseId: AppConfig.appwriteDatabaseId,
        collectionId: AppConfig.appwriteTafsirCollectionId,
        documentId: doc.$id,
      );
    }
    await _service.databases.deleteDocument(
      databaseId: AppConfig.appwriteDatabaseId,
      collectionId: AppConfig.appwriteAyatCollectionId,
      documentId: slug,
    );
  }
}

/// Orders thematic opening entries first by `publicationOrder`, then daily
/// entries by `revelationOrder` (or `publicationOrder` if unset).
List<AyatEntry> sortEntries(List<AyatEntry> entries) {
  final sorted = List<AyatEntry>.from(entries);
  sorted.sort((a, b) {
    if (a.isThematicOpening != b.isThematicOpening) {
      return a.isThematicOpening ? -1 : 1;
    }
    if (!a.isThematicOpening &&
        a.revelationOrder != null &&
        b.revelationOrder != null) {
      return a.revelationOrder!.compareTo(b.revelationOrder!);
    }
    return a.publicationOrder.compareTo(b.publicationOrder);
  });
  return sorted;
}
