class Song {
  String _title;
  String _artist;
  final String _filePath; 
  Duration _duration;

  Song({
    required String title,
    required String artist,
    required String filePath,
    Duration? duration,
  })  : _title = title,
        _artist = artist,
        _filePath = filePath,
        _duration = duration ?? Duration.zero;

  
  String get title => _title;
  String get artist => _artist;
  String get filePath => _filePath;
  Duration get duration => _duration;

  
  set title(String value) {
    if (value.isNotEmpty) {
      _title = value;
    }
  }

  set artist(String value) {
    if (value.isNotEmpty) {
      _artist = value;
    }
  }

  set duration(Duration value) => _duration = value;

  
  String getFormattedDuration() {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String minutes = twoDigits(_duration.inMinutes.remainder(60));
    String seconds = twoDigits(_duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  /// Method untuk mendapatkan info lengkap lagu
  String getFullInfo() {
    return "$_title - $_artist (${getFormattedDuration()})";
  }
}
