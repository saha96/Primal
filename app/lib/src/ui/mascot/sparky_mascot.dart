import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/primal_colors.dart';
import '../../theme/primal_typography.dart';
import 'sparky_painter.dart';

/// The Sparky Mascot Companion widget.
///
/// Perched gracefully on the game chrome, reacting dynamically to
/// game events, cascades, tense moves, and player taps.
class SparkyMascot extends StatefulWidget {
  final SparkyMood mood;
  final VoidCallback? onTap;
  final double size;
  final bool bubbleBelow;

  const SparkyMascot({
    super.key,
    this.mood = SparkyMood.happy,
    this.onTap,
    this.size = 56.0,
    this.bubbleBelow = true,
  });

  @override
  State<SparkyMascot> createState() => _SparkyMascotState();
}

class _SparkyMascotState extends State<SparkyMascot>
    with TickerProviderStateMixin {
  late final AnimationController _hoverController;
  late final AnimationController _blinkController;
  late final AnimationController _bounceController;
  Timer? _blinkTimer;

  String? _speechBubbleText;
  Timer? _bubbleDismissTimer;

  static const List<String> _mathTips = [
    'Burst crystals into 4 neighbors!',
    'Pips reveal prime factors!',
    'Chain 3+ pops for Fever ⚡',
    'Use Hold to save your primes!',
    'Plan domino cascades!',
    'Clear all crystals to win!',
    'Target matching factors!',
  ];

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );

    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );

    _startBlinkTimer();
  }

  void _startBlinkTimer() {
    _blinkTimer?.cancel();
    _blinkTimer = Timer.periodic(const Duration(milliseconds: 3500), (_) {
      if (mounted && widget.mood != SparkyMood.fever) {
        _blinkController.forward().then((_) {
          if (mounted) _blinkController.reverse();
        });
      }
    });
  }

  @override
  void dispose() {
    _hoverController.dispose();
    _blinkController.dispose();
    _bounceController.dispose();
    _blinkTimer?.cancel();
    _bubbleDismissTimer?.cancel();
    super.dispose();
  }

  void _onTapSparky() {
    _bounceController.forward(from: 0.0);
    widget.onTap?.call();

    // Show random motivational tip in speech bubble
    final randomTip = _mathTips[math.Random().nextInt(_mathTips.length)];
    setState(() {
      _speechBubbleText = randomTip;
    });

    _bubbleDismissTimer?.cancel();
    _bubbleDismissTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _speechBubbleText = null;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // Speech Bubble
        if (_speechBubbleText != null)
          Positioned(
            top: widget.bubbleBelow ? (widget.size + 6) : null,
            bottom: widget.bubbleBelow ? null : (widget.size + 6),
            child: Material(
              color: Colors.transparent,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _speechBubbleText != null ? 1.0 : 0.0,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 150),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xF2080E24),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: PrimalColors.neonCyan.withValues(alpha: 0.6),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _speechBubbleText!,
                      textAlign: TextAlign.center,
                      style: PrimalTypography.caption.copyWith(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

        // Animated Mascot Body
        GestureDetector(
          onTap: _onTapSparky,
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _hoverController,
              _blinkController,
              _bounceController,
            ]),
            builder: (context, child) {
              final bounce = math.sin(_bounceController.value * math.pi) * 12.0;
              final hover =
                  (math.sin(_hoverController.value * math.pi * 2) - 0.5) * 2;

              return Transform.translate(
                offset: Offset(0, -bounce),
                child: CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: SparkyPainter(
                    mood: widget.mood,
                    hoverOffset: hover,
                    blinkProgress: _blinkController.value,
                    feverPulse: _hoverController.value,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
