import 'package:flutter/material.dart';

/// Widget untuk kontrol pemutaran musik
/// Reusable component yang bisa digunakan di berbagai tempat
class PlayerControls extends StatelessWidget {
  final bool isPlaying;
  final VoidCallback onPrevious;
  final VoidCallback onPlayPause;
  final VoidCallback onNext;

  const PlayerControls({
    super.key,
    required this.isPlaying,
    required this.onPrevious,
    required this.onPlayPause,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Previous Button
        IconButton(
          icon: const Icon(Icons.skip_previous),
          iconSize: 40,
          color: Colors.white,
          onPressed: onPrevious,
        ),

        const SizedBox(width: 20),

        // Play / Pause Button
        Container(
          decoration: BoxDecoration(
            color: Colors.green,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.green.withOpacity(0.3),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(
              isPlaying ? Icons.pause : Icons.play_arrow,
            ),
            iconSize: 48,
            color: Colors.white,
            onPressed: onPlayPause,
          ),
        ),

        const SizedBox(width: 20),

        // Next Button
        IconButton(
          icon: const Icon(Icons.skip_next),
          iconSize: 40,
          color: Colors.white,
          onPressed: onNext,
        ),
      ],
    );
  }
}