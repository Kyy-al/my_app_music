import '../models/song.dart';

/// Konsep OOP: POLYMORPHISM
/// Interface untuk berbagai strategi sorting playlist
/// Memungkinkan multiple implementasi dengan behavior berbeda
abstract class PlaylistStrategy {
  /// Method yang harus diimplementasikan oleh semua strategi
  void organize(List<Song> songs);

  /// Method untuk mendapatkan nama strategi
  String getStrategyName();
}
