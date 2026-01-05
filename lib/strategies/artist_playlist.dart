import '../models/song.dart';
import 'playlist_strategy.dart';

/// Konsep OOP: POLYMORPHISM
/// Implementasi konkret untuk sorting berdasarkan artis
class ArtistPlaylist implements PlaylistStrategy {
  @override
  void organize(List<Song> songs) {
    // Sort berdasarkan artist, kemudian title
    songs.sort((a, b) {
      final artistCompare =
          a.artist.toLowerCase().compareTo(b.artist.toLowerCase());

      if (artistCompare != 0) return artistCompare;

      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });
  }

  @override
  String getStrategyName() => 'By Artist';
}
