import 'package:flutter/material.dart';

import 'playing_screen.dart';
import 'profile.dart';
import 'services/music_service.dart';
import 'shared/bottom_bar.dart';
import 'shared/constants.dart';
import 'shared/profile_avatar.dart';

const Color _spotifyBg = Color(0xFF121212);
const Color _spotifySurface = Color(0xFF282828);
const Color _spotifyGreen = Color(0xFF1DB954);
const Color _spotifyBrightGreen = Color(0xFF1ED760);

enum LibraryFilter { playlists, artists, albums, downloaded }

enum LibrarySort {
  recentlyPlayed('Recently played'),
  recentlyAdded('Recently added'),
  alphabetical('Alphabetical'),
  creator('Creator');

  final String label;
  const LibrarySort(this.label);
}

enum LibraryItemType { playlist, album, artist }

class LibraryTrack {
  final String id;
  final String title;
  final String artist;
  final String duration;
  final Color color;
  final String? imageAsset;
  final bool playAssetAudio;

  const LibraryTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.duration,
    required this.color,
    this.imageAsset,
    this.playAssetAudio = false,
  });
}

class LibraryItem {
  final String id;
  final String title;
  final String creator;
  final LibraryItemType type;
  final Color color;
  final IconData icon;
  final String? imageAsset;
  final bool isLikedSongs;
  final bool isUserCreated;
  final int recentOrder;
  final int addedOrder;
  bool isPinned;
  bool isDownloaded;
  bool isFollowing;
  final List<LibraryTrack> tracks;

  LibraryItem({
    required this.id,
    required this.title,
    required this.creator,
    required this.type,
    required this.color,
    required this.icon,
    this.imageAsset,
    this.isLikedSongs = false,
    this.isUserCreated = false,
    required this.recentOrder,
    required this.addedOrder,
    this.isPinned = false,
    this.isDownloaded = false,
    this.isFollowing = true,
    List<LibraryTrack>? tracks,
  }) : tracks = tracks ?? <LibraryTrack>[];

  String subtitle(int likedCount, {String? activeUserName}) {
    final displayCreator =
        (isLikedSongs || isUserCreated) && activeUserName != null
            ? activeUserName
            : creator;
    switch (type) {
      case LibraryItemType.playlist:
        final count = isLikedSongs ? likedCount : tracks.length;
        final suffix = count == 1 ? 'song' : 'songs';
        return 'Playlist • $displayCreator • $count $suffix';
      case LibraryItemType.album:
        return 'Album • $creator';
      case LibraryItemType.artist:
        return 'Artist';
    }
  }
}

const List<LibraryTrack> _catalogTracks = [
  LibraryTrack(
    id: 'track_1',
    title: "The Man Who Can't Be Moved",
    artist: 'Joshua Tamayo',
    duration: '4:01',
    color: Color(0xFF315545),
    imageAsset: 'assets/images/joshua.jpg',
    playAssetAudio: true,
  ),
  LibraryTrack(
    id: 'track_2',
    title: 'First Class',
    artist: 'Jack Harlow',
    duration: '2:53',
    color: Color(0xFF514475),
  ),
  LibraryTrack(
    id: 'track_3',
    title: "Day 'N' Nite",
    artist: 'Kid Cudi',
    duration: '3:41',
    color: Color(0xFF385B43),
  ),
  LibraryTrack(
    id: 'track_4',
    title: 'KYRIE',
    artist: 'KTDF Choir',
    duration: '3:28',
    color: Color(0xFF806F27),
  ),
  LibraryTrack(
    id: 'track_5',
    title: "God's Plan",
    artist: 'Drake',
    duration: '3:18',
    color: Color(0xFF34536B),
  ),
  LibraryTrack(
    id: 'track_6',
    title: 'Pursuit of Happiness',
    artist: 'Kid Cudi',
    duration: '4:55',
    color: Color(0xFF425B4A),
  ),
  LibraryTrack(
    id: 'track_7',
    title: 'Lovin On Me',
    artist: 'Jack Harlow',
    duration: '2:18',
    color: Color(0xFF6B4C7A),
  ),
  LibraryTrack(
    id: 'track_8',
    title: 'Passionfruit',
    artist: 'Drake',
    duration: '4:58',
    color: Color(0xFF754F42),
  ),
];

class LibraryController extends ChangeNotifier {
  LibraryController._() {
    _seedInitialData();
  }

  static final LibraryController instance = LibraryController._();

  late List<LibraryItem> _items;
  late Set<String> _likedTrackIds;
  LibraryFilter? _activeFilter;
  LibrarySort _sortBy = LibrarySort.recentlyPlayed;
  bool _isGridView = false;
  int _nextId = 100;

  void _seedInitialData() {
    _likedTrackIds = {'track_1', 'track_2', 'track_3', 'track_5'};
    _activeFilter = null;
    _sortBy = LibrarySort.recentlyPlayed;
    _isGridView = false;
    _nextId = 100;

    _items = [
      LibraryItem(
        id: 'liked_songs',
        title: 'Liked Songs',
        creator: 'Nonoy',
        type: LibraryItemType.playlist,
        color: const Color(0xFF514475),
        icon: Icons.favorite,
        isLikedSongs: true,
        isPinned: true,
        isDownloaded: true,
        recentOrder: 0,
        addedOrder: 0,
      ),
      LibraryItem(
        id: 'daily_mix_1',
        title: 'Daily Mix 1',
        creator: 'Made for you',
        type: LibraryItemType.playlist,
        color: const Color(0xFF385B43),
        icon: Icons.music_note,
        isDownloaded: true,
        recentOrder: 1,
        addedOrder: 3,
        tracks: [_catalogTracks[0], _catalogTracks[2], _catalogTracks[5]],
      ),
      LibraryItem(
        id: 'chill_hits',
        title: 'Chill Hits',
        creator: 'Spotify',
        type: LibraryItemType.playlist,
        color: const Color(0xFF754F42),
        icon: Icons.sunny,
        recentOrder: 2,
        addedOrder: 4,
        tracks: [_catalogTracks[7], _catalogTracks[2], _catalogTracks[0]],
      ),
      LibraryItem(
        id: 'discover_weekly',
        title: 'Discover Weekly',
        creator: 'Made for you',
        type: LibraryItemType.playlist,
        color: const Color(0xFF253F59),
        icon: Icons.headphones,
        recentOrder: 3,
        addedOrder: 5,
        tracks: [_catalogTracks[1], _catalogTracks[4], _catalogTracks[6]],
      ),
      LibraryItem(
        id: 'my_favorites',
        title: 'My Favorites',
        creator: 'Nonoy',
        type: LibraryItemType.playlist,
        color: const Color(0xFF385B43),
        icon: Icons.music_note,
        isUserCreated: true,
        recentOrder: 4,
        addedOrder: 1,
        tracks: [_catalogTracks[0], _catalogTracks[1], _catalogTracks[3]],
      ),
      LibraryItem(
        id: 'late_night_vibes',
        title: 'Late Night Vibes',
        creator: 'Nonoy',
        type: LibraryItemType.playlist,
        color: const Color(0xFF76523F),
        icon: Icons.nightlight_round,
        isUserCreated: true,
        recentOrder: 5,
        addedOrder: 2,
        tracks: [_catalogTracks[2], _catalogTracks[5], _catalogTracks[7]],
      ),
      LibraryItem(
        id: 'album_man_on_the_moon',
        title: 'Man on the Moon',
        creator: 'Kid Cudi',
        type: LibraryItemType.album,
        color: const Color(0xFF34536B),
        icon: Icons.album,
        isDownloaded: true,
        recentOrder: 6,
        addedOrder: 6,
        tracks: [_catalogTracks[2], _catalogTracks[5]],
      ),
      LibraryItem(
        id: 'album_come_home',
        title: 'Come Home the Kids Miss You',
        creator: 'Jack Harlow',
        type: LibraryItemType.album,
        color: const Color(0xFF5D4157),
        icon: Icons.album,
        recentOrder: 7,
        addedOrder: 7,
        tracks: [_catalogTracks[1], _catalogTracks[6]],
      ),
      LibraryItem(
        id: 'artist_jack_harlow',
        title: 'Jack Harlow',
        creator: 'Jack Harlow',
        type: LibraryItemType.artist,
        color: const Color(0xFF514475),
        icon: Icons.person,
        recentOrder: 8,
        addedOrder: 8,
        tracks: [_catalogTracks[1], _catalogTracks[6]],
      ),
      LibraryItem(
        id: 'artist_kid_cudi',
        title: 'Kid Cudi',
        creator: 'Kid Cudi',
        type: LibraryItemType.artist,
        color: const Color(0xFF385B43),
        icon: Icons.person,
        recentOrder: 9,
        addedOrder: 9,
        tracks: [_catalogTracks[2], _catalogTracks[5]],
      ),
      LibraryItem(
        id: 'artist_joshua_tamayo',
        title: 'Joshua Tamayo',
        creator: 'Joshua Tamayo',
        type: LibraryItemType.artist,
        color: const Color(0xFF76523F),
        icon: Icons.person,
        imageAsset: 'assets/images/joshua.jpg',
        recentOrder: 10,
        addedOrder: 10,
        tracks: [_catalogTracks[0]],
      ),
      LibraryItem(
        id: 'artist_drake',
        title: 'Drake',
        creator: 'Drake',
        type: LibraryItemType.artist,
        color: const Color(0xFF34536B),
        icon: Icons.person,
        recentOrder: 11,
        addedOrder: 11,
        tracks: [_catalogTracks[4], _catalogTracks[7]],
      ),
    ];
  }

  void reset() {
    _seedInitialData();
    notifyListeners();
  }

  LibraryFilter? get activeFilter => _activeFilter;
  LibrarySort get sortBy => _sortBy;
  bool get isGridView => _isGridView;
  List<LibraryTrack> get catalogTracks => _catalogTracks;

  List<LibraryTrack> get likedTracks => _catalogTracks
      .where((track) => _likedTrackIds.contains(track.id))
      .toList();

  int get likedCount => _likedTrackIds.length;

  bool isTrackLiked(String trackId) => _likedTrackIds.contains(trackId);

  void toggleTrackLike(String trackId) {
    if (_likedTrackIds.contains(trackId)) {
      _likedTrackIds.remove(trackId);
    } else {
      _likedTrackIds.add(trackId);
    }
    notifyListeners();
  }

  void setFilter(LibraryFilter? filter) {
    _activeFilter = _activeFilter == filter ? null : filter;
    notifyListeners();
  }

  void clearFilter() {
    _activeFilter = null;
    notifyListeners();
  }

  void setSort(LibrarySort sort) {
    _sortBy = sort;
    notifyListeners();
  }

  void toggleGridView() {
    _isGridView = !_isGridView;
    notifyListeners();
  }

  List<LibraryItem> get quickAccessItems {
    return _items
        .where((item) => item.type == LibraryItemType.playlist)
        .take(4)
        .toList();
  }

  List<LibraryItem> get recentArtists {
    return _items
        .where(
          (item) => item.type == LibraryItemType.artist && item.isFollowing,
        )
        .toList();
  }

  List<LibraryItem> getFilteredItems(String query) {
    final normalized = query.trim().toLowerCase();
    final filtered = _items.where((item) {
      if (item.type == LibraryItemType.artist && !item.isFollowing) {
        return false;
      }
      switch (_activeFilter) {
        case LibraryFilter.playlists:
          if (item.type != LibraryItemType.playlist) return false;
        case LibraryFilter.artists:
          if (item.type != LibraryItemType.artist) return false;
        case LibraryFilter.albums:
          if (item.type != LibraryItemType.album) return false;
        case LibraryFilter.downloaded:
          if (!item.isDownloaded) return false;
        case null:
          break;
      }
      if (normalized.isNotEmpty) {
        return item.title.toLowerCase().contains(normalized) ||
            item.creator.toLowerCase().contains(normalized);
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      switch (_sortBy) {
        case LibrarySort.recentlyPlayed:
          return a.recentOrder.compareTo(b.recentOrder);
        case LibrarySort.recentlyAdded:
          return b.addedOrder.compareTo(a.addedOrder);
        case LibrarySort.alphabetical:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case LibrarySort.creator:
          return a.creator.toLowerCase().compareTo(b.creator.toLowerCase());
      }
    });

    return filtered;
  }

  LibraryItem createPlaylist({
    required String title,
    required Color color,
    IconData icon = Icons.queue_music,
  }) {
    _nextId++;
    final newItem = LibraryItem(
      id: 'playlist_$_nextId',
      title: title.trim(),
      creator: 'Nonoy',
      type: LibraryItemType.playlist,
      color: color,
      icon: icon,
      isUserCreated: true,
      recentOrder: -_nextId,
      addedOrder: _nextId,
      tracks: [_catalogTracks[0]],
    );
    _items.insert(1, newItem);
    notifyListeners();
    return newItem;
  }

  void togglePinned(String id) {
    final item = _findById(id);
    if (item == null) return;
    item.isPinned = !item.isPinned;
    notifyListeners();
  }

  void toggleDownloaded(String id) {
    final item = _findById(id);
    if (item == null) return;
    item.isDownloaded = !item.isDownloaded;
    notifyListeners();
  }

  void toggleFollowArtist(String id) {
    final item = _findById(id);
    if (item == null || item.type != LibraryItemType.artist) return;
    item.isFollowing = !item.isFollowing;
    notifyListeners();
  }

  void renamePlaylist(String id, String newName) {
    final item = _findById(id);
    final trimmed = newName.trim();
    if (item == null || !item.isUserCreated || trimmed.isEmpty) return;
    _items[_items.indexOf(item)] = LibraryItem(
      id: item.id,
      title: trimmed,
      creator: item.creator,
      type: item.type,
      color: item.color,
      icon: item.icon,
      imageAsset: item.imageAsset,
      isLikedSongs: item.isLikedSongs,
      isUserCreated: item.isUserCreated,
      recentOrder: item.recentOrder,
      addedOrder: item.addedOrder,
      isPinned: item.isPinned,
      isDownloaded: item.isDownloaded,
      isFollowing: item.isFollowing,
      tracks: item.tracks,
    );
    notifyListeners();
  }

  void deletePlaylist(String id) {
    _items.removeWhere((item) => item.id == id && item.isUserCreated);
    notifyListeners();
  }

  void addTrackToPlaylist(String playlistId, LibraryTrack track) {
    final item = _findById(playlistId);
    if (item == null || item.isLikedSongs) return;
    if (!item.tracks.any((t) => t.id == track.id)) {
      item.tracks.add(track);
      notifyListeners();
    }
  }

  void removeTrackFromPlaylist(String playlistId, String trackId) {
    final item = _findById(playlistId);
    if (item == null || item.isLikedSongs) return;
    item.tracks.removeWhere((t) => t.id == trackId);
    notifyListeners();
  }

  List<LibraryTrack> tracksFor(LibraryItem item) {
    if (item.isLikedSongs) return likedTracks;
    return item.tracks;
  }

  LibraryItem? _findById(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const LibraryPage(),
    );
  }
}

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final LibraryController _controller = LibraryController.instance;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    if (Scaffold.maybeOf(context) == null) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        _searchQuery = '';
      }
    });
  }

  Future<void> _showCreateMenu() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: _spotifySurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF3A3A3A),
                    child: Icon(Icons.music_note, color: Colors.white),
                  ),
                  title: const Text(
                    'Playlist',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: const Text(
                    'Build a playlist with songs, or episodes',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openCreatePlaylistDialog();
                  },
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF3A3A3A),
                    child: Icon(Icons.auto_awesome, color: _spotifyGreen),
                  ),
                  title: const Text(
                    'Blend',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: const Text(
                    'Combine tastes in a shared playlist with friends',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    final created = _controller.createPlaylist(
                      title: 'Blend Mix',
                      color: const Color(0xFF6A2F8F),
                      icon: Icons.auto_awesome,
                    );
                    if (mounted) {
                      _showMessage('Created "${created.title}"');
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openCreatePlaylistDialog() async {
    final created = await showDialog<LibraryItem>(
      context: context,
      builder: (_) => _CreatePlaylistDialog(controller: _controller),
    );
    if (created == null || !mounted) return;
    _showMessage('Playlist "${created.title}" added to library');
  }

  Future<void> _showSortSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: _spotifySurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Sort by',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                ...LibrarySort.values.map((sort) {
                  final selected = _controller.sortBy == sort;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      sort.label,
                      style: TextStyle(
                        color: selected ? _spotifyGreen : Colors.white,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    trailing: selected
                        ? const Icon(Icons.check, color: _spotifyGreen)
                        : null,
                    onTap: () {
                      _controller.setSort(sort);
                      Navigator.pop(sheetContext);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showItemOptions(LibraryItem item) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: _spotifySurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: _ItemArtwork(item: item, size: 46),
                title: Text(
                  item.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  item.subtitle(
                    _controller.likedCount,
                    activeUserName: profileDetailsNotifier.value.name,
                  ),
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
              const Divider(color: Colors.white12, height: 1),
              ListTile(
                leading: Icon(
                  item.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                  color: item.isPinned ? _spotifyGreen : Colors.white,
                ),
                title: Text(
                  item.isPinned ? 'Unpin from library' : 'Pin to library',
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () {
                  _controller.togglePinned(item.id);
                  Navigator.pop(sheetContext);
                },
              ),
              if (item.type != LibraryItemType.artist)
                ListTile(
                  leading: Icon(
                    item.isDownloaded
                        ? Icons.arrow_circle_down
                        : Icons.arrow_circle_down_outlined,
                    color: item.isDownloaded ? _spotifyGreen : Colors.white,
                  ),
                  title: Text(
                    item.isDownloaded ? 'Remove download' : 'Download',
                    style: const TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    _controller.toggleDownloaded(item.id);
                    Navigator.pop(sheetContext);
                    _showMessage(
                      item.isDownloaded
                          ? 'Downloaded "${item.title}"'
                          : 'Removed "${item.title}" from downloads',
                    );
                  },
                ),
              if (item.isUserCreated) ...[
                ListTile(
                  leading: const Icon(Icons.edit_outlined, color: Colors.white),
                  title: const Text(
                    'Rename playlist',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _renamePlaylistDialog(item);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                  title: const Text(
                    'Delete playlist',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _confirmDeletePlaylist(item);
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _renamePlaylistDialog(LibraryItem item) async {
    final controller = TextEditingController(text: item.title);
    final updated = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _spotifySurface,
        title: const Text(
          'Rename playlist',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Playlist name',
            hintStyle: TextStyle(color: Colors.white54),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: _spotifyGreen),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _spotifyGreen),
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Save', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updated != null && updated.trim().isNotEmpty && mounted) {
      _controller.renamePlaylist(item.id, updated);
    }
  }

  Future<void> _confirmDeletePlaylist(LibraryItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _spotifySurface,
        title: const Text(
          'Delete playlist?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Are you sure you want to delete "${item.title}"?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      _controller.deletePlaylist(item.id);
      _showMessage('Deleted "${item.title}"');
    }
  }

  void _openItemDetail(LibraryItem item) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => _LibraryDetailPage(
          itemId: item.id,
          controller: _controller,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _spotifyBg,
      child: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([_controller, profileDetailsNotifier]),
          builder: (context, _) {
            final activeUserName = profileDetailsNotifier.value.name;
            final items = _controller.getFilteredItems(_searchQuery);
            final showQuickAccess =
                _controller.activeFilter == null && _searchQuery.trim().isEmpty;
            final showArtistsRow = (_controller.activeFilter == null ||
                    _controller.activeFilter == LibraryFilter.artists) &&
                _searchQuery.trim().isEmpty &&
                _controller.recentArtists.isNotEmpty;

            return Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    kPagePadding,
                    16,
                    kPagePadding,
                    10,
                  ),
                  child: _isSearching
                      ? _LibrarySearchBar(
                          controller: _searchController,
                          query: _searchQuery,
                          onChanged: (v) => setState(() => _searchQuery = v),
                          onClear: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          onClose: _toggleSearch,
                        )
                      : Row(
                          children: [
                            const ProfileAvatar(),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Text(
                                'Your Library',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: _toggleSearch,
                              tooltip: 'Search library',
                              icon: const Icon(
                                Icons.search,
                                color: Colors.white,
                                size: 27,
                              ),
                            ),
                            IconButton(
                              onPressed: _showCreateMenu,
                              tooltip: 'Create playlist',
                              icon: const Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ],
                        ),
                ),

                // Filter chips (Spotify style)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: kPagePadding),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        if (_controller.activeFilter != null) ...[
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ActionChip(
                              onPressed: _controller.clearFilter,
                              tooltip: 'Clear filter',
                              backgroundColor: _spotifySurface,
                              side: BorderSide.none,
                              shape: const CircleBorder(),
                              padding: EdgeInsets.zero,
                              label: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                        _filterChip('Playlists', LibraryFilter.playlists),
                        const SizedBox(width: 8),
                        _filterChip('Artists', LibraryFilter.artists),
                        const SizedBox(width: 8),
                        _filterChip('Albums', LibraryFilter.albums),
                        const SizedBox(width: 8),
                        _filterChip('Downloaded', LibraryFilter.downloaded),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: kPagePadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Sorting + Grid/List toggle bar
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: _showSortSheet,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                    horizontal: 2,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.swap_vert,
                                        color: Colors.white,
                                        size: 19,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        _controller.sortBy.label,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      const Icon(
                                        Icons.keyboard_arrow_down,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                onPressed: _controller.toggleGridView,
                                tooltip: _controller.isGridView
                                    ? 'Switch to list view'
                                    : 'Switch to grid view',
                                visualDensity: VisualDensity.compact,
                                icon: Icon(
                                  _controller.isGridView
                                      ? Icons.view_list_rounded
                                      : Icons.grid_view_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Quick-access 2x2 Grid (Spotifive signature layout)
                        if (showQuickAccess && !_controller.isGridView) ...[
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _controller.quickAccessItems.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                              mainAxisExtent: 56,
                            ),
                            itemBuilder: (context, index) {
                              final item = _controller.quickAccessItems[index];
                              return Material(
                                color: const Color(0xFF292929),
                                borderRadius: BorderRadius.circular(6),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () => _openItemDetail(item),
                                  child: Row(
                                    children: [
                                      _ItemArtwork(item: item, size: 56),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          item.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                        ],

                        // Section heading
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            _sectionHeading(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),

                        if (items.isEmpty)
                          _EmptyLibraryState(
                            query: _searchQuery,
                            filter: _controller.activeFilter,
                            onReset: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                              _controller.clearFilter();
                            },
                          )
                        else if (_controller.isGridView)
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: items.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 16,
                                childAspectRatio: 0.72,
                              ),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () => _openItemDetail(item),
                                onLongPress: () => _showItemOptions(item),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AspectRatio(
                                      aspectRatio: 1,
                                      child: _ItemArtwork(
                                        item: item,
                                        size: 160,
                                        isCircle:
                                            item.type == LibraryItemType.artist,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        if (item.isPinned)
                                          const Padding(
                                            padding: EdgeInsets.only(right: 4),
                                            child: Icon(
                                              Icons.push_pin,
                                              color: _spotifyGreen,
                                              size: 13,
                                            ),
                                          ),
                                        Expanded(
                                          child: Text(
                                            item.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.subtitle(
                                        _controller.likedCount,
                                        activeUserName: activeUserName,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () => _openItemDetail(item),
                                onLongPress: () => _showItemOptions(item),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 2),
                                  child: Row(
                                    children: [
                                      _ItemArtwork(
                                        item: item,
                                        size: 60,
                                        isCircle:
                                            item.type == LibraryItemType.artist,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                if (item.isPinned)
                                                  const Padding(
                                                    padding: EdgeInsets.only(
                                                      right: 5,
                                                    ),
                                                    child: Icon(
                                                      Icons.push_pin,
                                                      color: _spotifyGreen,
                                                      size: 13,
                                                    ),
                                                  ),
                                                if (item.isDownloaded)
                                                  const Padding(
                                                    padding: EdgeInsets.only(
                                                      right: 5,
                                                    ),
                                                    child: Icon(
                                                      Icons.arrow_circle_down,
                                                      color: _spotifyGreen,
                                                      size: 14,
                                                    ),
                                                  ),
                                                Expanded(
                                                  child: Text(
                                                    item.subtitle(
                                                      _controller.likedCount,
                                                      activeUserName:
                                                          activeUserName,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      color: Colors.grey,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () =>
                                            _showItemOptions(item),
                                        tooltip: 'Options for ${item.title}',
                                        icon: const Icon(
                                          Icons.more_vert,
                                          color: Colors.white54,
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),

                        // Recently played artists row (Spotifive signature section)
                        if (showArtistsRow) ...[
                          const Padding(
                            padding: EdgeInsets.only(top: 22, bottom: 14),
                            child: Text(
                              'Recently played artists',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 118,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _controller.recentArtists.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 16),
                              itemBuilder: (context, index) {
                                final artist = _controller.recentArtists[index];
                                return GestureDetector(
                                  onTap: () => _openItemDetail(artist),
                                  child: SizedBox(
                                    width: 88,
                                    child: Column(
                                      children: [
                                        _ItemArtwork(
                                          item: artist,
                                          size: 84,
                                          isCircle: true,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          artist.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _sectionHeading() {
    switch (_controller.activeFilter) {
      case LibraryFilter.playlists:
        return 'Your playlists';
      case LibraryFilter.artists:
        return 'Artists';
      case LibraryFilter.albums:
        return 'Albums';
      case LibraryFilter.downloaded:
        return 'Downloaded';
      case null:
        return 'Your library';
    }
  }

  Widget _filterChip(String label, LibraryFilter filter) {
    final selected = _controller.activeFilter == filter;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => _controller.setFilter(filter),
      selectedColor: _spotifyGreen,
      backgroundColor: _spotifySurface,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      labelStyle: TextStyle(
        color: selected ? Colors.black : Colors.white,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _LibrarySearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback onClose;

  const _LibrarySearchBar({
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: _spotifySurface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onClose,
            tooltip: 'Close library search',
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              autofocus: true,
              onChanged: onChanged,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              cursorColor: _spotifyGreen,
              decoration: const InputDecoration(
                hintText: 'Search in Your Library',
                hintStyle: TextStyle(color: Colors.white54, fontSize: 14),
                border: InputBorder.none,
                isCollapsed: true,
              ),
            ),
          ),
          if (query.isNotEmpty)
            IconButton(
              onPressed: onClear,
              tooltip: 'Clear library search',
              icon: const Icon(Icons.close, color: Colors.white70, size: 20),
            ),
        ],
      ),
    );
  }
}

class _ItemArtwork extends StatelessWidget {
  final LibraryItem item;
  final double size;
  final bool isCircle;

  const _ItemArtwork({
    required this.item,
    required this.size,
    this.isCircle = false,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius =
        isCircle ? BorderRadius.circular(size) : BorderRadius.circular(6);
    final child = item.imageAsset != null
        ? Image.asset(
            item.imageAsset!,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _fallbackBox(),
          )
        : _fallbackBox();

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(width: size, height: size, child: child),
    );
  }

  Widget _fallbackBox() {
    return Container(
      decoration: BoxDecoration(
        gradient: item.isLikedSongs
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF450AF5), Color(0xFFC4EFD9)],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [item.color, item.color.withValues(alpha: 0.65)],
              ),
      ),
      child: Center(
        child: Icon(
          item.icon,
          color: Colors.white,
          size: size * 0.44,
        ),
      ),
    );
  }
}

class _EmptyLibraryState extends StatelessWidget {
  final String query;
  final LibraryFilter? filter;
  final VoidCallback onReset;

  const _EmptyLibraryState({
    required this.query,
    required this.filter,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final message = query.trim().isNotEmpty
        ? 'No results for "$query"'
        : filter == LibraryFilter.downloaded
            ? 'No downloaded items yet'
            : 'Nothing here yet';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.library_music, color: Colors.white38, size: 48),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Try another filter or create a new playlist.',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onReset,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white38),
                shape: const StadiumBorder(),
              ),
              child: const Text('Show all'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreatePlaylistDialog extends StatefulWidget {
  final LibraryController controller;

  const _CreatePlaylistDialog({required this.controller});

  @override
  State<_CreatePlaylistDialog> createState() => _CreatePlaylistDialogState();
}

class _CreatePlaylistDialogState extends State<_CreatePlaylistDialog> {
  final TextEditingController _nameController = TextEditingController();
  Color _selectedColor = const Color(0xFF1DB954);

  static const List<Color> _palette = [
    Color(0xFF1DB954),
    Color(0xFF514475),
    Color(0xFF385B43),
    Color(0xFF754F42),
    Color(0xFF253F59),
    Color(0xFF8C1E32),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canCreate = _nameController.text.trim().isNotEmpty;

    return AlertDialog(
      backgroundColor: _spotifySurface,
      title: const Text(
        'Give your playlist a name',
        style: TextStyle(color: Colors.white, fontSize: 18),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: const InputDecoration(
                hintText: 'My Playlist #1',
                hintStyle: TextStyle(color: Colors.white38),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white38),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: _spotifyGreen),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Cover color',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: _palette.map((color) {
                final selected = color == _selectedColor;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = color),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? Colors.white : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _spotifyBrightGreen,
            disabledBackgroundColor: Colors.white24,
          ),
          onPressed: canCreate
              ? () {
                  final created = widget.controller.createPlaylist(
                    title: _nameController.text,
                    color: _selectedColor,
                  );
                  Navigator.pop(context, created);
                }
              : null,
          child: const Text(
            'Create',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _LibraryDetailPage extends StatefulWidget {
  final String itemId;
  final LibraryController controller;

  const _LibraryDetailPage({
    required this.itemId,
    required this.controller,
  });

  @override
  State<_LibraryDetailPage> createState() => _LibraryDetailPageState();
}

class _LibraryDetailPageState extends State<_LibraryDetailPage> {
  bool _shuffleEnabled = false;

  Future<void> _playTrack(LibraryTrack track) async {
    if (track.playAssetAudio) {
      MusicService.currentTitle = track.title;
      MusicService.currentArtist = track.artist;
      MusicService.currentImage = 'joshua.jpg';
      try {
        await MusicService.playMusic();
      } catch (_) {
        // Ignore platform audio errors in headless/test environments.
      }
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => const PlayingScreen()),
      );
      return;
    }

    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          '"${track.title}" by ${track.artist} — demo audio only available for "The Man Who Can\'t Be Moved"',
        ),
      ),
    );
  }

  Future<void> _showAddSongSheet(LibraryItem item) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: _spotifySurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Text(
                  'Add to playlist',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ...widget.controller.catalogTracks.map((track) {
                final alreadyIn = item.tracks.any((t) => t.id == track.id);
                return ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: track.color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(Icons.music_note, color: Colors.white),
                  ),
                  title: Text(
                    track.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    track.artist,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  trailing: IconButton(
                    icon: Icon(
                      alreadyIn ? Icons.check_circle : Icons.add_circle_outline,
                      color: alreadyIn ? _spotifyGreen : Colors.white70,
                    ),
                    onPressed: () {
                      if (!alreadyIn) {
                        widget.controller.addTrackToPlaylist(item.id, track);
                      }
                      Navigator.pop(sheetContext);
                    },
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.controller, profileDetailsNotifier]),
      builder: (context, _) {
        final item = widget.controller._findById(widget.itemId);
        if (item == null) {
          return Scaffold(
            backgroundColor: _spotifyBg,
            appBar: AppBar(
              backgroundColor: _spotifyBg,
              iconTheme: const IconThemeData(color: Colors.white),
            ),
            body: const Center(
              child: Text(
                'Item removed from library',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          );
        }

        final tracks = widget.controller.tracksFor(item);

        return Scaffold(
          backgroundColor: _spotifyBg,
          bottomNavigationBar: const BottomBar(),
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                backgroundColor: _spotifyBg,
                iconTheme: const IconThemeData(color: Colors.white),
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.only(left: 52, bottom: 16),
                  title: Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          item.color,
                          item.color.withValues(alpha: 0.4),
                          _spotifyBg,
                        ],
                      ),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: _ItemArtwork(
                          item: item,
                          size: 144,
                          isCircle: item.type == LibraryItemType.artist,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    kPagePadding,
                    8,
                    kPagePadding,
                    16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.subtitle(
                          widget.controller.likedCount,
                          activeUserName: profileDetailsNotifier.value.name,
                        ),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          if (item.type == LibraryItemType.artist)
                            OutlinedButton(
                              onPressed: () =>
                                  widget.controller.toggleFollowArtist(item.id),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: BorderSide(
                                  color: item.isFollowing
                                      ? _spotifyGreen
                                      : Colors.white54,
                                ),
                                shape: const StadiumBorder(),
                              ),
                              child: Text(
                                item.isFollowing ? 'Following' : 'Follow',
                                style: TextStyle(
                                  color: item.isFollowing
                                      ? _spotifyGreen
                                      : Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            )
                          else ...[
                            IconButton(
                              onPressed: () =>
                                  widget.controller.toggleDownloaded(item.id),
                              tooltip: item.isDownloaded
                                  ? 'Remove download'
                                  : 'Download',
                              icon: Icon(
                                item.isDownloaded
                                    ? Icons.arrow_circle_down
                                    : Icons.arrow_circle_down_outlined,
                                color: item.isDownloaded
                                    ? _spotifyGreen
                                    : Colors.white70,
                                size: 28,
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  widget.controller.togglePinned(item.id),
                              tooltip: item.isPinned ? 'Unpin' : 'Pin',
                              icon: Icon(
                                item.isPinned
                                    ? Icons.push_pin
                                    : Icons.push_pin_outlined,
                                color: item.isPinned
                                    ? _spotifyGreen
                                    : Colors.white70,
                                size: 24,
                              ),
                            ),
                            if (!item.isLikedSongs &&
                                item.type == LibraryItemType.playlist)
                              IconButton(
                                onPressed: () => _showAddSongSheet(item),
                                tooltip: 'Add songs',
                                icon: const Icon(
                                  Icons.add_circle_outline,
                                  color: Colors.white70,
                                  size: 26,
                                ),
                              ),
                          ],
                          const Spacer(),
                          IconButton(
                            onPressed: () => setState(
                              () => _shuffleEnabled = !_shuffleEnabled,
                            ),
                            tooltip: 'Shuffle',
                            icon: Icon(
                              Icons.shuffle,
                              color: _shuffleEnabled
                                  ? _spotifyGreen
                                  : Colors.white70,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: tracks.isNotEmpty
                                ? () {
                                    final preferred = tracks.firstWhere(
                                      (t) => t.playAssetAudio,
                                      orElse: () => tracks.first,
                                    );
                                    _playTrack(preferred);
                                  }
                                : null,
                            customBorder: const CircleBorder(),
                            child: Container(
                              width: 52,
                              height: 52,
                              decoration: const BoxDecoration(
                                color: _spotifyBrightGreen,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.play_arrow,
                                color: Colors.black,
                                size: 32,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (tracks.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        'No songs in this collection yet.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                )
              else
                SliverList.builder(
                  itemCount: tracks.length,
                  itemBuilder: (context, index) {
                    final track = tracks[index];
                    final isLiked = widget.controller.isTrackLiked(track.id);
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: kPagePadding,
                        vertical: 2,
                      ),
                      onTap: () => _playTrack(track),
                      leading: track.imageAsset != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Image.asset(
                                track.imageAsset!,
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: track.color,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(
                                Icons.music_note,
                                color: Colors.white,
                              ),
                            ),
                      title: Text(
                        track.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        '${track.artist} • ${track.duration}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () =>
                                widget.controller.toggleTrackLike(track.id),
                            tooltip:
                                isLiked ? 'Remove from Liked' : 'Save to Liked',
                            icon: Icon(
                              isLiked
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: isLiked ? _spotifyGreen : Colors.white54,
                              size: 20,
                            ),
                          ),
                          if (!item.isLikedSongs && item.isUserCreated)
                            IconButton(
                              onPressed: () => widget.controller
                                  .removeTrackFromPlaylist(item.id, track.id),
                              tooltip: 'Remove from playlist',
                              icon: const Icon(
                                Icons.remove_circle_outline,
                                color: Colors.white54,
                                size: 20,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        );
      },
    );
  }
}
