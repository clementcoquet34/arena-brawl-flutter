import 'package:flutter/material.dart';

import 'arcade_engine.dart';
import 'arcade_page.dart';

class SurvivorPage extends StatelessWidget {
  const SurvivorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ArcadePage(mode: ArcadeMode.survivorSolo);
  }
}
