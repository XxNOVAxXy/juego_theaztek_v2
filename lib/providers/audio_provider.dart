import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class AudioProvider extends ChangeNotifier with WidgetsBindingObserver {
  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  double _musicVolume = 0.5;
  double _sfxVolume = 1.0;

  double get musicVolume => _musicVolume;
  double get sfxVolume => _sfxVolume;

  AudioProvider() {
    _initAudio();
    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> _initAudio() async {
    await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
    await _bgmPlayer.setVolume(_musicVolume);
    await _sfxPlayer.setVolume(_sfxVolume);
    // Start playing background music automatically
    _playBackgroundMusic();
  }

  Future<void> _playBackgroundMusic() async {
    try {
      await _bgmPlayer.play(AssetSource('audio/background_music.mp3'));
    } catch (_) {
      // Ignore if asset is missing
    }
  }

  Future<void> playClickSound() async {
    try {
      await _sfxPlayer.play(AssetSource('audio/click.wav'), volume: _sfxVolume);
    } catch (_) {
      // Ignore if asset is missing
    }
  }

  void setMusicVolume(double volume) {
    _musicVolume = volume;
    _bgmPlayer.setVolume(volume);
    notifyListeners();
  }

  void setSfxVolume(double volume) {
    _sfxVolume = volume;
    _sfxPlayer.setVolume(volume);
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _bgmPlayer.pause();
    } else if (state == AppLifecycleState.resumed) {
      _bgmPlayer.resume();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _bgmPlayer.dispose();
    _sfxPlayer.dispose();
    super.dispose();
  }
}
