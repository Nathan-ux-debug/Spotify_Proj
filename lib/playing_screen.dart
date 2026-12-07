
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'services/music_service.dart';

class PlayingScreen extends StatefulWidget {
  const PlayingScreen({super.key});

  @override
  State<PlayingScreen> createState() => _PlayingScreenState();
}

class _PlayingScreenState extends State<PlayingScreen> {
  late AudioPlayer _player;

  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration>? _durationSubscription;
  StreamSubscription<PlayerState>? _stateSubscription;

  bool isPlaying = false;
  bool isFavorite = true;

  int currentIndex = 0;

  Duration position = Duration.zero;
  Duration duration = Duration.zero;

  final List<Map<String, String>> songs = [
    {
      'title': "The Man Who Can't Be Moved",
      'artist': 'Joshua Tamayo',
      'file': 'Song1.mp3',
      'image': 'joshua.jpg',
    },
  ];

  Map<String, String> get currentSong => songs[currentIndex];

  @override
  void initState() {
    super.initState();

    // USE THE SHARED AUDIO PLAYER
    _player = MusicService.player;

    // GET CURRENT PLAYER STATE
    isPlaying = _player.state == PlayerState.playing;

    loadCurrentPosition();

    // LISTEN TO MUSIC PROGRESS
    _positionSubscription =
        _player.onPositionChanged.listen((newPosition) {
      if (!mounted) return;

      setState(() {
        position = newPosition;
      });
    });

    // LISTEN TO SONG DURATION
    _durationSubscription =
        _player.onDurationChanged.listen((newDuration) {
      if (!mounted) return;

      setState(() {
        duration = newDuration;
      });
    });

    // LISTEN TO PLAY / PAUSE
    _stateSubscription =
        _player.onPlayerStateChanged.listen((state) {
      if (!mounted) return;

      setState(() {
        isPlaying = state == PlayerState.playing;

        if (state == PlayerState.completed) {
          position = Duration.zero;
        }
      });
    });
  }

  // RESTORE CURRENT SONG POSITION
  Future<void> loadCurrentPosition() async {
    final currentPosition = await _player.getCurrentPosition();
    final currentDuration = await _player.getDuration();

    if (!mounted) return;

    setState(() {
      position = currentPosition ?? Duration.zero;
      duration = currentDuration ?? Duration.zero;
    });
  }

  // PLAY SELECTED SONG
  Future<void> playSong(int index) async {
    if (index < 0 || index >= songs.length) return;

    setState(() {
      currentIndex = index;
      position = Duration.zero;
      duration = Duration.zero;
    });

    MusicService.currentTitle = currentSong['title']!;
    MusicService.currentArtist = currentSong['artist']!;
    MusicService.currentImage = currentSong['image']!;

    await _player.stop();

    await _player.play(
      AssetSource('music/${currentSong['file']}'),
    );
  }

  // PLAY / PAUSE
  Future<void> togglePlayPause() async {
    if (isPlaying) {
      await MusicService.pauseMusic();
    } else {
      if (duration == Duration.zero) {
        await playSong(currentIndex);
      } else {
        await MusicService.resumeMusic();
      }
    }
  }

  // NEXT SONG
  Future<void> nextSong() async {
    int nextIndex = (currentIndex + 1) % songs.length;
    await playSong(nextIndex);
  }

  // PREVIOUS SONG
  Future<void> previousSong() async {
    int previousIndex =
        (currentIndex - 1 + songs.length) % songs.length;

    await playSong(previousIndex);
  }

  // FORMAT TIME
  String formatDuration(Duration value) {
    String minutes =
        value.inMinutes.remainder(60).toString();

    String seconds =
        value.inSeconds.remainder(60).toString().padLeft(2, '0');

    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _stateSubscription?.cancel();

    // IMPORTANT:
    // DO NOT DISPOSE THE SHARED AUDIO PLAYER.
    // Music must continue when returning to Home.

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),

      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),

        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(
            Icons.keyboard_arrow_down,
            color: Colors.white,
          ),
        ),

        title: const Column(
          children: [
            Text(
              "PLAYING FROM PLAYLIST",
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey,
              ),
            ),
            Text(
              "Daily Mix",
              style: TextStyle(
                fontSize: 14,
                color: Colors.white,
              ),
            ),
          ],
        ),

        centerTitle: true,
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            children: [
              const SizedBox(height: 15),

              // ALBUM IMAGE
              Image.asset(
                'assets/images/${currentSong['image']}',
                height: 250,
                width: 250,
                fit: BoxFit.cover,
              ),

              const SizedBox(height: 25),

              // SONG DETAILS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentSong['title']!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Text(
                          currentSong['artist']!,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                    onPressed: () {
                      setState(() {
                        isFavorite = !isFavorite;
                      });
                    },
                    icon: Icon(
                      isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: isFavorite
                          ? Colors.green
                          : Colors.white,
                      size: 30,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // SONG PROGRESS
              Column(
                children: [
                  Slider(
                    value: position.inMilliseconds
                        .toDouble()
                        .clamp(
                          0.0,
                          duration.inMilliseconds > 0
                              ? duration.inMilliseconds.toDouble()
                              : 1.0,
                        ),

                    min: 0,

                    max: duration.inMilliseconds > 0
                        ? duration.inMilliseconds.toDouble()
                        : 1.0,

                    activeColor: Colors.green,
                    inactiveColor: Colors.grey,

                    onChanged: (value) {
                      setState(() {
                        position = Duration(
                          milliseconds: value.toInt(),
                        );
                      });
                    },

                    onChangeEnd: (value) {
                      _player.seek(
                        Duration(
                          milliseconds: value.toInt(),
                        ),
                      );
                    },
                  ),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        formatDuration(position),
                        style: const TextStyle(
                          color: Colors.grey,
                        ),
                      ),

                      Text(
                        formatDuration(duration),
                        style: const TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // MUSIC CONTROLS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(
                    Icons.shuffle,
                    color: Colors.green,
                  ),

                  IconButton(
                    onPressed: previousSong,
                    icon: const Icon(
                      Icons.skip_previous,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),

                  IconButton(
                    iconSize: 65,
                    color: Colors.white,
                    onPressed: togglePlayPause,
                    icon: Icon(
                      isPlaying
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_filled,
                    ),
                  ),

                  IconButton(
                    onPressed: nextSong,
                    icon: const Icon(
                      Icons.skip_next,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),

                  const Icon(
                    Icons.repeat,
                    color: Colors.green,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // BOTTOM OPTIONS
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    Icons.devices,
                    color: Colors.grey,
                  ),

                  Row(
                    children: [
                      Icon(
                        Icons.share,
                        color: Colors.grey,
                      ),
                      SizedBox(width: 20),
                      Icon(
                        Icons.queue_music,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
