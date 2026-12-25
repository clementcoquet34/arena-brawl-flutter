import 'package:arena_brawl_flutter/src/lobby/lobby_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Le lobby s’affiche', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LobbyPage()));

    expect(find.text('Arena Brawl'), findsOneWidget);
    expect(find.text('Changer de héros'), findsOneWidget);
  });
}
