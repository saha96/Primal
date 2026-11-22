import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';
import '../../theme/primal_colors.dart';
import '../animation/board_vfx_manager.dart';
import '../rendering/board_vfx_painter.dart';
import '../rendering/tile_painter.dart';

class FloatingPointText {
  final String text;
  final Color color;
  final int gridX;
  final int gridY;
  final double createdAtSeconds;

  const FloatingPointText({
    required this.text,
    required this.color,
    required this.gridX,
    required this.gridY,
    required this.createdAtSeconds,
  });
}

/// Interactive Game Board View rendering the NxM grid of tiles with holes,
/// Ghost-Finger FTUE onboarding pointer, Idle Hint spotlights,
/// and live visual effects overlay (projectile sparks, detonations, contagion beams).
class GameBoardView extends StatelessWidget {
  final Board board;
  final int? activePrimeIndex;
  final double pulsePhase;
  final Set<String> bloomingCellKeys; // "x,y" keys
  final Map<String, int> absorbingPrimes; // "x,y" -> primeIndex being absorbed
  final String? softThunkCellKey; // "x,y" key of rejected tap
  final (int, int)? ftueTarget; // (x, y) target for ghost-finger spotlight
  final (int, int)? idleHintTarget; // (x, y) target for 7s idle hint
  final List<FloatingPointText> floatingTexts;
  final bool mathMode;
  final bool colorblindMode;
  final BoardVfxManager? vfxManager;
  final Offset? laserOriginOverride;
  final void Function(int x, int y) onCellTap;
  final void Function(int? x, int? y)? onHoverCell;

  const GameBoardView({
    super.key,
    required this.board,
    this.activePrimeIndex,
    this.pulsePhase = 0.0,
    this.bloomingCellKeys = const {},
    this.absorbingPrimes = const {},
    this.softThunkCellKey,
    this.ftueTarget,
    this.idleHintTarget,
    this.floatingTexts = const [],
    this.mathMode = false,
    this.colorblindMode = false,
    this.vfxManager,
    this.laserOriginOverride,
    required this.onCellTap,
    this.onHoverCell,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AspectRatio(
        aspectRatio: board.width / board.height,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: PrimalColors.glassPanel,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: PrimalColors.glassBorder,
              width: 1.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x73000000),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              const cellSpacing = 6.0;
              final totalSpacingX = cellSpacing * (board.width - 1);
              final totalSpacingY = cellSpacing * (board.height - 1);
              final rawCellWidth =
                  (constraints.maxWidth - totalSpacingX) / board.width;
              final rawCellHeight =
                  (constraints.maxHeight - totalSpacingY) / board.height;
              final rawSize =
                  rawCellWidth < rawCellHeight ? rawCellWidth : rawCellHeight;
              // Guard min/max cell size (min 44.0dp touch accessibility, max 92.0dp)
              final cellSize = rawSize.clamp(44.0, 92.0);

              final totalWidth = cellSize * board.width + totalSpacingX;
              final totalHeight = cellSize * board.height + totalSpacingY;

              (int, int)? resolveCell(Offset pos) {
                if (pos.dx < 0 ||
                    pos.dx >= totalWidth ||
                    pos.dy < 0 ||
                    pos.dy >= totalHeight) {
                  return null;
                }
                final gx = (pos.dx / (cellSize + cellSpacing)).floor();
                final gy = (pos.dy / (cellSize + cellSpacing)).floor();
                if (gx >= 0 &&
                    gx < board.width &&
                    gy >= 0 &&
                    gy < board.height) {
                  final cellLocalX = pos.dx - gx * (cellSize + cellSpacing);
                  final cellLocalY = pos.dy - gy * (cellSize + cellSpacing);
                  if (cellLocalX <= cellSize && cellLocalY <= cellSize) {
                    return (gx, gy);
                  }
                }
                return null;
              }

              return Center(
                child: SizedBox(
                  width: totalWidth,
                  height: totalHeight,
                  child: MouseRegion(
                    onHover: (event) {
                      final cell = resolveCell(event.localPosition);
                      if (cell != null) {
                        onHoverCell?.call(cell.$1, cell.$2);
                      } else {
                        onHoverCell?.call(null, null);
                      }
                    },
                    onExit: (_) => onHoverCell?.call(null, null),
                    child: Listener(
                      onPointerMove: (event) {
                        final cell = resolveCell(event.localPosition);
                        if (cell != null) {
                          onHoverCell?.call(cell.$1, cell.$2);
                        }
                      },
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Base Grid Layer: Rendered deterministically at exact pixel coordinates
                          for (int y = 0; y < board.height; y++)
                            for (int x = 0; x < board.width; x++)
                              Positioned(
                                left: x * (cellSize + cellSpacing),
                                top: y * (cellSize + cellSpacing),
                                width: cellSize,
                                height: cellSize,
                                child: Builder(
                                  builder: (context) {
                                    final cellKey = '$x,$y';
                                    final tile = board.get(x, y);
                                    final isBlooming =
                                        bloomingCellKeys.contains(cellKey);
                                    final absorbingPrime = absorbingPrimes[cellKey];
                                    final isSoftThunk =
                                        softThunkCellKey == cellKey;

                                    // FTUE Spotlight: dim other cells if FTUE is active
                                    final isFtueTarget = ftueTarget != null &&
                                        ftueTarget == (x, y);
                                    final isDimmedByFtue =
                                        ftueTarget != null && !isFtueTarget;

                                    // Idle Hint spotlight
                                    final isIdleHint = idleHintTarget != null &&
                                        idleHintTarget == (x, y);

                                    final String semanticsLabel = tile == null
                                        ? 'Empty cell at row ${y + 1}, column ${x + 1}'
                                        : tile.isStoneBlocker
                                            ? 'Stone blocker at row ${y + 1}, column ${x + 1}'
                                            : tile.isFrozen
                                                ? 'Frozen tile with ${tile.iceLayers} ice layers, factors ${tile.primeIndices.map((p) => PrimePool.getPrime(p)).join(", ")} at row ${y + 1}, column ${x + 1}'
                                                : 'Tile with value ${tile.value}, factors ${tile.primeIndices.map((p) => PrimePool.getPrime(p)).join(", ")} at row ${y + 1}, column ${x + 1}';

                                    return Semantics(
                                      label: semanticsLabel,
                                      button: tile != null,
                                      child: GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () => onCellTap(x, y),
                                        child: AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 140),
                                          transform: isBlooming
                                              ? Matrix4.diagonal3Values(
                                                  1.18, 1.18, 1.0)
                                              : (isSoftThunk
                                                  ? Matrix4.translationValues(
                                                      3.0, 0.0, 0.0)
                                                  : Matrix4.identity()),
                                          decoration: BoxDecoration(
                                            color: tile == null
                                                ? const Color(0x240A1028)
                                                : (absorbingPrime != null
                                                    ? PrimalColors.getPrimeColor(
                                                            absorbingPrime)
                                                        .withAlpha(50)
                                                    : (isBlooming
                                                        ? const Color(0x33FFD54F)
                                                        : Colors.transparent)),
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            border: Border.all(
                                              color: absorbingPrime != null
                                                  ? PrimalColors.getPrimeColor(
                                                      absorbingPrime)
                                                  : (isBlooming
                                                      ? const Color(0xFFFFD54F)
                                                      : (isFtueTarget
                                                          ? const Color(
                                                              0xFF00E5FF)
                                                          : (isIdleHint
                                                              ? const Color(
                                                                  0xFFFFD54F)
                                                              : (tile == null
                                                                  ? const Color(
                                                                      0x1A8CB4FF)
                                                                  : const Color(
                                                                      0x14FFFFFF))))),
                                              width: (isBlooming ||
                                                      absorbingPrime != null)
                                                  ? 3.0
                                                  : ((isFtueTarget || isIdleHint)
                                                      ? 2.5
                                                      : 1.0),
                                            ),
                                            boxShadow: [
                                              if (absorbingPrime != null)
                                                BoxShadow(
                                                  color:
                                                      PrimalColors.getPrimeColor(
                                                              absorbingPrime)
                                                          .withAlpha(200),
                                                  blurRadius: 22,
                                                  spreadRadius: 4,
                                                )
                                              else if (isBlooming)
                                                const BoxShadow(
                                                  color: Color(0xCCFFD54F),
                                                  blurRadius: 20,
                                                  spreadRadius: 3,
                                                )
                                              else if (isFtueTarget)
                                                const BoxShadow(
                                                  color: Color(0x8000E5FF),
                                                  blurRadius: 12,
                                                  spreadRadius: 2,
                                                )
                                              else if (isIdleHint)
                                                const BoxShadow(
                                                  color: Color(0x80FFD54F),
                                                  blurRadius: 10,
                                                  spreadRadius: 1,
                                                ),
                                            ],
                                          ),
                                          child: Opacity(
                                            opacity:
                                                isDimmedByFtue ? 0.35 : 1.0,
                                            child: Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                if (tile != null)
                                                  CustomPaint(
                                                    size: Size(
                                                        cellSize, cellSize),
                                                    painter: TilePainter(
                                                      tile: tile,
                                                      activePrimeIndex:
                                                          activePrimeIndex,
                                                      absorbingPrimeIndex:
                                                          absorbingPrime,
                                                      pulsePhase: pulsePhase,
                                                      isBlooming: isBlooming,
                                                      mathMode: mathMode,
                                                      colorblindMode:
                                                          colorblindMode,
                                                      textDirection:
                                                          Directionality.of(
                                                              context),
                                                    ),
                                                  ),

                                                // Elegant pulsating ripple indicator on FTUE target
                                                if (isFtueTarget)
                                                  _FtueRippleIndicator(
                                                    pulsePhase: pulsePhase,
                                                    cellSize: cellSize,
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),

                          // Interactive VFX Overlay Layer (Projectiles, Detonations, Contagion Beams)
                          if (vfxManager != null)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: AnimatedBuilder(
                                  animation: vfxManager!,
                                  builder: (context, _) {
                                    return CustomPaint(
                                      painter: BoardVfxPainter(
                                        projectiles: vfxManager!.projectiles,
                                        explosions: vfxManager!.explosions,
                                        blastWaves: vfxManager!.blastWaves,
                                        contagionBeams:
                                            vfxManager!.contagionBeams,
                                        celebrations: vfxManager!.celebrations,
                                        boardWidth: board.width,
                                        boardHeight: board.height,
                                        targetedX: vfxManager!.targetedX,
                                        targetedY: vfxManager!.targetedY,
                                        isTargetValid:
                                            vfxManager!.isTargetValid,
                                        targetedPrimeIndex:
                                            vfxManager!.targetedPrimeIndex,
                                        laserPulse: vfxManager!.laserPulse,
                                        pulsePhase: pulsePhase,
                                        cellSizeOverride: cellSize,
                                        laserOriginOverride: laserOriginOverride,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),

                          // Dynamic Floating 3D Text Overlay
                          for (final item in floatingTexts)
                            _buildFloatingText(
                                item, constraints, cellSize, cellSpacing),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingText(
    FloatingPointText item,
    BoxConstraints constraints,
    double cellSize,
    double cellSpacing,
  ) {
    final cellX = item.gridX * (cellSize + cellSpacing) + cellSize / 2;
    final cellY = item.gridY * (cellSize + cellSpacing) + cellSize / 2;

    return Positioned(
      left: cellX - 40,
      top: cellY - 30,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, val, child) {
            return Transform.translate(
              offset: Offset(0, -32.0 * val),
              child: Opacity(
                opacity: (1.0 - val).clamp(0.0, 1.0),
                child: child,
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(160),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: item.color, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: item.color.withAlpha(120),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Text(
              item.text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: item.color,
                shadows: const [
                  Shadow(
                    color: Colors.black,
                    blurRadius: 3,
                    offset: Offset(0, 1),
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

class _FtueRippleIndicator extends StatelessWidget {
  final double pulsePhase;
  final double cellSize;

  const _FtueRippleIndicator({
    required this.pulsePhase,
    required this.cellSize,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: SizedBox(
          width: cellSize,
          height: cellSize,
          child: CustomPaint(
            painter: _FtueRipplePainter(pulsePhase: pulsePhase),
          ),
        ),
      ),
    );
  }
}

class _FtueRipplePainter extends CustomPainter {
  final double pulsePhase;

  _FtueRipplePainter({required this.pulsePhase});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final radius = size.width * 0.44;

    // Expanding outer wave
    final wave1 = (pulsePhase % 1.0);
    final waveRadius1 = radius * (0.55 + 0.5 * wave1);
    final waveAlpha1 = ((1.0 - wave1) * 210).toInt().clamp(0, 255);
    final wavePaint1 = Paint()
      ..color = const Color(0xFF00E5FF).withAlpha(waveAlpha1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawCircle(Offset(cx, cy), waveRadius1, wavePaint1);

    // Inner glowing ring
    final innerRadius = radius * 0.70;
    final innerPaint = Paint()
      ..color = const Color(0xFF80D8FF).withAlpha(190)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawCircle(Offset(cx, cy), innerRadius, innerPaint);

    // Subtle soft touch beacon dot in center
    final dotPaint = Paint()
      ..color = Colors.white
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawCircle(Offset(cx, cy), 4.5, dotPaint);

    final auraPaint = Paint()
      ..color = const Color(0xFF00E5FF).withAlpha(120)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(Offset(cx, cy), 9.0, auraPaint);
  }

  @override
  bool shouldRepaint(covariant _FtueRipplePainter oldDelegate) =>
      oldDelegate.pulsePhase != pulsePhase;
}
