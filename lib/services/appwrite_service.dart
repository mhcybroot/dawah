import 'dart:typed_data';

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:crypto/crypto.dart';

import '../config/app_config.dart';

/// Wrapper around the official Appwrite SDK client.
///
/// Only initialized when `AppConfig.useAppwrite` is true (i.e. endpoint and
/// project ID are provided via `--dart-define`). Never stores API keys.
class AppwriteService {
  AppwriteService()
      : client = Client()
          ..setEndpoint(AppConfig.appwriteEndpoint)
          ..setProject(AppConfig.appwriteProjectId) {
    account = Account(client);
    databases = Databases(client);
    storage = Storage(client);
  }

  final Client client;
  late final Account account;
  late final Databases databases;
  late final Storage storage;

  Future<models.User?> getCurrentUser() async {
    // A reload can race the stored session cookie, so retry once before
    // deciding the editor is signed out.
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        return await account.get();
      } catch (_) {
        if (attempt == 0) {
          await Future<void>.delayed(const Duration(milliseconds: 350));
        }
      }
    }
    return null;
  }

  bool isAdminUser(models.User? user) {
    if (user == null) return false;
    return user.labels.contains(AppConfig.appwriteAdminLabel);
  }

  Future<models.User> signInAdmin({
    required String email,
    required String password,
  }) async {
    await account.createEmailPasswordSession(email: email, password: password);
    final user = await account.get();
    if (!isAdminUser(user)) {
      await signOut();
      throw StateError(
        'This account does not have the "${AppConfig.appwriteAdminLabel}" role label in Appwrite.',
      );
    }
    return user;
  }

  Future<void> signOut() async {
    try {
      await account.deleteSession(sessionId: 'current');
    } catch (_) {
      // Ignore if session already expired.
    }
  }

  /// Uploads an image file to the configured Appwrite Storage bucket after
  /// checking `media_assets` for an identical SHA-256 hash to prevent duplicates.
  Future<({String fileId, String viewUrl, bool deduplicated})> uploadPhoto({
    required String fileName,
    required Uint8List bytes,
  }) async {
    final hash = sha256.convert(bytes).toString();
    final existing = await databases.listDocuments(
      databaseId: AppConfig.appwriteDatabaseId,
      collectionId: AppConfig.appwriteMediaCollectionId,
      queries: [Query.equal('fileHash', hash), Query.limit(1)],
    );
    if (existing.documents.isNotEmpty) {
      final doc = existing.documents.first.data;
      return (
        fileId: (doc['fileId'] ?? '').toString(),
        viewUrl: (doc['viewUrl'] ?? '').toString(),
        deduplicated: true,
      );
    }

    final file = await storage.createFile(
      bucketId: AppConfig.appwriteBucketId,
      fileId: ID.unique(),
      file: InputFile.fromBytes(bytes: bytes, filename: fileName),
      permissions: [
        Permission.read(Role.any()),
      ],
    );
    final endpoint = AppConfig.appwriteEndpoint.replaceAll(RegExp(r'/$'), '');
    final viewUrl =
        '$endpoint/storage/buckets/${AppConfig.appwriteBucketId}/files/${file.$id}/view?project=${AppConfig.appwriteProjectId}';

    await databases.createDocument(
      databaseId: AppConfig.appwriteDatabaseId,
      collectionId: AppConfig.appwriteMediaCollectionId,
      documentId: ID.unique(),
      data: {
        'fileId': file.$id,
        'fileName': fileName,
        'fileHash': hash,
        'viewUrl': viewUrl,
      },
      permissions: [
        Permission.read(Role.any()),
        Permission.update(Role.label(AppConfig.appwriteAdminLabel)),
        Permission.delete(Role.label(AppConfig.appwriteAdminLabel)),
      ],
    );

    return (fileId: file.$id, viewUrl: viewUrl, deduplicated: false);
  }
}
