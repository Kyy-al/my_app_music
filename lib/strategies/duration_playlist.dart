import '../models/song.dart';
import 'playlist_strategy.dart';

/// Konsep OOP: POLYMORPHISM
/// Implementasi konkret untuk sorting berdasarkan durasi
class DurationPlaylist implements PlaylistStrategy {
  @override
  void organize(List<Song> songs) {
    // Sort berdasarkan durasi dari terpendek ke terpanjang
    songs.sort(
      (a, b) => a.duration.compareTo(b.duration),
    );
  }

  @override
  String getStrategyName() => 'By Duration';
}
