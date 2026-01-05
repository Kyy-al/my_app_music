/// Konsep OOP: ABSTRACTION & INHERITANCE
/// Abstract class sebagai blueprint untuk semua media player
/// Mendefinisikan kontrak yang HARUS diimplementasikan oleh subclass
abstract class MediaPlayer {
  /// Method abstract untuk memutar media
  void play();

  /// Method abstract untuk pause media
  void pause();

  /// Method abstract untuk stop media
  void stop();

  /// Method abstract untuk next track
  void next();

  /// Method abstract untuk previous track
  void previous();

  /// Method abstract untuk seek ke posisi tertentu
  void seek(Duration position);
}
