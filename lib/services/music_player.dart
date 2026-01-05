import 'package:audioplayers/audioplayers.dart';

import '../models/song.dart';
import 'media_player.dart';

/// Konsep OOP: INHERITANCE
/// MusicPlayer inherit dari MediaPlayer dan mengimplementasikan semua method
class MusicPlayer extends MediaPlayer {
  final AudioPlayer _audioPlayer = AudioPlayer();

  List<Song> _playlist = [];
  int _currentIndex = 0;
  bool _isPlaying = false;

  /// Getters untuk akses read-only
  List<Song> get playlist => _playlist;
  int get currentIndex => _currentIndex;
  bool get isPlaying => _isPlaying;

  Song? get currentSong =>
      _playlist.isEmpty ? null : _playlist[_currentIndex];

  AudioPlayer get audioPlayer => _audioPlayer;

  /// Method untuk menambah lagu ke playlist
  void addSong(Song song) {
    _playlist.add(song);
  }

  /// Method untuk menambah multiple songs sekaligus
  void addSongs(List<Song> songs) {
    _playlist.addAll(songs);
  }

  /// Method untuk hapus lagu dari playlist
  void removeSong(int index) {
    if (index < 0 || index >= _playlist.length) return;

    _playlist.removeAt(index);

    // Adjust current index jika perlu
    if (_currentIndex >= _playlist.length && _playlist.isNotEmpty) {
      _currentIndex = _playlist.length - 1;
    } else if (_playlist.isEmpty) {
      _currentIndex = 0;
      stop();
    }
  }

  /// Method untuk clear seluruh playlist
  void clearPlaylist() {
    stop();
    _playlist.clear();
    _currentIndex = 0;
  }

  /// Override method play dari parent class
  @override
  void play() async {
    if (_playlist.isEmpty) return;

    try {
      await _audioPlayer.play(
        DeviceFileSource(_playlist[_currentIndex].filePath),
      );
      _isPlaying = true;
    } catch (e) {
      print('Error playing song: $e');
      _isPlaying = false;
    }
  }

  /// Override method pause dari parent class
  @override
  void pause() async {
    await _audioPlayer.pause();
    _isPlaying = false;
  }

  /// Override method stop dari parent class
  @override
  void stop() async {
    await _audioPlayer.stop();
    _isPlaying = false;
  }

  /// Override method next dari parent class
  @override
  void next() {
    if (_playlist.isEmpty) return;

    stop();
    _currentIndex = (_currentIndex + 1) % _playlist.length;
    play();
  }

  /// Override method previous dari parent class
  @override
  void previous() {
    if (_playlist.isEmpty) return;

    stop();
    _currentIndex =
        (_currentIndex - 1 + _playlist.length) % _playlist.length;
    play();
  }

  /// Override method seek dari parent class
  @override
  void seek(Duration position) async {
    await _audioPlayer.seek(position);
  }

  /// Method untuk memilih lagu tertentu
  void selectSong(int index) {
    if (index < 0 || index >= _playlist.length) return;

    stop();
    _currentIndex = index;
    play();
  }

  /// Method untuk set volume (0.0 - 1.0)
  void setVolume(double volume) async {
    await _audioPlayer.setVolume(volume.clamp(0.0, 1.0));
  }

  /// Method untuk cleanup resource
  void dispose() {
    _audioPlayer.dispose();
  }

  /// Method untuk mendapatkan total songs
  int getTotalSongs() => _playlist.length;

  /// Method untuk check apakah playlist kosong
  bool isEmpty() => _playlist.isEmpty;
}
