import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotify_proj/library.dart';

void main() {
  setUp(() {
    LibraryController.instance.reset();
  });

  testWidgets('filter chips filter library items by type', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LibraryPage()));

    await tester.tap(find.text('Albums'));
    await tester.pumpAndSettle();

    expect(find.text('Man on the Moon'), findsOneWidget);
    expect(find.text('Late Night Vibes'), findsNothing);

    await tester.tap(find.text('Artists'));
    await tester.pumpAndSettle();

    expect(find.text('Jack Harlow'), findsAtLeastNWidgets(1));
    expect(find.text('Man on the Moon'), findsNothing);

    await tester.tap(find.byTooltip('Clear filter'));
    await tester.pumpAndSettle();

    expect(find.text('Late Night Vibes'), findsOneWidget);
  });

  testWidgets('search filters library items and handles empty results', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LibraryPage()));

    await tester.tap(find.byTooltip('Search library'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'late night');
    await tester.pumpAndSettle();

    expect(find.text('Late Night Vibes'), findsOneWidget);
    expect(find.text('Discover Weekly'), findsNothing);

    await tester.enterText(find.byType(TextField), 'nonexistent-xyz');
    await tester.pumpAndSettle();

    expect(find.text('No results for "nonexistent-xyz"'), findsOneWidget);
  });

  testWidgets('creates a new playlist from the add menu', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LibraryPage()));

    await tester.tap(find.byTooltip('Create playlist'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Playlist'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Road Trip Mix');
    await tester.pump();
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(find.text('Road Trip Mix'), findsAtLeastNWidgets(1));
  });

  testWidgets('sort sheet and grid toggle update library presentation', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LibraryPage()));

    await tester.tap(find.text('Recently played'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Alphabetical'));
    await tester.pumpAndSettle();

    expect(find.text('Alphabetical'), findsOneWidget);

    await tester.tap(find.byTooltip('Switch to grid view'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Switch to list view'), findsOneWidget);
  });

  testWidgets('opening a playlist detail allows toggling download and liking', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LibraryPage()));

    final target = find.text('Late Night Vibes');
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();

    expect(find.text('Day \'N\' Nite'), findsOneWidget);

    final initialLiked = LibraryController.instance.likedCount;
    await tester.tap(find.byTooltip('Remove from Liked').first);
    await tester.pumpAndSettle();
    expect(LibraryController.instance.likedCount, initialLiked - 1);

    await tester.tap(find.byTooltip('Download'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove download'), findsOneWidget);
  });
}
