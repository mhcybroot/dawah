/// Verified verse by verse recitation audio from the Islamic Network CDN,
/// edition ar.alafasy (Mishary Rashid Alafasy). Checked reachable
/// 28 Dec 2026 for Quran 51:56 (global ayah 4731) and 52:35 (4770).
const List<int> surahAyahCounts = [
  7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52, 99,
  128, 111, 110, 98, 135, 112, 78, 118, 64, 77, 227, 93, 88, 69, 60, 34,
  30, 73, 54, 45, 83, 182, 88, 75, 85, 54, 53, 89, 59, 37, 35, 38, 29,
  18, 45, 60, 49, 62, 55, 78, 96, 29, 22, 24, 13, 14, 11, 11, 18, 12, 12,
  30, 52, 52, 44, 28, 28, 20, 56, 40, 31, 50, 40, 46, 42, 29, 19, 36, 25,
  22, 17, 19, 26, 30, 20, 15, 21, 11, 8, 8, 19, 5, 8, 8, 11, 11, 8, 3, 9,
  5, 4, 7, 3, 6, 3, 5, 4, 5, 6,
];

int globalAyahNumber(int surahNumber, int ayahNumber) {
  var total = ayahNumber;
  for (var i = 0; i < surahNumber - 1 && i < surahAyahCounts.length; i++) {
    total += surahAyahCounts[i];
  }
  return total;
}

String ayatAudioUrl(int surahNumber, int ayahNumber) =>
    'https://cdn.islamic.network/quran/audio/128/ar.alafasy/'
    '${globalAyahNumber(surahNumber, ayahNumber)}.mp3';

/// Plain clock text for the audio bar, for example 0:07 or 1:05.
String formatAudioTime(Duration value) {
  final totalSeconds = value.inSeconds < 0 ? 0 : value.inSeconds;
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}
