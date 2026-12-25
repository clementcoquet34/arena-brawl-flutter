import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../ui/joystick.dart';
import 'arena_painter.dart';
import 'game_engine.dart';
import 'vec2.dart';

class BrawlBallPage extends StatefulWidget {
  const BrawlBallPage({super.key});

  @override
  State<BrawlBallPage> createState() => _BrawlBallPageState();
}

class _BrawlBallPageState extends State<BrawlBallPage>
    with SingleTickerProviderStateMixin {
  late final GameEngine _engine;
  late final Ticker _ticker;
  Duration? _lastElapsed;
  Vec2 _input = Vec2.zero;
  bool _shootRequested = false;

  @override
  void initState() {
    super.initState();
    _engine = GameEngine();
    _ticker = Ticker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final dt = _lastElapsed == null
        ? 0.0
        : (elapsed - _lastElapsed!).inMilliseconds / 1000;
    _lastElapsed = elapsed;
    _engine.update(dt, _input, _shootRequested);
    _shootRequested = false;
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Brawl Ball hors connexion')),
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Bleu ${_engine.blueScore}'),
                    Text('${_engine.timeLeft.ceil()} s'),
                    Text('Rouge ${_engine.redScore}'),
                  ],
                ),
              ),
              LinearProgressIndicator(
                value: _engine.timeLeft / GameEngine.matchDuration,
              ),
              Expanded(
                child: CustomPaint(
                  painter: ArenaPainter(engine: _engine),
                  child: const SizedBox.expand(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Joystick(onChanged: (value) => _input = value),
                    SizedBox(
                      width: 100,
                      height: 100,
                      child: ElevatedButton(
                        onPressed: () => setState(() => _shootRequested = true),
                        child: const Text('Tirer'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_engine.phase == GamePhase.finished) _buildResult(),
        ],
      ),
    );
  }

  Widget _buildResult() {
    final winner = _engine.winner;
    final message = winner == null
        ? 'Égalité'
        : winner == Team.blue
        ? 'Victoire !'
        : 'Défaite';
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        child: Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => setState(_engine.reset),
                    child: const Text('Rejouer'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Retour au lobby'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
