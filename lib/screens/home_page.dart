import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../models/song.dart';
import '../services/music_player.dart';

import '../strategies/playlist_strategy.dart';
import '../strategies/alphabetical_playlist.dart';
import '../strategies/artist_playlist.dart';
import '../strategies/duration_playlist.dart';

import '../widgets/now_playing_widget.dart';
import '../widgets/song_list_item.dart';

/// Konsep OOP: COMPOSITION
/// HomePage menggunakan objek dari berbagai class (has-a relationship)
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Instance dari MusicPlayer (Composition)
  final MusicPlayer _musicPlayer = MusicPlayer();

  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _setupAudioPlayer();
  }

  /// Setup listener untuk audio player
  void _setupAudioPlayer() {
    // Listen untuk perubahan posisi
    _musicPlayer.audioPlayer.onPositionChanged.listen((position) {
      if (mounted) {
        setState(() {
          _currentPosition = position;
        });
      }
    });

    // Listen untuk perubahan durasi
    _musicPlayer.audioPlayer.onDurationChanged.listen((duration) {
      if (mounted) {
        setState(() {
          _totalDuration = duration;
          if (_musicPlayer.currentSong != null) {
            _musicPlayer.currentSong!.duration = duration;
          }
        });
      }
    });

    // Listen untuk completion (lagu selesai)
    _musicPlayer.audioPlayer.onPlayerComplete.listen((_) {
      _musicPlayer.next();
      if (mounted) {
        setState(() {});
      }
    });
  }

  /// Method untuk memilih dan menambah lagu
  Future<void> _pickAndAddSong() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
      allowMultiple: true,
    );

    if (result != null) {
      for (var file in result.files) {
        if (file.path != null) {
          String fileName = file.name.replaceAll(
            RegExp(r'\.(mp3|wav|m4a|aac)$'),
            '',
          );

          Song newSong = Song(
            title: fileName,
            artist: 'Unknown Artist',
            filePath: file.path!,
          );

          _musicPlayer.addSong(newSong);
        }
      }

      if (mounted) {
        setState(() {});

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${result.files.length} lagu ditambahkan'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  /// Method untuk menampilkan dialog edit lagu
  void _showEditDialog(int index) {
    Song song = _musicPlayer.playlist[index];
    TextEditingController titleController =
        TextEditingController(text: song.title);
    TextEditingController artistController =
        TextEditingController(text: song.artist);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Lagu'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Judul Lagu',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.music_note),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: artistController,
              decoration: const InputDecoration(
                labelText: 'Artis',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                song.title = titleController.text;
                song.artist = artistController.text;
              });
              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Lagu berhasil diupdate'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  /// Method untuk konfirmasi hapus lagu
  void _confirmDeleteSong(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Lagu'),
        content: Text(
          'Hapus "${_musicPlayer.playlist[index].title}" dari playlist?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _musicPlayer.removeSong(index);
              });
              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Lagu dihapus dari playlist'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  /// Method untuk sort playlist (Polymorphism)
  void _sortPlaylist(PlaylistStrategy strategy) {
    setState(() {
      strategy.organize(_musicPlayer.playlist);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Playlist diurutkan: ${strategy.getStrategyName()}',
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Music Player',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        actions: [
          // Sort Menu
          PopupMenuButton<PlaylistStrategy>(
            icon: const Icon(Icons.sort),
            tooltip: 'Urutkan Playlist',
            onSelected: _sortPlaylist,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: AlphabeticalPlaylist(),
                child: const Row(
                  children: [
                    Icon(Icons.sort_by_alpha, size: 20),
                    SizedBox(width: 8),
                    Text('Urutkan A-Z'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: ArtistPlaylist(),
                child: const Row(
                  children: [
                    Icon(Icons.person, size: 20),
                    SizedBox(width: 8),
                    Text('Urutkan Artis'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: DurationPlaylist(),
                child: const Row(
                  children: [
                    Icon(Icons.timer, size: 20),
                    SizedBox(width: 8),
                    Text('Urutkan Durasi'),
                  ],
                ),
              ),
            ],
          ),

          // Clear Playlist
          if (_musicPlayer.playlist.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Hapus Semua',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Hapus Semua Lagu'),
                    content:
                        const Text('Hapus semua lagu dari playlist?'),
                    actions: [
                      TextButton(
                        onPressed: () =>
                            Navigator.pop(context),
                        child: const Text('Batal'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _musicPlayer.clearPlaylist();
                          });
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        child: const Text('Hapus Semua'),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Now Playing Widget
          if (_musicPlayer.currentSong != null)
            NowPlayingWidget(
              song: _musicPlayer.currentSong!,
              isPlaying: _musicPlayer.isPlaying,
              currentPosition: _currentPosition,
              totalDuration: _totalDuration,
              onPrevious: () {
                _musicPlayer.previous();
                setState(() {});
              },
              onPlayPause: () {
                if (_musicPlayer.isPlaying) {
                  _musicPlayer.pause();
                } else {
                  _musicPlayer.play();
                }
                setState(() {});
              },
              onNext: () {
                _musicPlayer.next();
                setState(() {});
              },
              onSeek: (value) async {
                _musicPlayer.seek(
                  Duration(seconds: value.toInt()),
                );
              },
            ),

          // Playlist Header
          if (_musicPlayer.playlist.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey.shade900,
              child: Row(
                children: [
                  const Icon(
                    Icons.queue_music,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Playlist (${_musicPlayer.getTotalSongs()} lagu)',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

          // Playlist
          Expanded(
            child: _musicPlayer.playlist.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.music_off,
                          size: 80,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Playlist Kosong',
                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.grey.shade400,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap tombol + untuk menambah lagu',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount:
                        _musicPlayer.playlist.length,
                    padding:
                        const EdgeInsets.only(bottom: 80),
                    itemBuilder: (context, index) {
                      Song song =
                          _musicPlayer.playlist[index];
                      bool isCurrentSong =
                          index ==
                              _musicPlayer.currentIndex;

                      return SongListItem(
                        song: song,
                        isCurrentSong: isCurrentSong,
                        onTap: () {
                          _musicPlayer.selectSong(index);
                          setState(() {});
                        },
                        onEdit: () =>
                            _showEditDialog(index),
                        onDelete: () =>
                            _confirmDeleteSong(index),
                      );
                    },
                  ),
          ),
        ],
      ), 
      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: _pickAndAddSong,
        backgroundColor: Colors.green,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Lagu'),
      ),
    );
  }

  @override
  void dispose() {
    _musicPlayer.dispose();
    super.dispose();
  }
}
