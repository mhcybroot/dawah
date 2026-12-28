import 'package:flutter_test/flutter_test.dart';
import 'package:why_are_we_here/services/quran_audio.dart';

void main() {
  test('Ayat audio URL uses correct global ayah number', () {
    expect(globalAyahNumber(1, 1), 1);
    expect(globalAyahNumber(51, 56), 4731);
    expect(globalAyahNumber(52, 35), 4770);
    expect(globalAyahNumber(114, 6), 6236);
    expect(
      ayatAudioUrl(51, 56),
      'https://cdn.islamic.network/quran/audio/128/ar.alafasy/4731.mp3',
    );
    expect(
      ayatAudioUrl(52, 35),
      'https://cdn.islamic.network/quran/audio/128/ar.alafasy/4770.mp3',
    );
    expect(surahAyahCounts.length, 114);
    expect(surahAyahCounts.fold<int>(0, (a, b) => a + b), 6236);
  });

  test('Audio clock text is plain and correct', () {
    expect(formatAudioTime(Duration.zero), '0:00');
    expect(formatAudioTime(const Duration(seconds: 7)), '0:07');
    expect(formatAudioTime(const Duration(seconds: 65)), '1:05');
  });
}
