import 'package:why_are_we_here/data/curated_guides.dart';
import 'package:why_are_we_here/models/ayat_entry.dart';
import 'package:why_are_we_here/data/word_by_word.dart';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('duas are cited and not pending', () {
    expect(CuratedGuides.duas.every((d) => !d.pending), isTrue);
    expect(CuratedGuides.duas[0].note, contains('Sahih Muslim 2721'));
    expect(CuratedGuides.duas[1].note, contains('Sahih al-Bukhari 6369'));
  });
  test('names of Allah cited from Quran 59', () {
    final ready = CuratedGuides.namesOfAllah.where((n) => !n.pending).toList();
    expect(ready.length, 99);
    expect(ready.every((n) => n.source.contains('Quran')), isTrue);
    expect(ready.map((n) => n.name), containsAll(<String>['Ar-Rahman', 'Al-Malik', 'Al-Mutakabbir', 'Al-Bari', 'Al-Musawwir', 'Al-Hakim']));
    // Ayat al-Kursi names and the four names of Al-Hadid, each cited.
    expect(ready.map((n) => n.name), containsAll(<String>['Al-Hayy', 'Al-Qayyum', 'Al-Aliyy', 'Al-Azim', 'Al-Awwal', 'Al-Akhir', 'Az-Zahir', 'Al-Batin', 'Al-Alim']));
    expect(
      ready.where((n) => n.source == 'Quran 2:255').length,
      4,
    );
    expect(
      ready.where((n) => n.source == 'Quran 57:3').length,
      5,
    );
    // Oneness names and the giving names, each cited to its ayat.
    expect(ready.map((n) => n.name), containsAll(<String>['Al-Ahad', 'As-Samad', 'Al-Wahid', 'Al-Qahhar', 'Al-Ghaffar', 'Al-Wahhab', 'Al-Fattah']));
    expect(ready.singleWhere((n) => n.name == 'Al-Ahad').source, 'Quran 112:1');
    expect(ready.singleWhere((n) => n.name == 'As-Samad').source, 'Quran 112:2');
    expect(ready.where((n) => n.source == 'Quran 38:65').length, 2);
    // Loving, generous and watchful names, each cited to its ayat.
    expect(ready.map((n) => n.name), containsAll(<String>['Al-Wadud', 'Al-Majid', 'Al-Karim', 'Al-Akram', 'Al-A\'la', 'Al-Kabir', 'Al-Hafiz', 'Ar-Raqib']));
    expect(ready.singleWhere((n) => n.name == 'Al-Wadud').source, 'Quran 85:14');
    expect(ready.singleWhere((n) => n.name == 'Al-Akram').source, 'Quran 96:3');
    expect(ready.singleWhere((n) => n.name == 'Ar-Raqib').source, 'Quran 33:52');
    // Forgiving, hearing, seeing and trusting names, each cited.
    expect(ready.map((n) => n.name), containsAll(<String>['Al-Ghafur', 'Al-Halim', 'Ash-Shakur', "As-Sami'", 'Al-Baseer', 'Al-Lateef', 'Al-Khabeer', 'Al-Haqq', 'Al-Wakeel', 'Al-Qadeer']));
    expect(ready.singleWhere((n) => n.name == 'Al-Baseer').source, 'Quran 42:11');
    expect(ready.where((n) => n.source == 'Quran 67:14').length, 2);
    expect(ready.map((n) => n.name), containsAll(<String>["Ar-Ra'uf", 'Malik al-Mulk', 'Dhul-Jalali wal-Ikram', 'Al-Jami', 'Al-Ghaniyy', 'Al-Hamid', 'Al-Mubdi', "Al-Mu'id", 'Al-Muhyi', 'Al-Mumit']));
    expect(ready.singleWhere((n) => n.name == 'Al-Jami').source, 'Quran 3:9');
    expect(ready.where((n) => n.source == 'Quran 85:13').length, 2);
    // Final 39 names, each cited to the Quran.
    expect(ready.map((n) => n.name), containsAll(<String>['Al-Qabid', 'Al-Basit', 'Al-Khafid', 'Ar-Rafi', "Al-Mu'izz", 'Al-Mudhill', 'Al-Hakam', 'Al-Adl', 'Al-Muqit', 'Al-Hasib', 'Al-Jalil', 'Al-Mujib', 'Al-Wasi', "Al-Ba'ith", 'Ash-Shahid', 'Al-Qawiyy', 'Al-Waliyy', 'Al-Muhsi', 'Al-Qadir', 'Al-Muqtadir', 'Al-Wali', "Al-Muta'ali", 'Al-Barr', 'At-Tawwab', 'Al-Muntaqim', 'Al-Afuww', 'Al-Muqsit', 'Al-Mughni', 'Ad-Darr', "An-Nafi'", 'An-Nur', 'Al-Hadi', "Al-Badi'", 'Al-Baqi', 'Al-Warith', "Al-Musta'an", 'Al-Ghalib', 'Al-Qahir', 'Al-Fatir']));
    expect(ready.singleWhere((n) => n.name == 'Al-Qabid').source, 'Quran 2:245');
    expect(ready.singleWhere((n) => n.name == 'An-Nur').source, 'Quran 24:35');
    expect(ready.singleWhere((n) => n.name == 'Al-Fatir').source, 'Quran 35:1');
    expect(ready.singleWhere((n) => n.name == 'Al-Khaliq').source, 'Quran 59:24');
    // No duplicate names, and no pending remainder is left.
    expect(ready.map((n) => n.name).toSet().length, ready.length);
    expect(CuratedGuides.namesOfAllah.where((n) => n.pending), isEmpty);
  });
  test('early surah intros present', () {
    final nums = CuratedGuides.surahIntros.map((s) => s.surahNumber).toSet();
    expect(nums, containsAll(<int>[96, 68, 73, 74, 1, 51, 52]));
    expect(
      CuratedGuides.earlyRevelationSequence.any(
        (e) => e.note.contains('Research pending'),
      ),
      isFalse,
    );
  });
  test('backlog guides cited, no research pending', () {
    final notes = [
      ...CuratedGuides.learningPrograms.map((e) => e.statusNote + e.summary),
      ...CuratedGuides.streetDawahKit.map((e) => e.statusNote + e.summary),
      ...CuratedGuides.socialChannels.map((e) => e.statusNote + e.summary),
      ...CuratedGuides.newMuslimStarterGuide.map((e) => e.statusNote + e.summary),
    ];
    expect(notes.any((n) => n.contains('Research pending')), isFalse);
    expect(notes.join(' '), contains('Quran 2:256'));
    expect(notes.join(' '), contains('Quran 51:56'));
  });
  test('word by word for both opening ayat', () {
    expect(WordByWord.bySlug['51-56']!.length, 6);
    expect(WordByWord.bySlug['52-35']!.length, 8);
    expect(WordByWord.bySlug['51-56']!.last.meaning, contains('worship'));
  });
test('opening entries carry bundled photos with alt text', () async {
    for (final slug in ['51-56', '52-35']) {
      final raw = await rootBundle.loadString('assets/seed/$slug.json');
      final entry = jsonDecode(raw) as Map<String, dynamic>;
      final facebook = entry['facebook'] as Map<String, dynamic>;
      expect(facebook['photo'], startsWith('assets/images/ayat-$slug.'));
      expect((facebook['photoAlt'] as String).trim(), isNotEmpty);
      final bytes = await rootBundle.load(facebook['photo'] as String);
      expect(bytes.lengthInBytes, greaterThan(10000));
    }
  });

  test('tafsir text kind is honest and stays out of Appwrite payload', () {
    final faithful = TafsirCitation.fromJson({
      'name': 'Tafsir Ibn Kathir',
      'summary': 'Summary: x\n\nFull tafsir meaning: y',
    });
    expect(faithful.textKind, 'faithful');
    expect(faithful.isExactText, isFalse);
    expect(faithful.toAppwriteJson().containsKey('textKind'), isFalse);
    final short = TafsirCitation.fromJson({'name': 'x', 'summary': 'short'});
    expect(short.textKind, 'summary');
    expect(short.isSummaryOnly, isTrue);
    // An older Appwrite row may store summary while the words shown
    // already carry the full meaning. The label follows the words.
    final stale = TafsirCitation.fromJson({
      'name': 'Tafsir Ibn Kathir',
      'textKind': 'summary',
      'summary': 'Summary: x\n\nFull tafsir meaning text: y',
    });
    expect(stale.textKind, 'faithful');
    expect(stale.isSummaryOnly, isFalse);
    expect(stale.textKindLabelKey, 'tafsir_text_faithful');
  });


  test('both opening entries carry full tafsir meaning in site', () async {
    for (final slug in ['51-56', '52-35']) {
      final raw = await rootBundle.loadString('assets/seed/$slug.json');
      final entry = jsonDecode(raw) as Map<String, dynamic>;
      final tafsirs = entry['step4Tafsirs'] as List<dynamic>;
      expect(tafsirs.length, 5, reason: slug);
      for (final rawTafsir in tafsirs) {
        final t = rawTafsir as Map<String, dynamic>;
        expect(t['textKind'], 'faithful', reason: '$slug ${t['name']}');
        expect(t['summary'], contains('Summary:'), reason: slug);
        expect(t['summary'], contains('Full tafsir meaning'),
            reason: '$slug ${t['name']}');
        expect(t['summary'], contains('Source mentioned:'),
            reason: '$slug ${t['name']}');
        expect(t['summary'], isNot(contains('.pdf')), reason: slug);
      }
    }
  });
}
