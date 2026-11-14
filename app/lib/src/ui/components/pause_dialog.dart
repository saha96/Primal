import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';
import '../../state/settings_controller.dart';
import '../../theme/primal_colors.dart';

/// Dedicated Pause Dialog opened when player taps the top-right "||" button.
/// Provides instant Resume, Restart, Mode switching, and in-game sensory toggles.
class PauseDialog extends StatelessWidget {
  final GameMode mode;
  final int stage;
  final int score;
  final SettingsController settings;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onSelectMode;

  const PauseDialog({
    super.key,
    required this.mode,
    required this.stage,
    required this.score,
    required this.settings,
    required this.onResume,
    required this.onRestart,
    required this.onSelectMode,
  });

  String _modeLabel() {
    switch (mode) {
      case GameMode.levels:
        return 'Stage $stage · Progression';
      case GameMode.daily:
        return 'Daily UTC Challenge';
      case GameMode.endless:
        return 'Endless Survival';
      case GameMode.weekly:
        return 'Weekly Mutation Challenge';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 380),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xF00D1432), // Deep frosted indigo
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: const Color(0x66B388FF),
            width: 1.5,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x99000000),
              blurRadius: 30,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with glowing pause emblem
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [
                    Color(0xFFBA68C8),
                    Color(0xFF7B1FA2),
                  ],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x80BA68C8),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: const Icon(
                Icons.pause_rounded,
                size: 32,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'GAME PAUSED',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _modeLabel(),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFFFFD54F),
              ),
            ),
            const SizedBox(height: 20),

            // In-Game Quick Toggles Card
            AnimatedBuilder(
              animation: settings,
              builder: (context, _) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x40121A3D),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0x33FFFFFF),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildQuickToggle(
                        icon: settings.soundEnabled
                            ? Icons.volume_up_rounded
                            : Icons.volume_off_rounded,
                        title: 'Sound Effects',
                        value: settings.soundEnabled,
                        onChanged: (_) => settings.toggleSound(),
                      ),
                      const Divider(color: Color(0x22FFFFFF), height: 12),
                      _buildQuickToggle(
                        icon: settings.hapticsEnabled
                            ? Icons.vibration_rounded
                            : Icons.mobile_off_rounded,
                        title: 'Haptic Feedback',
                        value: settings.hapticsEnabled,
                        onChanged: (_) => settings.toggleHaptics(),
                      ),
                      const Divider(color: Color(0x22FFFFFF), height: 12),
                      _buildQuickToggle(
                        icon: Icons.tag_rounded,
                        title: 'Math Mode (Integers)',
                        value: settings.mathMode,
                        onChanged: (_) => settings.toggleMathMode(),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            // Big Juicy Resume Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFAB47BC),
                  foregroundColor: Colors.white,
                  elevation: 8,
                  shadowColor: const Color(0x80AB47BC),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 28),
                label: const Text(
                  'RESUME',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  onResume();
                },
              ),
            ),

            const SizedBox(height: 12),

            // Secondary Action Buttons (Restart & Mode Selector)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(
                        color: Color(0x66FFFFFF),
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 20),
                    label: const Text(
                      'Restart',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      onRestart();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFFFD54F),
                      side: const BorderSide(
                        color: Color(0x80FFD54F),
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.grid_view_rounded, size: 20),
                    label: const Text(
                      'Modes',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      onSelectMode();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickToggle({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: value ? const Color(0xFFBA68C8) : PrimalColors.textSecondary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
        Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeColor: const Color(0xFFBA68C8),
          activeTrackColor: const Color(0x66BA68C8),
          inactiveTrackColor: const Color(0x33FFFFFF),
        ),
      ],
    );
  }
}
