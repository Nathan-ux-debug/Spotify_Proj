import 'package:flutter/material.dart';

import 'shared/profile_avatar.dart';
import 'shared/constants.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  static const List<_Category> _topCategories = [
    _Category('Music', Color(0xFFDC148C), ['Pop', 'Hip-Hop', 'New releases']),
    _Category('Podcasts', Color(0xFF006450), [
      'Popular shows',
      'True crime',
      'Comedy',
    ]),
    _Category('Live Events', Color(0xFF8400E7), [
      'Concerts',
      'Festivals',
      'Nearby events',
    ]),
    _Category('K-Pop ON! (온)\nHub', Color(0xFF2D46B9), [
      'New releases',
      'Fan favorites',
      'K-Pop playlists',
    ]),
    _Category('Made For You', Color(0xFF8D67AB), [
      'Daily Mix',
      'Discover Weekly',
      'Release Radar',
    ]),
  ];

  static const List<_Category> _moreCategories = [
    _Category('Upcoming\nreleases', Color(0xFF0D6B4F), [
      'Coming soon',
      'New albums',
      'Release Radar',
    ]),
    _Category('New\nReleases', Color(0xFFB06A52), [
      'Fresh finds',
      'New albums',
      'New singles',
    ]),
    _Category('Happy\nChristmas', Color(0xFF8C1E32), [
      'Christmas hits',
      'Cozy holiday',
      'Classic Christmas',
    ]),
    _Category('Fitness', Color(0xFF777777), [
      'Workout',
      'Running',
      'Focus flow',
    ]),
    _Category('GLOW', Color(0xFF1E7BF5), ['R&B', 'Soul', 'Late night']),
    _Category('Pinoy Music', Color(0xFF2A8F6A), [
      'OPM hits',
      'Pinoy pop',
      'P-Pop',
    ]),
    _Category('Pop', Color(0xFF4F7F9F), [
      "Today's pop",
      'Pop classics',
      'Global hits',
    ]),
    _Category('EQUAL', Color(0xFF1E9E2F), [
      'Women in music',
      'EQUAL playlists',
      'New voices',
    ]),
  ];

  static const List<_CardItem> _playlists = [
    _CardItem('Videos\nFor You', Color(0xFF3A3F5C)),
    _CardItem('Warm Fuzzy\nFeeling', Color(0xFF5C6670)),
    _CardItem('90s Love\nSongs', Color(0xFF2B2B2B)),
  ];

  static const List<_CardItem> _episodes = [
    _CardItem('Supporting individual\nartist projects', Color(0xFF4A5568)),
    _CardItem(
      'ep 49: wala naman akong\nchoice kundi kayanin',
      Color(0xFF8A6A3A),
    ),
    _CardItem('Love: True\nJust Giving', Color(0xFF3F5F3A)),
  ];

  static const List<_SongItem> _songs = [
    _SongItem(
      'The Man Who Can\'t Be Moved',
      'Joshua Tamayo',
      Color(0xFF315545),
    ),
    _SongItem('First Class', 'Jack Harlow', Color(0xFF514475)),
    _SongItem('Day \'N\' Nite', 'Kid Cudi', Color(0xFF385B43)),
    _SongItem('KYRIE', 'KTDF Choir', Color(0xFF806F27)),
    _SongItem('God\'s Plan', 'Drake', Color(0xFF34536B)),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showQrCodeInfo() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF282828),
        title: const Text(
          'Scan QR codes',
          style: TextStyle(color: Colors.white),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.qr_code_scanner, color: Color(0xFF1ED760), size: 56),
            SizedBox(height: 16),
            Text(
              'QR code scanning will be available here. Camera access is not enabled yet.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF121212),
      child: SafeArea(
        child: Column(
          children: [
            // STICKY HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(
                kPagePadding,
                20,
                kPagePadding,
                16,
              ),
              child: Row(
                children: [
                  const ProfileAvatar(),
                  const SizedBox(width: 16),
                  Expanded(
                    child: const Text(
                      'Search',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _showQrCodeInfo,
                    tooltip: 'Scan QR code',
                    icon: const Icon(
                      Icons.photo_camera_outlined,
                      size: 30,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            // SCROLLING CONTENT
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search bar
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: kPagePadding,
                      ),
                      child: Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search,
                              size: 28,
                              color: Colors.black,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                onChanged: (value) {
                                  setState(() => _query = value);
                                },
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 15,
                                ),
                                cursorColor: const Color(0xFF1DB954),
                                decoration: const InputDecoration(
                                  hintText: 'What do you want to listen to?',
                                  hintStyle: TextStyle(
                                    color: Colors.black54,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  border: InputBorder.none,
                                  isCollapsed: true,
                                ),
                              ),
                            ),
                            if (_query.isNotEmpty)
                              IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.black54,
                                  size: 20,
                                ),
                                tooltip: 'Clear search',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    if (_query.trim().isEmpty) ...[
                      _CategoryGrid(items: _topCategories),

                      const _SectionTitle('Playlists you can watch'),
                      _HorizontalCards(items: _playlists),

                      const _SectionTitle('Explore episodes for you'),
                      _HorizontalCards(items: _episodes, isEpisode: true),

                      const SizedBox(height: 20),

                      _CategoryGrid(items: _moreCategories),
                    ] else
                      _SongSearchResults(query: _query, songs: _songs),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Data classes
// ---------------------------------------------------------------------------

class _Category {
  final String title;
  final Color color;
  final List<String> highlights;
  const _Category(this.title, this.color, this.highlights);
}

class _CardItem {
  final String title;
  final Color color;
  const _CardItem(this.title, this.color);
}

class _SongItem {
  final String title;
  final String artist;
  final Color color;

  const _SongItem(this.title, this.artist, this.color);
}

// ---------------------------------------------------------------------------
// Widgets
// ---------------------------------------------------------------------------

class _SongSearchResults extends StatelessWidget {
  final String query;
  final List<_SongItem> songs;

  const _SongSearchResults({required this.query, required this.songs});

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = query.trim().toLowerCase();
    final matches = songs.where((song) {
      return song.title.toLowerCase().contains(normalizedQuery) ||
          song.artist.toLowerCase().contains(normalizedQuery);
    }).toList();

    if (matches.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(kPagePadding, 32, kPagePadding, 16),
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.search, color: Colors.white54, size: 42),
              const SizedBox(height: 12),
              Text(
                'No results found for "$query"',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Try searching for a song or artist.',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Songs'),
        ...matches.map(
          (song) => ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: kPagePadding,
            ),
            leading: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: song.color,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(Icons.music_note, color: Colors.white),
            ),
            title: Text(
              song.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              song.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70),
            ),
            trailing: const Icon(Icons.more_vert, color: Colors.white70),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(kPagePadding, 16, kPagePadding, 12),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  final List<_Category> items;
  const _CategoryGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kPagePadding),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          mainAxisExtent: 90,
        ),
        itemBuilder: (context, i) => _CategoryTile(item: items[i]),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final _Category item;
  const _CategoryTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Material(
        color: item.color,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => _CategoryBrowsePage(category: item),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    item.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Positioned(
                  right: -12,
                  bottom: -8,
                  child: Transform.rotate(
                    angle: 0.436,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryBrowsePage extends StatelessWidget {
  final _Category category;

  const _CategoryBrowsePage({required this.category});

  @override
  Widget build(BuildContext context) {
    final title = category.title.replaceAll('\n', ' ');

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        title: const Text(
          'Browse',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 170,
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [category.color, const Color(0xFF282828)],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.bottomLeft,
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Explore $title',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: category.highlights.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 116,
              ),
              itemBuilder: (context, index) {
                final highlight = category.highlights[index];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF282828),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(Icons.graphic_eq, color: category.color, size: 26),
                      Text(
                        highlight,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HorizontalCards extends StatelessWidget {
  final List<_CardItem> items;
  final bool isEpisode;
  const _HorizontalCards({required this.items, this.isEpisode = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: kPagePadding),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final item = items[i];
          return Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => _RecommendationDetailsPage(
                      item: item,
                      isEpisode: isEpisode,
                    ),
                  ),
                );
              },
              child: Ink(
                width: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [item.color, Colors.black87],
                  ),
                ),
                padding: const EdgeInsets.all(12),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    item.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RecommendationDetailsPage extends StatelessWidget {
  final _CardItem item;
  final bool isEpisode;

  const _RecommendationDetailsPage({
    required this.item,
    required this.isEpisode,
  });

  @override
  Widget build(BuildContext context) {
    final title = item.title.replaceAll('\n', ' ');
    final contentType = isEpisode ? 'PODCAST EPISODE' : 'VIDEO PLAYLIST';

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        title: Text(
          isEpisode ? 'Episode' : 'Playlist',
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [item.color, Colors.black87],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isEpisode ? Icons.podcasts : Icons.video_library,
                  color: Colors.white70,
                  size: 96,
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              contentType,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isEpisode
                  ? 'A podcast episode picked for you.'
                  : 'A collection of videos picked for you.',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1ED760),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow,
                    color: Colors.black,
                    size: 36,
                  ),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.more_horiz, color: Colors.white70, size: 30),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
