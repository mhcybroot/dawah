// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

class AyatAudioPlayer {
  html.AudioElement? _audio;
  String? _url;
  void Function()? onEnded;

  bool get supported => true;
  bool get playing => _audio != null && !_audio!.paused && !_audio!.ended;

  Future<bool> toggle(String url, double speed) async {
    if (_audio == null || _url != url) {
      _audio?.pause();
      _url = url;
      _audio = html.AudioElement(url)..preload = 'auto';
      _audio!.onEnded.listen((_) => onEnded?.call());
    }
    _audio!.playbackRate = speed;
    if (playing) {
      _audio!.pause();
    } else {
      await _audio!.play();
    }
    return true;
  }

  void setSpeed(double speed) {
    if (_audio != null) _audio!.playbackRate = speed;
  }

  void stop() => _audio?.pause();
  void dispose() {
    _audio?.pause();
    _audio = null;
  }
}
