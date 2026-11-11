import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';

void main() {
  runApp(const PrimalApp());
}

class PrimalApp extends StatelessWidget {
  const PrimalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Primal: Factor Chain',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF38BDF8),
          surface: Color(0xFF1E293B),
        ),
      ),
      home: const PrototypeGameScreen(),
    );
  }
}

class PrototypeGameScreen extends StatefulWidget {
  const PrototypeGameScreen({super.key});

  @override
  State<PrototypeGameScreen> createState() => _PrototypeGameScreenState();
}

class _PrototypeGameScreenState extends State<PrototypeGameScreen> {
  late GameState _state;
  bool _mathMode = false;
  String _lastEventText = 'Tap a tile containing the active prime to chain!';

  @override
  void initState() {
    super.initState();
    _resetGame();
  }

  void _resetGame() {
    // Generate a sample 6x6 test puzzle board
    var board = Board(width: 6, height: 6);

    // Populate strategic initial clusters
    board = board.set(1, 1, Tile(const [0, 1])); // 2 x 3 = 6
    board = board.set(2, 1, Tile(const [0, 0])); // 2 x 2 = 4
    board = board.set(3, 1, Tile(const [1, 2])); // 3 x 5 = 15

    board = board.set(1, 2, Tile(const [0, 1, 2])); // 2 x 3 x 5 = 30
    board = board.set(2, 2, Tile(const [0, 0, 1])); // 2 x 2 x 3 = 12
    board = board.set(3, 2, Tile(const [0, 2])); // 2 x 5 = 10

    board = board.set(2, 3, Tile(const [1, 1])); // 3 x 3 = 9
    board = board.set(3, 3, Tile(const [0, 1])); // 2 x 3 = 6

    setState(() {
      _state = GameState(
        board: board,
        shotQueue: const [0, 1, 0, 2, 1, 0, 0], // Primes: 2, 3, 2, 5, ...
        shotsRemaining: 15,
        score: 0,
        maxChain: 0,
      );
      _lastEventText =
          'Active shot: Prime ${PrimePool.getPrime(_state.currentShot)}';
    });
  }

  void _handleCellTap(int x, int y) {
    if (_state.isWon || _state.isGameOver) return;

    final result = step(_state, FireAction(x, y));
    setState(() {
      _state = result.nextState;

      // Summarize events
      final chords = result.events.whereType<ChordWaveEvent>().toList();
      final pops = result.events.whereType<CrystalPoppedEvent>().toList();
      if (chords.isNotEmpty) {
        _lastEventText =
            '🎵 Chord Wave! ${chords.first.distinctPrimeIndices.length} Primes · ${chords.first.multiplier}x Multiplier!';
      } else if (pops.isNotEmpty) {
        _lastEventText =
            '💥 Cascade! ${pops.length} crystals popped in ${_state.maxChain} waves!';
      } else if (result.events.whereType<TileDividedEvent>().isNotEmpty) {
        _lastEventText = 'Segment divided!';
      } else if (result.events.whereType<ActionRejectedEvent>().isNotEmpty) {
        _lastEventText =
            'Soft thunk: Target lacks active prime (no shot consumed).';
      }

      if (_state.isWon) {
        _lastEventText = '🎉 VICTORY! Board completely cleared!';
      } else if (_state.isGameOver) {
        _lastEventText = '💀 Game Over: Shot budget exhausted.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final activePrimeVal = _state.shotQueue.isNotEmpty
        ? PrimePool.getPrime(_state.currentShot)
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'PRIMAL · FACTOR CHAIN',
          style: TextStyle(
              fontWeight: FontWeight.bold, letterSpacing: 1.2, fontSize: 16),
        ),
        actions: [
          Row(
            children: [
              const Text('Math Mode', style: TextStyle(fontSize: 12)),
              Switch(
                value: _mathMode,
                onChanged: (v) => setState(() => _mathMode = v),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetGame,
            tooltip: 'Restart Level',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header: Stats
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _StatBadge(label: 'SCORE', value: '${_state.score}'),
                  _StatBadge(label: 'SHOTS', value: '${_state.shotsRemaining}'),
                  _StatBadge(label: 'MAX CHAIN', value: '${_state.maxChain}x'),
                  _StatBadge(
                    label: 'STATUS',
                    value: _state.isWon
                        ? 'WON'
                        : (_state.isGameOver ? 'LOST' : 'ACTIVE'),
                    color: _state.isWon
                        ? Colors.greenAccent
                        : (_state.isGameOver
                            ? Colors.redAccent
                            : Colors.lightBlueAccent),
                  ),
                ],
              ),
            ),

            // Live event banner
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white12),
              ),
              child: Center(
                child: Text(
                  _lastEventText,
                  style:
                      const TextStyle(fontSize: 13, color: Colors.amberAccent),
                ),
              ),
            ),

            // Interactive Board Grid
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1.0,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF020617),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: _state.board.width,
                          crossAxisSpacing: 6,
                          mainAxisSpacing: 6,
                        ),
                        itemCount: _state.board.width * _state.board.height,
                        itemBuilder: (context, index) {
                          final x = index % _state.board.width;
                          final y = index ~/ _state.board.width;
                          final tile = _state.board.get(x, y);

                          return GestureDetector(
                            onTap: () => _handleCellTap(x, y),
                            child: tile == null
                                ? Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white.withAlpha(5),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  )
                                : CustomPaint(
                                    painter: TileRingPainter(
                                      tile: tile,
                                      mathMode: _mathMode,
                                    ),
                                  ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Shot Queue Bar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFF1E293B),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Row(
                children: [
                  const Text(
                    'ACTIVE SHOT:',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Colors.white70),
                  ),
                  const SizedBox(width: 12),
                  if (activePrimeVal != null)
                    _ShotOrb(
                      primeIndex: _state.currentShot,
                      primeValue: activePrimeVal,
                      isCurrent: true,
                    ),
                  const SizedBox(width: 16),
                  const Text('NEXT:',
                      style: TextStyle(fontSize: 12, color: Colors.white38)),
                  const SizedBox(width: 8),
                  for (int i = 1;
                      i <= 2 && i < _state.shotQueue.length;
                      i++) ...[
                    _ShotOrb(
                      primeIndex: _state.shotQueue[i],
                      primeValue: PrimePool.getPrime(_state.shotQueue[i]),
                      isCurrent: false,
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _StatBadge({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 10,
                color: Colors.white38,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(value,
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color ?? Colors.white)),
      ],
    );
  }
}

class _ShotOrb extends StatelessWidget {
  final int primeIndex;
  final int primeValue;
  final bool isCurrent;

  const _ShotOrb({
    required this.primeIndex,
    required this.primeValue,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context) {
    final color = getPrimeColor(primeIndex);
    final size = isCurrent ? 44.0 : 32.0;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withAlpha(40),
        shape: BoxShape.circle,
        border: Border.all(color: color, width: isCurrent ? 2.5 : 1.5),
        boxShadow: isCurrent
            ? [
                BoxShadow(
                    color: color.withAlpha(120),
                    blurRadius: 10,
                    spreadRadius: 1)
              ]
            : null,
      ),
      child: Center(
        child: Text(
          '$primeValue',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: isCurrent ? 18 : 13,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

/// Colorblind-safe palette for active primes
Color getPrimeColor(int primeIndex) {
  const palette = [
    Color(0xFF00E5FF), // 2: Cyan
    Color(0xFFFFD600), // 3: Amber Gold
    Color(0xFFD500F9), // 5: Magenta Violet
    Color(0xFF00E676), // 7: Emerald Green
    Color(0xFFFF3D00), // 11: Coral Red
    Color(0xFF7C4DFF), // 13: Deep Purple
    Color(0xFFFF6D00), // 17: Neon Orange
    Color(0xFF00B0FF), // 19: Light Blue
  ];
  return palette[primeIndex % palette.length];
}

/// CustomPainter rendering circular ring arc segments per prime factor
class TileRingPainter extends CustomPainter {
  final Tile tile;
  final bool mathMode;

  TileRingPainter({required this.tile, required this.mathMode});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;
    final strokeWidth = size.width * 0.22;

    final rect =
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);
    final segmentCount = tile.segmentCount;
    const gapAngle = 0.08; // Radians spacing between segments

    if (segmentCount == 0) return;

    const sweepTotal = 2 * math.pi;
    final sweepPerSegment =
        (sweepTotal - (segmentCount * gapAngle)) / segmentCount;

    double currentAngle = -math.pi / 2;

    for (int i = 0; i < segmentCount; i++) {
      final primeIdx = tile.primeIndices[i];
      final color = getPrimeColor(primeIdx);

      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, currentAngle, sweepPerSegment, false, paint);
      currentAngle += sweepPerSegment + gapAngle;
    }

    // Math Mode or Value Overlay
    if (mathMode) {
      final textSpan = TextSpan(
        text: '${tile.value}',
        style: TextStyle(
          color: Colors.white,
          fontSize: size.width * 0.32,
          fontWeight: FontWeight.bold,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(center.dx - textPainter.width / 2,
            center.dy - textPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant TileRingPainter oldDelegate) {
    return oldDelegate.tile != tile || oldDelegate.mathMode != mathMode;
  }
}
