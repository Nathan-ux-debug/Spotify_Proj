import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotify_proj/library.dart';
import 'package:spotify_proj/main.dart';
import 'package:spotify_proj/profile.dart';
import 'package:spotify_proj/settings.dart';
import 'package:spotify_proj/shared/bottom_bar.dart';

void main() {
  setUp(() {
    selectedTab.value = 0;
    LibraryController.instance.reset();
    SettingsController.instance.reset();
    profileDetailsNotifier.value = const ProfileDetails(
      name: 'Nonoy',
      avatarColor: Color(0xFFB9A1D6),
    );
  });

  testWidgets('user can navigate Home -> Library -> Drawer -> Settings -> Subpages', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MainShell()));
    await tester.pumpAndSettle();

    // Home renders
    expect(find.text('Featured Playlist'), findsOneWidget);

    // Switch to Library tab
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('Your Library'), findsOneWidget);

    // Open AppDrawer from Library's ProfileAvatar
    await tester.tap(find.byIcon(Icons.person).first);
    await tester.pumpAndSettle();
    expect(find.text('Settings and privacy'), findsOneWidget);

    // Open Settings from Drawer
    await tester.tap(find.text('Settings and privacy'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);

    // Toggle Private session in Settings and verify it persists into subpage
    await tester.tap(find.text('Private session'));
    await tester.pumpAndSettle();
    expect(SettingsController.instance.privateSession, isTrue);

    final privacyRow = find.text('Privacy and social');
    await tester.ensureVisible(privacyRow);
    await tester.tap(privacyRow);
    await tester.pumpAndSettle();
    expect(find.text('Listening activity'), findsAtLeastNWidgets(1));

    // Use BottomBar inside pushed Settings subpage to return to Library tab
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('Your Library'), findsOneWidget);
  });

  testWidgets('Library and Settings render without overflow on 320px screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: LibraryPage())));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Switch to grid view'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Switch to list view'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: SettingsPage()));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
  });
}
