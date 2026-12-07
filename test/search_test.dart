import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotify_proj/search.dart';

void main() {
  testWidgets('filters songs as the search query changes', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SearchPage())),
    );

    await tester.enterText(find.byType(TextField), 'drake');
    await tester.pump();

    expect(find.text('God\'s Plan'), findsOneWidget);
    expect(find.text('First Class'), findsNothing);

    await tester.enterText(find.byType(TextField), 'can\'t');
    await tester.pump();

    expect(find.text('The Man Who Can\'t Be Moved'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();

    expect(find.text('Playlists you can watch'), findsOneWidget);
  });

  testWidgets('camera button shows the QR scanner placeholder', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SearchPage())),
    );

    await tester.tap(find.byTooltip('Scan QR code'));
    await tester.pumpAndSettle();

    expect(find.text('Scan QR codes'), findsOneWidget);
    expect(find.byIcon(Icons.qr_code_scanner), findsOneWidget);
    expect(
      find.textContaining('Camera access is not enabled yet.'),
      findsOneWidget,
    );
  });
}
