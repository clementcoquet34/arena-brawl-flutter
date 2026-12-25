import 'package:flutter/material.dart';

import 'src/lobby/lobby_page.dart';

void main() => runApp(const ArenaBrawlApp());

class ArenaBrawlApp extends StatelessWidget {
  const ArenaBrawlApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arena Brawl',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF2A33C)),
        scaffoldBackgroundColor: const Color(0xFFFFF4E0),
      ),
      home: const LobbyPage(),
    );
  }
}
