import '../models/song.dart';
import 'playlist_strategy.dart';

/// Konsep OOP: POLYMORPHISM
/// Implementasi konkret untuk sorting berdasarkan abjad
class AlphabeticalPlaylist implements PlaylistStrategy {
  @override
  void organize(List<Song> songs) {
    // Sort berdasarkan title secara alfabetikal
    songs.sort(
      (a, b) =>
          a.title.toLowerCase().compareTo(b.title.toLowerCase()),
    );
  }

  @override
  String getStrategyName() => 'Alphabetical (A-Z)';
}
