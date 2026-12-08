import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotify_proj/settings.dart';

void main() {
  setUp(() {
    SettingsController.instance.reset();
  });

  testWidgets('quick toggle cards update settings state', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsPage()));

    expect(find.text('Automatic'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);

    await tester.tap(find.text('Data saver mode'));
    await tester.pumpAndSettle();
    expect(SettingsController.instance.dataSaver, isFalse);

    await tester.tap(find.text('Private session'));
    await tester.pumpAndSettle();
    expect(SettingsController.instance.privateSession, isTrue);
  });

  testWidgets('search filters settings categories and quick toggles', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsPage()));

    await tester.tap(find.byTooltip('Search settings'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'gapless');
    await tester.pumpAndSettle();

    expect(find.text('Gapless playback'), findsOneWidget);
    expect(find.text('Playback'), findsOneWidget);
    expect(find.text('Notifications'), findsNothing);
  });

  testWidgets('playback and media quality subpages persist changes', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsPage()));

    final playbackRow = find.text('Playback');
    await tester.ensureVisible(playbackRow);
    await tester.tap(playbackRow);
    await tester.pumpAndSettle();

    expect(find.text('Gapless playback'), findsOneWidget);
    await tester.tap(find.text('Gapless playback'));
    await tester.pumpAndSettle();
    expect(SettingsController.instance.gaplessPlayback, isFalse);

    await tester.pageBack();
    await tester.pumpAndSettle();

    final qualityRow = find.text('Media quality');
    await tester.ensureVisible(qualityRow);
    await tester.tap(qualityRow);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Very high'), 150);
    await tester.tap(find.text('Very high').first);
    await tester.pumpAndSettle();
    expect(SettingsController.instance.wifiQuality, AudioQuality.veryHigh);
  });

  testWidgets('data saving page clears cache', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsPage()));

    final dataRow = find.text('Data saving and offline');
    await tester.ensureVisible(dataRow);
    await tester.tap(dataRow);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Clear cache'), 200);
    expect(find.text('184 MB'), findsOneWidget);
    await tester.tap(find.text('Clear cache'));
    await tester.pumpAndSettle();

    expect(find.text('0 MB'), findsOneWidget);
    expect(SettingsController.instance.cacheSizeMb, 0);
  });

  testWidgets('Go Premium navigates to PremiumPage', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsPage()));

    await tester.tap(find.text('Go Premium'));
    await tester.pumpAndSettle();

    expect(find.text('Your Premium'), findsAtLeastNWidgets(1));
  });
}
