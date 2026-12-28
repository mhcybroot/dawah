class AyatAudioPlayer {
  void Function()? onEnded;
  void Function(Duration position, Duration duration)? onProgress;
  bool get supported => false;
  bool get playing => false;
  Duration get position => Duration.zero;
  Duration get duration => Duration.zero;
  Future<bool> toggle(String url, double speed) async => false;
  void preload(String url) {}
  void setSpeed(double speed) {}
  void seekToFraction(double fraction) {}
  void stop() {}
  void dispose() {}
}
