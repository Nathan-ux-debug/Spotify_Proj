import 'package:flutter/material.dart';

import 'premium.dart';
import 'profile.dart';
import 'shared/bottom_bar.dart';
import 'shared/constants.dart';

const Color _spotifyBg = Color(0xFF121212);
const Color _spotifyHeaderBg = Color(0xFF1F1F1F);
const Color _spotifySurface = Color(0xFF282828);
const Color _spotifyGreen = Color(0xFF1DB954);

enum AudioQuality {
  automatic('Automatic', 'Recommended'),
  low('Low', 'Equivalent to approx. 24 kbit/s'),
  normal('Normal', 'Equivalent to approx. 96 kbit/s'),
  high('High', 'Equivalent to approx. 160 kbit/s'),
  veryHigh('Very high', 'Equivalent to approx. 320 kbit/s');

  final String label;
  final String description;
  const AudioQuality(this.label, this.description);
}

class SettingsController extends ChangeNotifier {
  SettingsController._();

  static final SettingsController instance = SettingsController._();

  bool dataSaver = true;
  bool privateSession = false;

  // Content & display
  bool allowExplicitContent = true;
  bool canvasEnabled = true;
  bool showUnplayableSongs = false;
  bool autoplaySimilarContent = true;

  // Privacy & social
  bool listeningActivity = true;
  bool recentlyPlayedArtists = true;
  bool publicPlaylists = true;

  // Playback
  bool gaplessPlayback = true;
  bool automix = true;
  double crossfadeSeconds = 4;
  bool normalizeVolume = true;
  bool monoAudio = false;
  bool autoplay = true;

  // Notifications
  bool pushNotifications = true;
  bool emailNotifications = false;
  bool newMusicAlerts = true;
  bool playlistUpdates = true;
  bool concertAlerts = false;

  // Apps & devices
  String selectedDevice = 'This device';
  bool connectInBackground = true;
  bool showLocalDevicesOnly = false;
  bool carMode = false;

  // Data saving & offline
  bool offlineMode = false;
  bool downloadAudioOnly = false;
  bool downloadOverCellular = false;
  int cacheSizeMb = 184;

  // Media quality
  AudioQuality wifiQuality = AudioQuality.high;
  AudioQuality cellularQuality = AudioQuality.normal;
  AudioQuality downloadQuality = AudioQuality.high;
  bool autoAdjustQuality = true;

  void reset() {
    dataSaver = true;
    privateSession = false;
    allowExplicitContent = true;
    canvasEnabled = true;
    showUnplayableSongs = false;
    autoplaySimilarContent = true;
    listeningActivity = true;
    recentlyPlayedArtists = true;
    publicPlaylists = true;
    gaplessPlayback = true;
    automix = true;
    crossfadeSeconds = 4;
    normalizeVolume = true;
    monoAudio = false;
    autoplay = true;
    pushNotifications = true;
    emailNotifications = false;
    newMusicAlerts = true;
    playlistUpdates = true;
    concertAlerts = false;
    selectedDevice = 'This device';
    connectInBackground = true;
    showLocalDevicesOnly = false;
    carMode = false;
    offlineMode = false;
    downloadAudioOnly = false;
    downloadOverCellular = false;
    cacheSizeMb = 184;
    wifiQuality = AudioQuality.high;
    cellularQuality = AudioQuality.normal;
    downloadQuality = AudioQuality.high;
    autoAdjustQuality = true;
    notifyListeners();
  }

  void update(VoidCallback fn) {
    fn();
    notifyListeners();
  }

  void clearCache() {
    cacheSizeMb = 0;
    notifyListeners();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SettingsPage(),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final SettingsController _settings = SettingsController.instance;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  void _openSubPage(Widget page) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }

  List<_SettingsCategory> _buildCategories(String profileName) {
    return [
      _SettingsCategory(
        icon: Icons.account_circle_outlined,
        title: 'Account',
        subtitle: '$profileName • Email • Manage plan',
        keywords: const ['username', 'email', 'plan', 'close account', 'logout'],
        builder: () => _AccountSettingsPage(settings: _settings),
      ),
      _SettingsCategory(
        icon: Icons.music_note_outlined,
        title: 'Content and display',
        subtitle:
            'Canvas ${_settings.canvasEnabled ? 'On' : 'Off'} • Explicit content ${_settings.allowExplicitContent ? 'Allowed' : 'Off'}',
        keywords: const ['canvas', 'explicit', 'unplayable', 'display'],
        builder: () => _ContentDisplaySettingsPage(settings: _settings),
      ),
      _SettingsCategory(
        icon: Icons.lock_outline,
        title: 'Privacy and social',
        subtitle:
            'Private session ${_settings.privateSession ? 'On' : 'Off'} • ${_settings.publicPlaylists ? 'Public playlists' : 'Private playlists'}',
        keywords: const ['private', 'listening activity', 'social', 'playlists'],
        builder: () => _PrivacySocialSettingsPage(settings: _settings),
      ),
      _SettingsCategory(
        icon: Icons.volume_up_outlined,
        title: 'Playback',
        subtitle:
            'Gapless ${_settings.gaplessPlayback ? 'On' : 'Off'} • Crossfade ${_settings.crossfadeSeconds == 0 ? 'Off' : '${_settings.crossfadeSeconds.round()}s'}',
        keywords: const [
          'gapless',
          'autoplay',
          'crossfade',
          'automix',
          'mono',
          'normalize',
        ],
        builder: () => _PlaybackSettingsPage(settings: _settings),
      ),
      _SettingsCategory(
        icon: Icons.notifications_none,
        title: 'Notifications',
        subtitle:
            'Push ${_settings.pushNotifications ? 'On' : 'Off'} • Email ${_settings.emailNotifications ? 'On' : 'Off'}',
        keywords: const ['push', 'email', 'alerts', 'concerts'],
        builder: () => _NotificationsSettingsPage(settings: _settings),
      ),
      _SettingsCategory(
        icon: Icons.devices_outlined,
        title: 'Apps and devices',
        subtitle: 'Connected: ${_settings.selectedDevice}',
        keywords: const ['device', 'connect', 'speaker', 'car mode'],
        builder: () => _AppsDevicesSettingsPage(settings: _settings),
      ),
      _SettingsCategory(
        icon: Icons.download_outlined,
        title: 'Data saving and offline',
        subtitle:
            'Data saver ${_settings.dataSaver ? 'Automatic' : 'Off'} • Cache ${_settings.cacheSizeMb} MB',
        keywords: const ['data saver', 'offline', 'cellular', 'cache', 'storage'],
        builder: () => _DataSavingSettingsPage(settings: _settings),
      ),
      _SettingsCategory(
        icon: Icons.equalizer,
        title: 'Media quality',
        subtitle:
            'Wi-Fi ${_settings.wifiQuality.label} • Download ${_settings.downloadQuality.label}',
        keywords: const ['quality', 'streaming', 'bitrate', 'wi-fi', 'download'],
        builder: () => _MediaQualitySettingsPage(settings: _settings),
      ),
      _SettingsCategory(
        icon: Icons.info_outline,
        title: 'About',
        subtitle: 'Version 1.0.0+1 • Privacy policy • Terms',
        keywords: const ['version', 'terms', 'privacy policy', 'support'],
        builder: () => const _AboutSettingsPage(),
      ),
    ];
  }

  List<_QuickSettingMatch> _buildQuickSettingMatches() {
    return [
      _QuickSettingMatch(
        title: 'Data saver mode',
        subtitle: 'Sets audio quality to low and reduces bandwidth',
        value: _settings.dataSaver,
        onChanged: (v) => _settings.update(() => _settings.dataSaver = v),
      ),
      _QuickSettingMatch(
        title: 'Private session',
        subtitle: 'Temporarily hide your listening activity',
        value: _settings.privateSession,
        onChanged: (v) => _settings.update(() => _settings.privateSession = v),
      ),
      _QuickSettingMatch(
        title: 'Allow explicit content',
        subtitle: 'Play explicit-rated tracks and podcasts',
        value: _settings.allowExplicitContent,
        onChanged: (v) =>
            _settings.update(() => _settings.allowExplicitContent = v),
      ),
      _QuickSettingMatch(
        title: 'Canvas',
        subtitle: 'Display short, looping visuals on tracks',
        value: _settings.canvasEnabled,
        onChanged: (v) => _settings.update(() => _settings.canvasEnabled = v),
      ),
      _QuickSettingMatch(
        title: 'Gapless playback',
        subtitle: 'Allow gapless playback between tracks',
        value: _settings.gaplessPlayback,
        onChanged: (v) => _settings.update(() => _settings.gaplessPlayback = v),
      ),
      _QuickSettingMatch(
        title: 'Autoplay',
        subtitle: 'Keep listening to similar tracks when your music ends',
        value: _settings.autoplay,
        onChanged: (v) => _settings.update(() => _settings.autoplay = v),
      ),
      _QuickSettingMatch(
        title: 'Offline mode',
        subtitle: 'Only play music and podcasts you have downloaded',
        value: _settings.offlineMode,
        onChanged: (v) => _settings.update(() => _settings.offlineMode = v),
      ),
      _QuickSettingMatch(
        title: 'Download using cellular',
        subtitle: 'Allow downloads without a Wi-Fi connection',
        value: _settings.downloadOverCellular,
        onChanged: (v) =>
            _settings.update(() => _settings.downloadOverCellular = v),
      ),
      _QuickSettingMatch(
        title: 'Push notifications',
        subtitle: 'Receive updates on releases and replies',
        value: _settings.pushNotifications,
        onChanged: (v) =>
            _settings.update(() => _settings.pushNotifications = v),
      ),
    ];
  }

  Future<void> _confirmLogout(String profileName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _spotifySurface,
        title: const Text(
          'Log out?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Are you sure you want to log out of $profileName?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Log out',
              style: TextStyle(color: _spotifyGreen, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Signed out of $profileName')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _spotifyBg,
      bottomNavigationBar: const BottomBar(),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([_settings, profileDetailsNotifier]),
          builder: (context, _) {
            final profile = profileDetailsNotifier.value;
            final categories = _buildCategories(profile.name);
            final query = _searchQuery.trim().toLowerCase();

            final matchingCategories = query.isEmpty
                ? categories
                : categories.where((c) {
                    return c.title.toLowerCase().contains(query) ||
                        c.subtitle.toLowerCase().contains(query) ||
                        c.keywords.any((k) => k.contains(query));
                  }).toList();

            final matchingQuickToggles = query.isEmpty
                ? const <_QuickSettingMatch>[]
                : _buildQuickSettingMatches()
                    .where(
                      (q) =>
                          q.title.toLowerCase().contains(query) ||
                          q.subtitle.toLowerCase().contains(query),
                    )
                    .toList();

            return Column(
              children: [
                // Header
                Container(
                  color: _spotifyHeaderBg,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  child: _isSearching
                      ? Row(
                          children: [
                            IconButton(
                              onPressed: _toggleSearch,
                              tooltip: 'Close settings search',
                              icon: const Icon(
                                Icons.arrow_back,
                                color: Colors.white,
                              ),
                            ),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                autofocus: true,
                                onChanged: (v) =>
                                    setState(() => _searchQuery = v),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                                cursorColor: _spotifyGreen,
                                decoration: const InputDecoration(
                                  hintText: 'Search settings',
                                  hintStyle: TextStyle(color: Colors.white54),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            if (_searchQuery.isNotEmpty)
                              IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                                tooltip: 'Clear settings search',
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white70,
                                ),
                              ),
                          ],
                        )
                      : Row(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              tooltip: 'Back',
                              icon: const Icon(
                                Icons.arrow_back,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                            const Expanded(
                              child: Text(
                                'Settings',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: _toggleSearch,
                              tooltip: 'Search settings',
                              icon: const Icon(
                                Icons.search,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                          ],
                        ),
                ),

                // Settings content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: kPagePadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (query.isEmpty) ...[
                          // Account type banner
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.only(top: 26, bottom: 28),
                            child: Column(
                              children: [
                                const Text(
                                  'Free account',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Signed in as ${profile.name}',
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 22),
                                ElevatedButton(
                                  onPressed: () =>
                                      _openSubPage(const PremiumPage()),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: Colors.black,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 28,
                                      vertical: 13,
                                    ),
                                    shape: const StadiumBorder(),
                                  ),
                                  child: const Text(
                                    'Go Premium',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Quick Toggles: Data Saver and Private Session
                          Row(
                            children: [
                              Expanded(
                                child: _QuickToggleCard(
                                  icon: Icons.bar_chart,
                                  title: 'Data saver mode',
                                  status:
                                      _settings.dataSaver ? 'Automatic' : 'Off',
                                  active: _settings.dataSaver,
                                  onTap: () => _settings.update(
                                    () =>
                                        _settings.dataSaver = !_settings.dataSaver,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _QuickToggleCard(
                                  icon: _settings.privateSession
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  title: 'Private session',
                                  status:
                                      _settings.privateSession ? 'On' : 'Off',
                                  active: _settings.privateSession,
                                  onTap: () => _settings.update(
                                    () => _settings.privateSession =
                                        !_settings.privateSession,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),
                        ] else ...[
                          const SizedBox(height: 16),
                          if (matchingQuickToggles.isNotEmpty) ...[
                            const Padding(
                              padding: EdgeInsets.only(bottom: 8),
                              child: Text(
                                'Quick settings',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            ...matchingQuickToggles.map(
                              (toggle) => SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                activeThumbColor: _spotifyGreen,
                                title: Text(
                                  toggle.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  toggle.subtitle,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                                value: toggle.value,
                                onChanged: toggle.onChanged,
                              ),
                            ),
                            const Divider(color: Colors.white12),
                          ],
                        ],

                        if (matchingCategories.isEmpty &&
                            matchingQuickToggles.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: Center(
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.search_off,
                                    color: Colors.white38,
                                    size: 44,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'No settings found for "$_searchQuery"',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          ...matchingCategories.map(
                            (category) => _SettingCategoryRow(
                              category: category,
                              onTap: () => _openSubPage(category.builder()),
                            ),
                          ),

                        if (query.isEmpty) ...[
                          const SizedBox(height: 20),
                          Center(
                            child: OutlinedButton(
                              onPressed: () => _confirmLogout(profile.name),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: BorderSide(color: Colors.grey.shade600),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 12,
                                ),
                                shape: const StadiumBorder(),
                              ),
                              child: const Text(
                                'Log out',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 28),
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
}

class _QuickToggleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String status;
  final bool active;
  final VoidCallback onTap;

  const _QuickToggleCard({
    required this.icon,
    required this.title,
    required this.status,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF292929),
      borderRadius: BorderRadius.circular(13),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 105,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: active ? _spotifyGreen : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: active ? _spotifyGreen : Colors.white,
                size: 32,
              ),
              const SizedBox(height: 7),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                status,
                style: TextStyle(
                  color: active ? _spotifyGreen : Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsCategory {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<String> keywords;
  final Widget Function() builder;

  const _SettingsCategory({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.keywords,
    required this.builder,
  });
}

class _QuickSettingMatch {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _QuickSettingMatch({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });
}

class _SettingCategoryRow extends StatelessWidget {
  final _SettingsCategory category;
  final VoidCallback onTap;

  const _SettingCategoryRow({
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 2),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Icon(
                category.icon,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    category.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Colors.white38,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSubScaffold extends StatelessWidget {
  final String title;
  final Listenable? listenable;
  final Widget Function(BuildContext) bodyBuilder;

  const _SettingsSubScaffold({
    required this.title,
    this.listenable,
    required this.bodyBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _spotifyBg,
      bottomNavigationBar: const BottomBar(),
      appBar: AppBar(
        backgroundColor: _spotifyHeaderBg,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: listenable != null
          ? ListenableBuilder(
              listenable: listenable!,
              builder: (context, _) => bodyBuilder(context),
            )
          : bodyBuilder(context),
    );
  }
}

Widget _sectionHeader(String title) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
    child: Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

Widget _spotifySwitch({
  required String title,
  required String subtitle,
  required bool value,
  required ValueChanged<bool> onChanged,
}) {
  return SwitchListTile(
    activeThumbColor: _spotifyGreen,
    title: Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    ),
    subtitle: Text(
      subtitle,
      style: const TextStyle(color: Colors.grey, fontSize: 12),
    ),
    value: value,
    onChanged: onChanged,
  );
}

class _AccountSettingsPage extends StatelessWidget {
  final SettingsController settings;
  const _AccountSettingsPage({required this.settings});

  @override
  Widget build(BuildContext context) {
    return _SettingsSubScaffold(
      title: 'Account',
      listenable: Listenable.merge([settings, profileDetailsNotifier]),
      bodyBuilder: (context) {
        final profile = profileDetailsNotifier.value;
        return ListView(
          children: [
            _sectionHeader('Profile'),
            ListTile(
              title: const Text(
                'Username',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                profile.name,
                style: const TextStyle(color: Colors.grey),
              ),
              trailing: const Icon(Icons.chevron_right, color: Colors.white54),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const ProfilePage()),
              ),
            ),
            ListTile(
              title: const Text(
                'Email',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '${profile.name.toLowerCase().replaceAll(' ', '')}@spotify.example',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            _sectionHeader('Your plan'),
            ListTile(
              title: const Text(
                'Free account',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Upgrade to Spotify Premium for ad-free music and downloads',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              trailing: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const PremiumPage()),
                ),
                child: const Text(
                  'Upgrade',
                  style: TextStyle(
                    color: _spotifyGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            _sectionHeader('Account actions'),
            ListTile(
              title: const Text(
                'Reset all settings to defaults',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              onTap: () {
                settings.reset();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Settings restored to defaults')),
                );
              },
            ),
            ListTile(
              title: const Text(
                'Close account',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () {
                showDialog<void>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    backgroundColor: _spotifySurface,
                    title: const Text(
                      'Close account',
                      style: TextStyle(color: Colors.white),
                    ),
                    content: const Text(
                      'Account closure requires confirming via email on spotify.com/account.',
                      style: TextStyle(color: Colors.white70),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Got it'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _ContentDisplaySettingsPage extends StatelessWidget {
  final SettingsController settings;
  const _ContentDisplaySettingsPage({required this.settings});

  @override
  Widget build(BuildContext context) {
    return _SettingsSubScaffold(
      title: 'Content and display',
      listenable: settings,
      bodyBuilder: (context) => ListView(
        children: [
          _sectionHeader('Content preferences'),
          _spotifySwitch(
            title: 'Allow explicit content',
            subtitle: 'Turn on to play explicit content labeled with E',
            value: settings.allowExplicitContent,
            onChanged: (v) =>
                settings.update(() => settings.allowExplicitContent = v),
          ),
          _spotifySwitch(
            title: 'Show unplayable songs',
            subtitle: 'Show songs that are unavailable in your region',
            value: settings.showUnplayableSongs,
            onChanged: (v) =>
                settings.update(() => settings.showUnplayableSongs = v),
          ),
          _sectionHeader('Display'),
          _spotifySwitch(
            title: 'Canvas',
            subtitle: 'Display short, looping visuals on tracks',
            value: settings.canvasEnabled,
            onChanged: (v) => settings.update(() => settings.canvasEnabled = v),
          ),
          _spotifySwitch(
            title: 'Autoplay similar content',
            subtitle:
                'Keep listening to similar tracks when your selection ends',
            value: settings.autoplaySimilarContent,
            onChanged: (v) =>
                settings.update(() => settings.autoplaySimilarContent = v),
          ),
        ],
      ),
    );
  }
}

class _PrivacySocialSettingsPage extends StatelessWidget {
  final SettingsController settings;
  const _PrivacySocialSettingsPage({required this.settings});

  @override
  Widget build(BuildContext context) {
    return _SettingsSubScaffold(
      title: 'Privacy and social',
      listenable: settings,
      bodyBuilder: (context) => ListView(
        children: [
          _sectionHeader('Listening activity'),
          _spotifySwitch(
            title: 'Private session',
            subtitle: 'Start a private session to listen anonymously',
            value: settings.privateSession,
            onChanged: (v) =>
                settings.update(() => settings.privateSession = v),
          ),
          _spotifySwitch(
            title: 'Listening activity',
            subtitle: 'Share what I listen to with my followers on Spotify',
            value: settings.listeningActivity,
            onChanged: (v) =>
                settings.update(() => settings.listeningActivity = v),
          ),
          _spotifySwitch(
            title: 'Recently played artists',
            subtitle: 'Show my recently played artists on my public profile',
            value: settings.recentlyPlayedArtists,
            onChanged: (v) =>
                settings.update(() => settings.recentlyPlayedArtists = v),
          ),
          _sectionHeader('Playlists'),
          _spotifySwitch(
            title: 'Public playlists',
            subtitle: 'Automatically make newly created playlists public',
            value: settings.publicPlaylists,
            onChanged: (v) =>
                settings.update(() => settings.publicPlaylists = v),
          ),
        ],
      ),
    );
  }
}

class _PlaybackSettingsPage extends StatelessWidget {
  final SettingsController settings;
  const _PlaybackSettingsPage({required this.settings});

  @override
  Widget build(BuildContext context) {
    return _SettingsSubScaffold(
      title: 'Playback',
      listenable: settings,
      bodyBuilder: (context) => ListView(
        children: [
          _sectionHeader('Crossfade'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Allows you to crossfade between songs',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    Text(
                      settings.crossfadeSeconds == 0
                          ? 'Off'
                          : '${settings.crossfadeSeconds.round()} s',
                      style: const TextStyle(
                        color: _spotifyGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: settings.crossfadeSeconds,
                  min: 0,
                  max: 12,
                  divisions: 12,
                  activeColor: _spotifyGreen,
                  inactiveColor: Colors.white24,
                  onChanged: (v) =>
                      settings.update(() => settings.crossfadeSeconds = v),
                ),
              ],
            ),
          ),
          _spotifySwitch(
            title: 'Gapless playback',
            subtitle: 'Allows gapless playback',
            value: settings.gaplessPlayback,
            onChanged: (v) =>
                settings.update(() => settings.gaplessPlayback = v),
          ),
          _spotifySwitch(
            title: 'Automix',
            subtitle:
                'Allows smooth transitions between songs in select playlists',
            value: settings.automix,
            onChanged: (v) => settings.update(() => settings.automix = v),
          ),
          _spotifySwitch(
            title: 'Normalize volume',
            subtitle: 'Set the same volume level for all tracks',
            value: settings.normalizeVolume,
            onChanged: (v) =>
                settings.update(() => settings.normalizeVolume = v),
          ),
          _spotifySwitch(
            title: 'Mono audio',
            subtitle: 'Makes the left and right speakers play the same audio',
            value: settings.monoAudio,
            onChanged: (v) => settings.update(() => settings.monoAudio = v),
          ),
          _spotifySwitch(
            title: 'Autoplay',
            subtitle:
                'Enjoy nonstop listening. When your audio ends, we play something similar',
            value: settings.autoplay,
            onChanged: (v) => settings.update(() => settings.autoplay = v),
          ),
        ],
      ),
    );
  }
}

class _NotificationsSettingsPage extends StatelessWidget {
  final SettingsController settings;
  const _NotificationsSettingsPage({required this.settings});

  @override
  Widget build(BuildContext context) {
    return _SettingsSubScaffold(
      title: 'Notifications',
      listenable: settings,
      bodyBuilder: (context) => ListView(
        children: [
          _sectionHeader('Channels'),
          _spotifySwitch(
            title: 'Push notifications',
            subtitle: 'Receive notifications directly on this device',
            value: settings.pushNotifications,
            onChanged: (v) =>
                settings.update(() => settings.pushNotifications = v),
          ),
          _spotifySwitch(
            title: 'Email notifications',
            subtitle: 'Receive weekly digests and account notices via email',
            value: settings.emailNotifications,
            onChanged: (v) =>
                settings.update(() => settings.emailNotifications = v),
          ),
          _sectionHeader('Categories'),
          _spotifySwitch(
            title: 'New music & artist updates',
            subtitle: 'New releases from artists you follow',
            value: settings.newMusicAlerts,
            onChanged: (v) =>
                settings.update(() => settings.newMusicAlerts = v),
          ),
          _spotifySwitch(
            title: 'Playlist updates',
            subtitle: 'Activity on collaborative and followed playlists',
            value: settings.playlistUpdates,
            onChanged: (v) =>
                settings.update(() => settings.playlistUpdates = v),
          ),
          _spotifySwitch(
            title: 'Concerts & live events',
            subtitle: 'Live shows near you from your top artists',
            value: settings.concertAlerts,
            onChanged: (v) => settings.update(() => settings.concertAlerts = v),
          ),
        ],
      ),
    );
  }
}

class _AppsDevicesSettingsPage extends StatelessWidget {
  final SettingsController settings;
  const _AppsDevicesSettingsPage({required this.settings});

  static const List<(String, IconData)> _devices = [
    ('This device', Icons.smartphone),
    ('Web Player (Chrome)', Icons.laptop_mac),
    ('Living Room Speaker', Icons.speaker),
    ('Car Audio', Icons.directions_car_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return _SettingsSubScaffold(
      title: 'Apps and devices',
      listenable: settings,
      bodyBuilder: (context) => ListView(
        children: [
          _sectionHeader('Connect to a device'),
          ..._devices.map((entry) {
            final name = entry.$1;
            final icon = entry.$2;
            final selected = settings.selectedDevice == name;
            return ListTile(
              leading: Icon(
                icon,
                color: selected ? _spotifyGreen : Colors.white70,
              ),
              title: Text(
                name,
                style: TextStyle(
                  color: selected ? _spotifyGreen : Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: selected
                  ? const Icon(Icons.check_circle, color: _spotifyGreen)
                  : null,
              onTap: () {
                settings.update(() => settings.selectedDevice = name);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Connected to $name')),
                );
              },
            );
          }),
          _sectionHeader('Preferences'),
          _spotifySwitch(
            title: 'Spotify Connect in background',
            subtitle:
                'Keep Spotify Connect active when the app is in the background',
            value: settings.connectInBackground,
            onChanged: (v) =>
                settings.update(() => settings.connectInBackground = v),
          ),
          _spotifySwitch(
            title: 'Show local devices only',
            subtitle: 'Only show devices on your local Wi-Fi network',
            value: settings.showLocalDevicesOnly,
            onChanged: (v) =>
                settings.update(() => settings.showLocalDevicesOnly = v),
          ),
          _spotifySwitch(
            title: 'Car mode',
            subtitle: 'Simplified playback screen while driving',
            value: settings.carMode,
            onChanged: (v) => settings.update(() => settings.carMode = v),
          ),
        ],
      ),
    );
  }
}

class _DataSavingSettingsPage extends StatelessWidget {
  final SettingsController settings;
  const _DataSavingSettingsPage({required this.settings});

  @override
  Widget build(BuildContext context) {
    return _SettingsSubScaffold(
      title: 'Data saving and offline',
      listenable: settings,
      bodyBuilder: (context) => ListView(
        children: [
          _sectionHeader('Data Saver'),
          _spotifySwitch(
            title: 'Data saver mode',
            subtitle:
                'Sets your audio quality to low and disables Canvas visuals',
            value: settings.dataSaver,
            onChanged: (v) => settings.update(() => settings.dataSaver = v),
          ),
          _spotifySwitch(
            title: 'Download audio only',
            subtitle: 'Save video podcasts as audio only when downloading',
            value: settings.downloadAudioOnly,
            onChanged: (v) =>
                settings.update(() => settings.downloadAudioOnly = v),
          ),
          _sectionHeader('Offline'),
          _spotifySwitch(
            title: 'Offline mode',
            subtitle:
                'When offline, you can only play downloaded music and podcasts',
            value: settings.offlineMode,
            onChanged: (v) => settings.update(() => settings.offlineMode = v),
          ),
          _spotifySwitch(
            title: 'Download using cellular',
            subtitle: 'Allow downloads over mobile data (carrier fees may apply)',
            value: settings.downloadOverCellular,
            onChanged: (v) =>
                settings.update(() => settings.downloadOverCellular = v),
          ),
          _sectionHeader('Storage'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Cache',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${settings.cacheSizeMb} MB',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (settings.cacheSizeMb / 500).clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: _spotifySurface,
                    valueColor: const AlwaysStoppedAnimation(_spotifyGreen),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: settings.cacheSizeMb == 0
                      ? null
                      : () {
                          settings.clearCache();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Cache cleared')),
                          );
                        },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: Colors.grey.shade600),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Clear cache'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MediaQualitySettingsPage extends StatelessWidget {
  final SettingsController settings;
  const _MediaQualitySettingsPage({required this.settings});

  @override
  Widget build(BuildContext context) {
    return _SettingsSubScaffold(
      title: 'Media quality',
      listenable: settings,
      bodyBuilder: (context) => ListView(
        children: [
          if (settings.dataSaver)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _spotifySurface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _spotifyGreen.withValues(alpha: 0.5)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.bar_chart, color: _spotifyGreen, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Data Saver is active. Streaming quality is capped to save mobile data.',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          _sectionHeader('Wi-Fi streaming'),
          ...AudioQuality.values.map(
            (q) => _qualityTile(
              quality: q,
              groupValue: settings.wifiQuality,
              onSelect: () => settings.update(() => settings.wifiQuality = q),
            ),
          ),
          _sectionHeader('Cellular streaming'),
          ...AudioQuality.values.map(
            (q) => _qualityTile(
              quality: q,
              groupValue: settings.cellularQuality,
              onSelect: () =>
                  settings.update(() => settings.cellularQuality = q),
            ),
          ),
          _sectionHeader('Download'),
          ...[AudioQuality.normal, AudioQuality.high, AudioQuality.veryHigh].map(
            (q) => _qualityTile(
              quality: q,
              groupValue: settings.downloadQuality,
              onSelect: () =>
                  settings.update(() => settings.downloadQuality = q),
            ),
          ),
          _spotifySwitch(
            title: 'Auto-adjust quality',
            subtitle:
                'Recommended: adjusts audio quality when internet bandwidth is low',
            value: settings.autoAdjustQuality,
            onChanged: (v) =>
                settings.update(() => settings.autoAdjustQuality = v),
          ),
        ],
      ),
    );
  }

  Widget _qualityTile({
    required AudioQuality quality,
    required AudioQuality groupValue,
    required VoidCallback onSelect,
  }) {
    final selected = quality == groupValue;
    return ListTile(
      onTap: onSelect,
      title: Text(
        quality.label,
        style: TextStyle(
          color: selected ? _spotifyGreen : Colors.white,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      subtitle: Text(
        quality.description,
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      ),
      trailing: selected
          ? const Icon(Icons.check_circle, color: _spotifyGreen)
          : const Icon(Icons.radio_button_unchecked, color: Colors.white38),
    );
  }
}

class _AboutSettingsPage extends StatelessWidget {
  const _AboutSettingsPage();

  void _showInfoDialog(BuildContext context, String title, String content) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _spotifySurface,
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: Text(content, style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _SettingsSubScaffold(
      title: 'About',
      bodyBuilder: (context) => ListView(
        children: [
          const ListTile(
            title: Text(
              'Version',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              '1.0.0+1 (Spotify_Proj)',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ListTile(
            title: const Text(
              'Terms and Conditions',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.white38),
            onTap: () => _showInfoDialog(
              context,
              'Terms and Conditions',
              'Spotify_Proj is a Flutter educational music player prototype.',
            ),
          ),
          ListTile(
            title: const Text(
              'Privacy Policy',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.white38),
            onTap: () => _showInfoDialog(
              context,
              'Privacy Policy',
              'Settings and library preferences are stored locally in app state.',
            ),
          ),
          ListTile(
            title: const Text(
              'Third-party software',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.white38),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Spotify_Proj',
              applicationVersion: '1.0.0+1',
            ),
          ),
        ],
      ),
    );
  }
}
