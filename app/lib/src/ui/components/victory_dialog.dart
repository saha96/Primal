import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/primal_typography.dart';
import 'tactile_3d_button.dart';

/// Celebratory, high-juice Level Victory Dialog.
/// Features 3D golden trophy, animated star rating, confetti burst,
/// and tactile 3D beveled pushable action buttons.
class VictoryDialog extends StatefulWidget {
  final int stage;
  final int score;
  final int maxChain;
  final int stars;
  final VoidCallback onNextStage;
  final VoidCallback onReplay;
  final VoidCallback? onShare;

  const VictoryDialog({
    super.key,
    required this.stage,
    required this.score,
    required this.maxChain,
    this.stars = 3,
    required this.onNextStage,
    required this.onReplay,
    this.onShare,
  });

  @override
  State<VictoryDialog> createState() => _VictoryDialogState();
}

class _VictoryDialogState extends State<VictoryDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _trophyBounce;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
    );

    _trophyBounce = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.1, 0.8, curve: Curves.elasticOut),
      ),
    );

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: AnimatedBuilder(
        animation: _animController,
        builder: (context, _) {
          return Transform.scale(
            scale: _scaleAnimation.value.clamp(0.01, 1.0),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 380),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: const Color(0x66FFD54F),
                  width: 1.5,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x66FFB300),
                    blurRadius: 32,
                    offset: Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Color(0xD2000000),
                    blurRadius: 40,
                    offset: Offset(0, 16),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Stack(
                  children: [
                    // Ambient confetti & star sparkle particle layer
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _ConfettiSparklePainter(
                          progress: _animController.value,
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 3D Bouncing Golden Trophy
                          Transform.scale(
                            scale: _trophyBounce.value.clamp(0.01, 1.15),
                            child: _buildTrophyBadge(),
                          ),
                          const SizedBox(height: 16),

                          // Celebratory Title
                          const Text(
                            'STAGE CLEARED',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                              color: Color(0xFFFFD54F),
                              shadows: [
                                Shadow(
                                  color: Color(0xAAFFB300),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),

                          Text(
                            'Harmonic cascade complete!',
                            style: PrimalTypography.bodyMedium.copyWith(
                              color: const Color(0xFF94A3B8),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // 3-Star Rating Slam
                          _buildStarRating(),
                          const SizedBox(height: 20),

                          // Performance Metrics Cards
                          _buildMetricsRow(),
                          const SizedBox(height: 24),

                          // Action Buttons: 3D Tactile Replay & Next Stage
                          _buildActionButtons(),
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
    );
  }

  Widget _buildTrophyBadge() {
    return Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [
            Color(0xFFFFE082),
            Color(0xFFFFB300),
            Color(0xFFFF6F00),
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x88FFB300),
            blurRadius: 24,
            spreadRadius: 2,
            offset: Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.white, width: 2.5),
      ),
      child: const Center(
        child: Icon(
          Icons.emoji_events_rounded,
          size: 48,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildStarRating() {
    final stars = widget.stars.clamp(1, 3);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        final isFilled = index < stars;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: AnimatedScale(
            duration: Duration(milliseconds: 300 + index * 150),
            scale: _animController.value >= (0.3 + index * 0.15) ? 1.0 : 0.0,
            curve: Curves.elasticOut,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: isFilled
                    ? const [
                        BoxShadow(
                          color: Color(0x88FFD54F),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                isFilled ? Icons.star_rounded : Icons.star_outline_rounded,
                size: index == 1 ? 40 : 32,
                color: isFilled
                    ? const Color(0xFFFFD54F)
                    : const Color(0xFF475569),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildMetricsRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0x331E293B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0x3394A3B8),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildMetricCell('SCORE', '${widget.score}', const Color(0xFF00E5FF)),
          Container(
            width: 1,
            height: 32,
            color: const Color(0x3394A3B8),
          ),
          _buildMetricCell(
              'MAX CHAIN', '${widget.maxChain}x', const Color(0xFFD500F9)),
        ],
      ),
    );
  }

  Widget _buildMetricCell(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
            color: Color(0xFF94A3B8),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        // Tactile 3D Replay Button
        Expanded(
          flex: 4,
          child: Tactile3DButton(
            label: 'REPLAY',
            icon: Icons.refresh_rounded,
            style: TactileButtonStyle.glass,
            onPressed: widget.onReplay,
          ),
        ),
        const SizedBox(width: 12),

        // Tactile 3D Next Stage Button (Primary radiant gold)
        Expanded(
          flex: 6,
          child: Tactile3DButton(
            label: 'NEXT STAGE',
            icon: Icons.arrow_forward_rounded,
            style: TactileButtonStyle.gold,
            onPressed: widget.onNextStage,
          ),
        ),

        // Optional Share Button
        if (widget.onShare != null) ...[
          const SizedBox(width: 8),
          _buildShareButton(),
        ],
      ],
    );
  }

  Widget _buildShareButton() {
    return Container(
      height: 52,
      width: 52,
      decoration: BoxDecoration(
        color: const Color(0x3300E5FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x8000E5FF), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3300E5FF),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onShare,
          borderRadius: BorderRadius.circular(16),
          child: const Center(
            child: Icon(
              Icons.share_rounded,
              size: 20,
              color: Color(0xFF00E5FF),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dynamic Confetti Sparkle Painter for ambient celebration in Victory Dialog
class _ConfettiSparklePainter extends CustomPainter {
  final double progress;

  _ConfettiSparklePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final random = math.Random(42);

    const colors = [
      Color(0xFF00E5FF), // Cyan
      Color(0xFFD500F9), // Purple
      Color(0xFFFFAB00), // Gold
      Color(0xFFFF1744), // Ruby
    ];

    for (int i = 0; i < 28; i++) {
      final x = (random.nextDouble() * size.width);
      final y0 = random.nextDouble() * size.height;
      final y = (y0 + progress * 30.0) % size.height;
      final flakeSize = 3.0 + random.nextDouble() * 3.5;
      final flakeColor = colors[i % colors.length];
      final alpha =
          (math.sin(progress * math.pi + i) * 180).clamp(40, 200).toInt();

      final paint = Paint()
        ..color = flakeColor.withAlpha(alpha)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * math.pi * 2 + i);
      canvas.drawRect(
        Rect.fromCenter(
            center: Offset.zero, width: flakeSize, height: flakeSize * 0.7),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiSparklePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
