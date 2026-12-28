// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

class AyatAudioPlayer {
  html.AudioElement? _audio;
  String? _url;
  void Function()? onEnded;
  void Function(Duration position, Duration duration)? onProgress;

  bool get supported => true;
  bool get playing => _audio != null && !_audio!.paused && !_audio!.ended;

  Duration get position => Duration(
        milliseconds: ((_audio?.currentTime ?? 0) * 1000).round(),
      );

  Duration get duration {
    final seconds = _audio?.duration ?? 0;
    if (!seconds.isFinite || seconds <= 0) return Duration.zero;
    return Duration(milliseconds: (seconds * 1000).round());
  }

  void _report() => onProgress?.call(position, duration);

  Future<bool> toggle(String url, double speed) async {
    if (_audio == null || _url != url) {
      _audio?.pause();
      _url = url;
      _audio = html.AudioElement(url)..preload = 'auto';
      _audio!.onEnded.listen((_) {
        _report();
        onEnded?.call();
      });
      _audio!.onTimeUpdate.listen((_) => _report());
      _audio!.onLoadedMetadata.listen((_) => _report());
      _audio!.onDurationChange.listen((_) => _report());
    }
    _audio!.playbackRate = speed;
    if (playing) {
      _audio!.pause();
    } else {
      await _audio!.play();
    }
    _report();
    return true;
  }

  void preload(String url) {
    if (_audio != null && _url == url) return;
    _audio?.pause();
    _url = url;
    _audio = html.AudioElement(url)..preload = 'metadata';
    _audio!.onEnded.listen((_) { _report(); onEnded?.call(); });
    _audio!.onTimeUpdate.listen((_) => _report());
    _audio!.onLoadedMetadata.listen((_) => _report());
    _audio!.onDurationChange.listen((_) => _report());
  }

  void setSpeed(double speed) {
    if (_audio != null) _audio!.playbackRate = speed;
  }

  void seekToFraction(double fraction) {
    final total = duration;
    if (_audio == null || total == Duration.zero) return;
    final target = total.inMilliseconds * fraction.clamp(0.0, 1.0) / 1000;
    _audio!.currentTime = target;
    _report();
  }

  void stop() => _audio?.pause();
  void dispose() {
    _audio?.pause();
    _audio = null;
  }
}
