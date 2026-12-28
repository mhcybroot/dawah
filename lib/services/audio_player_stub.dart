class AyatAudioPlayer {
  void Function()? onEnded;
  bool get supported => false;
  bool get playing => false;
  Future<bool> toggle(String url, double speed) async => false;
  void setSpeed(double speed) {}
  void stop() {}
  void dispose() {}
}
