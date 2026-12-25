import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../ui/joystick.dart';
import 'arcade_engine.dart';
import 'arcade_painter.dart';
import 'game_engine.dart';
import 'vec2.dart';

class ArcadePage extends StatefulWidget {
  const ArcadePage({super.key, required this.mode});

  final ArcadeMode mode;

  @override
  State<ArcadePage> createState() => _ArcadePageState();
}

class _ArcadePageState extends State<ArcadePage>
    with SingleTickerProviderStateMixin {
  late final ArcadeEngine _engine;
  late final Ticker _ticker;
  Duration? _lastElapsed;
  Vec2 _input = Vec2.zero;
  Vec2 _aimInput = Vec2.zero;
  bool _superRequested = false;

  @override
  void initState() {
    super.initState();
    _engine = ArcadeEngine(mode: widget.mode);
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
    _engine.update(
      dt,
      _input,
      _aimInput.length > 0.2,
      aimInput: _aimInput,
      superRequested: _superRequested,
    );
    _superRequested = false;
    if (mounted) {
      setState(() {});
    }
  }

  String _statusText() {
    switch (widget.mode) {
      case ArcadeMode.survivorSolo:
      case ArcadeMode.survivorDuo:
      case ArcadeMode.survivorTrio:
      case ArcadeMode.duel:
        return 'Vivants : ${_engine.aliveCount}';
      case ArcadeMode.gemGrab:
        return 'Gemmes : ${_engine.blueScore.toInt()} / ${_engine.redScore.toInt()}';
      case ArcadeMode.prime:
        return 'Orbes : ${_engine.blueScore.toInt()} / ${_engine.redScore.toInt()}';
      case ArcadeMode.bounty:
        return 'Primes : ${_engine.blueScore.toInt()} / ${_engine.redScore.toInt()}';
      case ArcadeMode.heist:
        return 'Coffres : ${_engine.blueScore.toInt()} / ${_engine.redScore.toInt()}';
      case ArcadeMode.hotZone:
        return 'Zone : ${_engine.blueScore.toInt()} / ${_engine.redScore.toInt()}';
      case ArcadeMode.siege:
        return 'Tourelle : ${_engine.turretHealth ?? 0} PV';
    }
  }

  @override
  Widget build(BuildContext context) {
    final player = _engine.player;
    return Scaffold(
      appBar: AppBar(title: Text('${widget.mode.label} hors connexion')),
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_statusText()),
                    Text('${_engine.timeLeft.ceil()} s'),
                  ],
                ),
              ),
              LinearProgressIndicator(value: player.health / player.maxHealth),
              Expanded(
                child: CustomPaint(
                  painter: ArcadePainter(engine: _engine),
                  child: const SizedBox.expand(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Joystick(
                      color: Colors.blue,
                      label: 'Déplacement',
                      icon: Icons.directions_run,
                      onChanged: (value) => _input = value,
                    ),
                    Joystick(
                      color: Colors.red,
                      label: 'Viser / Tirer',
                      icon: Icons.gps_fixed,
                      onChanged: (value) => _aimInput = value,
                    ),
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.yellow,
                          foregroundColor: Colors.black,
                        ),
                        onPressed: _engine.superCooldown <= 0
                            ? () => setState(() => _superRequested = true)
                            : null,
                        child: const Text('SUPER'),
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
                    _engine.resultMessage ?? 'Partie terminée',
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
