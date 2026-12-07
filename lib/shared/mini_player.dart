
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../playing_screen.dart';
import '../services/music_service.dart';

class MiniPlayer extends StatefulWidget {
  const MiniPlayer({super.key});

  @override
  State<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends State<MiniPlayer> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<PlayerState>(
      stream: MusicService.player.onPlayerStateChanged,
      initialData: MusicService.player.state,
      builder: (context, snapshot) {
        final isPlaying = snapshot.data == PlayerState.playing;

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const PlayingScreen(),
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 4,
            ),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF3E2A2A),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Image.asset(
                      'assets/images/${MusicService.currentImage}',
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                    ),
                    const SizedBox(width: 10),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            MusicService.currentTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            MusicService.currentArtist,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Icon(
                      Icons.devices,
                      color: Colors.white,
                      size: 22,
                    ),

                    const SizedBox(width: 12),

                    IconButton(
                      onPressed: () async {
                        if (isPlaying) {
                          await MusicService.pauseMusic();
                        } else {
                          await MusicService.resumeMusic();
                        }
                      },
                      icon: Icon(
                        isPlaying
                            ? Icons.pause
                            : Icons.play_arrow,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                StreamBuilder<Duration>(
                  stream: MusicService.player.onPositionChanged,
                  builder: (context, positionSnapshot) {
                    return StreamBuilder<Duration>(
                      stream: MusicService.player.onDurationChanged,
                      builder: (context, durationSnapshot) {
                        final position =
                            positionSnapshot.data ?? Duration.zero;
                        final duration =
                            durationSnapshot.data ?? Duration.zero;

                        final progress = duration.inMilliseconds > 0
                            ? (position.inMilliseconds /
                                    duration.inMilliseconds)
                                .clamp(0.0, 1.0)
                            : 0.0;

                        return ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 2,
                            backgroundColor: Colors.grey.shade700,
                            valueColor:
                                const AlwaysStoppedAnimation(
                              Colors.white,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
