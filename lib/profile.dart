import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'shared/bottom_bar.dart';

enum _ProfileMenuAction { share, copyName, edit }

class ProfileDetails {
  final String name;
  final Color avatarColor;
  final IconData? avatarIcon;

  const ProfileDetails({
    required this.name,
    required this.avatarColor,
    this.avatarIcon,
  });
}

final ValueNotifier<ProfileDetails> profileDetailsNotifier =
    ValueNotifier<ProfileDetails>(
      const ProfileDetails(name: 'Nonoy', avatarColor: Color(0xFFB9A1D6)),
    );

const List<_AvatarStyle> _avatarStyles = [
  _AvatarStyle('Initials', Color(0xFFB9A1D6)),
  _AvatarStyle('Person', Color(0xFF4F8B71), Icons.person),
  _AvatarStyle('Music', Color(0xFF76523F), Icons.music_note),
  _AvatarStyle('Headphones', Color(0xFF34536B), Icons.headphones),
];

const List<_ProfilePlaylist> _profilePlaylists = [
  _ProfilePlaylist(
    'Liked Songs',
    '226 songs',
    Color(0xFF514475),
    Icons.favorite,
  ),
  _ProfilePlaylist(
    'Your Top Songs 2023',
    '0 likes  •  Public',
    Color(0xFF385B43),
    Icons.music_note,
  ),
  _ProfilePlaylist(
    'My Favorites',
    'Playlist  •  42 songs',
    Color(0xFF76523F),
    Icons.nightlight_round,
  ),
  _ProfilePlaylist(
    'Late Night Vibes',
    'Playlist  •  31 songs',
    Color(0xFF34536B),
    Icons.playlist_play,
  ),
];

class _AvatarStyle {
  final String label;
  final Color color;
  final IconData? icon;

  const _AvatarStyle(this.label, this.color, [this.icon]);
}

class _ProfilePlaylist {
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;

  const _ProfilePlaylist(this.title, this.subtitle, this.color, this.icon);
}

class ProfileDetailsAvatar extends StatelessWidget {
  final ProfileDetails profile;
  final double radius;

  const ProfileDetailsAvatar({
    super.key,
    required this.profile,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    final trimmedName = profile.name.trim();

    return CircleAvatar(
      radius: radius,
      backgroundColor: profile.avatarColor,
      child: profile.avatarIcon == null
          ? Text(
              trimmedName.isEmpty ? '?' : trimmedName[0].toUpperCase(),
              style: TextStyle(
                color: Colors.black,
                fontSize: radius,
                fontWeight: FontWeight.w700,
              ),
            )
          : Icon(profile.avatarIcon, color: Colors.white, size: radius),
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Future<void> _editProfile() async {
    final updatedProfile = await showDialog<ProfileDetails>(
      context: context,
      builder: (_) => _EditProfileDialog(profile: profileDetailsNotifier.value),
    );

    if (updatedProfile == null || !mounted) return;
    profileDetailsNotifier.value = updatedProfile;
    setState(() {});
  }

  void _showAllPlaylists() {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => _ProfilePlaylistsPage(
          profileName: profileDetailsNotifier.value.name,
        ),
      ),
    );
  }

  Future<void> _copyProfileName() async {
    final name = profileDetailsNotifier.value.name;
    await Clipboard.setData(ClipboardData(text: name));
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Profile name copied')));
  }

  void _showShareProfileDialog() {
    final name = profileDetailsNotifier.value.name;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF282828),
        title: const Text(
          'Share profile',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Share this profile by copying its name:',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            SelectableText(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: name));
              if (!mounted || !dialogContext.mounted) return;
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profile name copied')),
              );
            },
            child: const Text('Copy name'),
          ),
        ],
      ),
    );
  }

  void _handleProfileMenuAction(_ProfileMenuAction action) {
    if (action == _ProfileMenuAction.share) {
      _showShareProfileDialog();
    } else if (action == _ProfileMenuAction.copyName) {
      _copyProfileName();
    } else {
      _editProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = profileDetailsNotifier.value;

    return Scaffold(
      backgroundColor: Colors.black,
      bottomNavigationBar: BottomBar(),
      body: SafeArea(
        child: Column(
          children: [
            // STICKY BACK BUTTON
            Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    size: 22,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar
                      Container(
                        width: double.infinity,
                        alignment: Alignment.center,
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Container(
                          width: 120,
                          height: 120,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade700,
                            shape: BoxShape.circle,
                          ),
                          child: ProfileDetailsAvatar(
                            profile: profile,
                            radius: 60,
                          ),
                        ),
                      ),

                      // Name
                      Container(
                        width: double.infinity,
                        alignment: Alignment.center,
                        child: Text(
                          profile.name,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),

                      // Followers / following
                      Container(
                        width: double.infinity,
                        alignment: Alignment.center,
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          '12 followers  •  34 following',
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 13,
                          ),
                        ),
                      ),

                      // Edit button + more
                      Container(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Row(
                          children: [
                            OutlinedButton(
                              onPressed: _editProfile,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: BorderSide(color: Colors.grey.shade600),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 8,
                                ),
                                shape: const StadiumBorder(),
                              ),
                              child: const Text(
                                'Edit',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            SizedBox(width: 16),
                            PopupMenuButton<_ProfileMenuAction>(
                              tooltip: 'More profile actions',
                              color: const Color(0xFF282828),
                              onSelected: _handleProfileMenuAction,
                              icon: Icon(
                                Icons.more_vert,
                                size: 24,
                                color: Colors.grey.shade400,
                              ),
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: _ProfileMenuAction.share,
                                  child: Row(
                                    children: [
                                      Icon(Icons.share, color: Colors.white70),
                                      SizedBox(width: 12),
                                      Flexible(
                                        child: Text(
                                          'Share profile',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: _ProfileMenuAction.copyName,
                                  child: Row(
                                    children: [
                                      Icon(Icons.copy, color: Colors.white70),
                                      SizedBox(width: 12),
                                      Flexible(
                                        child: Text(
                                          'Copy profile name',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: _ProfileMenuAction.edit,
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.edit_outlined,
                                        color: Colors.white70,
                                      ),
                                      SizedBox(width: 12),
                                      Flexible(
                                        child: Text(
                                          'Edit profile',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Playlists title
                      Container(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Text(
                          'Playlists',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),

                      ..._profilePlaylists
                          .take(2)
                          .map((playlist) => _PlaylistRow(playlist: playlist)),

                      // See all playlists
                      Center(
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 24),
                          child: OutlinedButton(
                            onPressed: _showAllPlaylists,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(color: Colors.grey.shade600),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 8,
                              ),
                              shape: const StadiumBorder(),
                            ),
                            child: const Text(
                              'See all playlists',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Recently played artists title
                      Container(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Text(
                          'Recently played artists',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),

                      // Artists row
                      Container(
                        padding: EdgeInsets.only(bottom: 24),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              children: [
                                Container(
                                  width: 96,
                                  height: 96,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade800,
                                    shape: BoxShape.circle,
                                  ),
                                ),

                                SizedBox(height: 8),

                                Text(
                                  'Jack Harlow',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),

                            Column(
                              children: [
                                Container(
                                  width: 96,
                                  height: 96,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade800,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Kid Cudi',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),

                            Column(
                              children: [
                                Container(
                                  width: 96,
                                  height: 96,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade800,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Artist Name',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  final ProfileDetails profile;

  const _EditProfileDialog({required this.profile});

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _nameController;
  late _AvatarStyle _selectedStyle;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _selectedStyle = _avatarStyles.firstWhere(
      (style) =>
          style.color == widget.profile.avatarColor &&
          style.icon == widget.profile.avatarIcon,
      orElse: () => _avatarStyles.first,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initial = _nameController.text.trim().isEmpty
        ? '?'
        : _nameController.text.trim()[0].toUpperCase();

    return AlertDialog(
      backgroundColor: const Color(0xFF282828),
      title: const Text('Edit profile', style: TextStyle(color: Colors.white)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Name',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white38),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF1DB954)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Profile picture',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              children: _avatarStyles.map((style) {
                final selected = style == _selectedStyle;
                return Tooltip(
                  message: style.label,
                  child: InkWell(
                    onTap: () => setState(() => _selectedStyle = style),
                    customBorder: const CircleBorder(),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? const Color(0xFF1DB954)
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 22,
                        backgroundColor: style.color,
                        child: style.icon == null
                            ? Text(
                                initial,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w700,
                                ),
                              )
                            : Icon(style.icon, color: Colors.white),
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
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _nameController.text.trim().isEmpty
              ? null
              : () {
                  Navigator.pop(
                    context,
                    ProfileDetails(
                      name: _nameController.text.trim(),
                      avatarColor: _selectedStyle.color,
                      avatarIcon: _selectedStyle.icon,
                    ),
                  );
                },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _PlaylistRow extends StatelessWidget {
  final _ProfilePlaylist playlist;

  const _PlaylistRow({required this.playlist});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: playlist.color,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(playlist.icon, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  playlist.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  playlist.subtitle,
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfilePlaylistsPage extends StatelessWidget {
  final String profileName;

  const _ProfilePlaylistsPage({required this.profileName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Playlists', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              'Playlists by $profileName',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
          ..._profilePlaylists.map(
            (playlist) => _PlaylistRow(playlist: playlist),
          ),
        ],
      ),
    );
  }
}
