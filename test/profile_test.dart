import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotify_proj/profile.dart';

void main() {
  setUp(() {
    profileDetailsNotifier.value = const ProfileDetails(
      name: 'Nonoy',
      avatarColor: Color(0xFFB9A1D6),
    );
  });

  testWidgets('edit saves the profile name and avatar', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Test Artist');
    await tester.tap(find.byTooltip('Music'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Test Artist'), findsOneWidget);
    expect(profileDetailsNotifier.value.name, 'Test Artist');
    expect(profileDetailsNotifier.value.avatarIcon, Icons.music_note);
  });

  testWidgets('see all playlists opens the complete playlist list', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));

    final seeAllButton = find.text('See all playlists');
    await tester.ensureVisible(seeAllButton);
    await tester.tap(seeAllButton);
    await tester.pumpAndSettle();

    expect(find.text('Playlists by Nonoy'), findsOneWidget);
    expect(find.text('Liked Songs'), findsOneWidget);
    expect(find.text('Late Night Vibes'), findsOneWidget);
  });

  testWidgets('profile menu opens its share preview', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));

    await tester.tap(find.byTooltip('More profile actions'));
    await tester.pumpAndSettle();

    expect(find.text('Share profile'), findsOneWidget);
    await tester.tap(find.text('Share profile'));
    await tester.pumpAndSettle();

    expect(
      find.text('Share this profile by copying its name:'),
      findsOneWidget,
    );
  });

  testWidgets('profile menu copies the profile name', (tester) async {
    String? copiedText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          final arguments = call.arguments as Map<Object?, Object?>;
          copiedText = arguments['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));

    await tester.tap(find.byTooltip('More profile actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy profile name'));
    await tester.pumpAndSettle();

    expect(copiedText, 'Nonoy');
    expect(find.text('Profile name copied'), findsOneWidget);
  });
}
