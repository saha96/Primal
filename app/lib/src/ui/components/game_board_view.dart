import 'dart:math' as math;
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
  final String? softThunkCellKey; // "x,y" key of rejected tap
  final (int, int)? ftueTarget; // (x, y) target for ghost-finger spotlight
  final (int, int)? idleHintTarget; // (x, y) target for 7s idle hint
  final List<FloatingPointText> floatingTexts;
  final bool mathMode;
  final bool colorblindMode;
  final BoardVfxManager? vfxManager;
  final void Function(int x, int y) onCellTap;

  const GameBoardView({
    super.key,
    required this.board,
    this.activePrimeIndex,
    this.pulsePhase = 0.0,
    this.bloomingCellKeys = const {},
    this.softThunkCellKey,
    this.ftueTarget,
    this.idleHintTarget,
    this.floatingTexts = const [],
    this.mathMode = false,
    this.colorblindMode = false,
    this.vfxManager,
    required this.onCellTap,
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
              final cellWidth =
                  (constraints.maxWidth - totalSpacingX) / board.width;
              final cellHeight =
                  (constraints.maxHeight - totalSpacingY) / board.height;
              final cellSize = cellWidth < cellHeight ? cellWidth : cellHeight;

              return Stack(
                fit: StackFit.expand,
                children: [
                  // Base Grid Layer
                  GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: board.width,
                      crossAxisSpacing: cellSpacing,
                      mainAxisSpacing: cellSpacing,
                      childAspectRatio: 1.0,
                    ),
                    itemCount: board.width * board.height,
                    itemBuilder: (context, index) {
                      final x = index % board.width;
                      final y = index ~/ board.width;
                      final cellKey = '$x,$y';
                      final tile = board.get(x, y);
                      final isBlooming = bloomingCellKeys.contains(cellKey);
                      final isSoftThunk = softThunkCellKey == cellKey;

                      // FTUE Spotlight: dim other cells if FTUE is active
                      final isFtueTarget =
                          ftueTarget != null && ftueTarget == (x, y);
                      final isDimmedByFtue =
                          ftueTarget != null && !isFtueTarget;

                      // Idle Hint spotlight
                      final isIdleHint =
                          idleHintTarget != null && idleHintTarget == (x, y);

                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onCellTap(x, y),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          transform: isSoftThunk
                              ? Matrix4.translationValues(3.0, 0.0, 0.0)
                              : Matrix4.identity(),
                          decoration: BoxDecoration(
                            color: tile == null
                                ? const Color(0x240A1028)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isFtueTarget
                                  ? const Color(0xFF00E5FF)
                                  : (isIdleHint
                                      ? const Color(0xFFFFD54F)
                                      : (tile == null
                                          ? const Color(0x1A8CB4FF)
                                          : const Color(0x14FFFFFF))),
                              width: (isFtueTarget || isIdleHint) ? 2.5 : 1.0,
                            ),
                            boxShadow: [
                              if (isFtueTarget)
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
                            opacity: isDimmedByFtue ? 0.35 : 1.0,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                if (tile != null)
                                  CustomPaint(
                                    size: Size(cellSize, cellSize),
                                    painter: TilePainter(
                                      tile: tile,
                                      activePrimeIndex: activePrimeIndex,
                                      pulsePhase: pulsePhase,
                                      isBlooming: isBlooming,
                                      mathMode: mathMode,
                                      colorblindMode: colorblindMode,
                                    ),
                                  ),

                                // Ghost Finger pointer on FTUE target
                                if (isFtueTarget)
                                  Transform.translate(
                                    offset: Offset(0,
                                        4.0 * math.sin(pulsePhase * math.pi)),
                                    child: const Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.touch_app_rounded,
                                          size: 34,
                                          color: Color(0xFF00E5FF),
                                          shadows: [
                                            Shadow(
                                              color: Color(0xFF00E5FF),
                                              blurRadius: 12,
                                            ),
                                            Shadow(
                                              color: Colors.black,
                                              blurRadius: 4,
                                              offset: Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          'TAP',
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                            letterSpacing: 0.5,
                                            shadows: [
                                              Shadow(
                                                color: Colors.black,
                                                blurRadius: 4,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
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
                                contagionBeams: vfxManager!.contagionBeams,
                                boardWidth: board.width,
                                boardHeight: board.height,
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
