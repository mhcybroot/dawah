import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:why_are_we_here/models/ayat_entry.dart';

void main() {
  test('Appwrite payload has only schema attributes, no unknown fields', () {
    final schema = jsonDecode(
      File('appwrite/collections.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final collections =
        ((schema['databases'] as List).first as Map)['collections'] as List;
    final ayat = collections.firstWhere((c) => c[r'$id'] == 'ayat_entries');
    final allowed = {
      for (final a in ayat['attributes'] as List) (a as Map)['key'] as String,
    };

    final seed = jsonDecode(
      File('assets/seed/52-35.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final entry = AyatEntry.fromJson(seed).copyWith(
      audioRecitationUrl: 'https://example.com/audio.mp3',
      audioReciter: 'Test Reciter',
      relatedAyatRefs: const ['51:56'],
      dawahAngle: 'logic',
      dawahFormat: 'question',
    );

    final payload = entry.toAppwriteDocument();
    expect(payload.keys.toSet().difference(allowed), isEmpty,
        reason: 'Appwrite rejects unknown attributes on admin save');
    expect(payload, isNot(contains('audioRecitationUrl')));
  });
}
