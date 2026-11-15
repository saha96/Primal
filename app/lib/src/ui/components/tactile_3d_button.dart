import 'package:flutter/material.dart';

enum TactileButtonStyle {
  /// Radiant Golden Solar button for high-triumph primary actions (Next Stage, Claim)
  gold,

  /// Cosmic Frost glass button for secondary game actions (Replay, Cancel)
  glass,

  /// Neon Crimson / Solar Amber flame button for high-stakes retry (Try Again)
  crimson,

  /// Cyan Plasma button for tactical powerups & special moves
  cyan,
}

/// A tactile, pushable 3D arcade button with realistic bevel depth,
/// glossy surface shine, and physical press-down mechanics.
class Tactile3DButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onPressed;
  final TactileButtonStyle style;
  final double height;
  final double? width;
  final double fontSize;
  final bool isFullWidth;

  const Tactile3DButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.style = TactileButtonStyle.gold,
    this.height = 52.0,
    this.width,
    this.fontSize = 14.0,
    this.isFullWidth = false,
  });

  @override
  State<Tactile3DButton> createState() => _Tactile3DButtonState();
}

class _Tactile3DButtonState extends State<Tactile3DButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    const double bevelDepth = 4.0;
    final topOffset = _isPressed ? bevelDepth : 0.0;

    final config = _getStyleConfig(widget.style);

    Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: 20, color: config.iconColor),
          const SizedBox(width: 8),
        ],
        Text(
          widget.label,
          style: TextStyle(
            fontSize: widget.fontSize,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.8,
            color: config.textColor,
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onPressed();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: Container(
          width: widget.isFullWidth ? double.infinity : widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: config.bevelColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: config.glowColor,
                blurRadius: _isPressed ? 4 : 12,
                offset: Offset(0, _isPressed ? 2 : 4),
              ),
            ],
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 60),
            margin:
                EdgeInsets.only(top: topOffset, bottom: bevelDepth - topOffset),
            decoration: BoxDecoration(
              gradient: config.gradient,
              color: config.gradient == null ? config.surfaceColor : null,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: config.borderColor,
                width: 1.4,
              ),
            ),
            child: Center(child: content),
          ),
        ),
      ),
    );
  }

  _StyleConfig _getStyleConfig(TactileButtonStyle style) {
    switch (style) {
      case TactileButtonStyle.gold:
        return const _StyleConfig(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFE082),
              Color(0xFFFFB300),
              Color(0xFFFF8F00),
            ],
          ),
          surfaceColor: Color(0xFFFFB300),
          bevelColor: Color(0xFFC47100),
          borderColor: Color(0xFFFFF8E1),
          textColor: Color(0xFF1E1000),
          iconColor: Color(0xFF1E1000),
          glowColor: Color(0x66FFB300),
        );

      case TactileButtonStyle.crimson:
        return const _StyleConfig(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFF5252),
              Color(0xFFFF1744),
              Color(0xFFD50000),
            ],
          ),
          surfaceColor: Color(0xFFFF1744),
          bevelColor: Color(0xFF8E0000),
          borderColor: Color(0xFFFF8A80),
          textColor: Colors.white,
          iconColor: Colors.white,
          glowColor: Color(0x66FF1744),
        );

      case TactileButtonStyle.cyan:
        return const _StyleConfig(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF84FFFF),
              Color(0xFF00E5FF),
              Color(0xFF00B0FF),
            ],
          ),
          surfaceColor: Color(0xFF00E5FF),
          bevelColor: Color(0xFF006978),
          borderColor: Color(0xFFE0F7FA),
          textColor: Color(0xFF002233),
          iconColor: Color(0xFF002233),
          glowColor: Color(0x6600E5FF),
        );

      case TactileButtonStyle.glass:
        return const _StyleConfig(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0x33FFFFFF),
              Color(0x1AFFFFFF),
            ],
          ),
          surfaceColor: Color(0x221E293B),
          bevelColor: Color(0xFF0B132B),
          borderColor: Color(0x40FFFFFF),
          textColor: Colors.white,
          iconColor: Colors.white70,
          glowColor: Color(0x22000000),
        );
    }
  }
}

class _StyleConfig {
  final LinearGradient? gradient;
  final Color surfaceColor;
  final Color bevelColor;
  final Color borderColor;
  final Color textColor;
  final Color iconColor;
  final Color glowColor;

  const _StyleConfig({
    this.gradient,
    required this.surfaceColor,
    required this.bevelColor,
    required this.borderColor,
    required this.textColor,
    required this.iconColor,
    required this.glowColor,
  });
}
