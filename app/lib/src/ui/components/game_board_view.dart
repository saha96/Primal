import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';
import '../../theme/primal_colors.dart';
import '../rendering/tile_painter.dart';

/// Interactive Game Board View rendering the NxM grid of tiles with holes.
/// Contained in a rounded square frosted glass panel with 3D depth and subtle grid dividers.
class GameBoardView extends StatelessWidget {
  final Board board;
  final int? activePrimeIndex;
  final double pulsePhase;
  final Set<String> bloomingCellKeys; // "x,y" keys
  final String? softThunkCellKey; // "x,y" key of rejected tap
  final bool mathMode;
  final bool colorblindMode;
  final void Function(int x, int y) onCellTap;

  const GameBoardView({
    super.key,
    required this.board,
    this.activePrimeIndex,
    this.pulsePhase = 0.0,
    this.bloomingCellKeys = const {},
    this.softThunkCellKey,
    this.mathMode = false,
    this.colorblindMode = false,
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
              final cellSpacing = 6.0;
              final totalSpacingX = cellSpacing * (board.width - 1);
              final totalSpacingY = cellSpacing * (board.height - 1);
              final cellWidth =
                  (constraints.maxWidth - totalSpacingX) / board.width;
              final cellHeight =
                  (constraints.maxHeight - totalSpacingY) / board.height;
              final cellSize = cellWidth < cellHeight ? cellWidth : cellHeight;

              return GridView.builder(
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
                          color: tile == null
                              ? const Color(0x1A8CB4FF)
                              : const Color(0x14FFFFFF),
                          width: 1,
                        ),
                      ),
                      child: tile == null
                          ? const SizedBox.shrink()
                          : CustomPaint(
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
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
