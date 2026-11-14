import 'package:flutter/material.dart';
import '../../state/settings_controller.dart';
import '../../theme/primal_colors.dart';
import '../../theme/primal_typography.dart';

/// Modal bottom sheet for user preferences, game actions, and accessibility settings.
class SettingsSheet extends StatelessWidget {
  final SettingsController settings;
  final VoidCallback? onRestart;
  final VoidCallback? onHome;
  final VoidCallback? onClearData;

  const SettingsSheet({
    super.key,
    required this.settings,
    this.onRestart,
    this.onHome,
    this.onClearData,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          decoration: const BoxDecoration(
            color: PrimalColors.surfaceElevated,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(color: PrimalColors.surfaceCardBorder),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: PrimalColors.surfaceCardBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('SETTINGS & ACCESSIBILITY',
                    style: PrimalTypography.titleMedium),
                const SizedBox(height: 4),
                const Text(
                  'Customize presentation, sensory feedback, and accessibility.',
                  style: PrimalTypography.bodyMedium,
                ),
                const SizedBox(height: 16),
                if (onRestart != null || onHome != null) ...[
                  Row(
                    children: [
                      if (onRestart != null)
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0x33FFB300),
                              foregroundColor: const Color(0xFFFFD54F),
                              side: const BorderSide(color: Color(0x66FFB300)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(context).pop();
                              onRestart!();
                            },
                            icon: const Icon(Icons.refresh_rounded, size: 20),
                            label: const Text('Restart Level',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                      if (onRestart != null && onHome != null)
                        const SizedBox(width: 12),
                      if (onHome != null)
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0x33B388FF),
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Color(0x66B388FF)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(context).pop();
                              onHome!();
                            },
                            icon: const Icon(Icons.home_rounded, size: 20),
                            label: const Text('Main Menu',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Color(0x33FFFFFF)),
                  const SizedBox(height: 8),
                ],
                _SettingToggle(
                  title: 'Math Mode',
                  subtitle: 'Overlay exact integer values over factor rings',
                  value: settings.mathMode,
                  onChanged: (_) => settings.toggleMathMode(),
                ),
                _SettingToggle(
                  title: 'Colorblind Mode',
                  subtitle: 'Show distinct geometric glyphs per prime',
                  value: settings.colorblindMode,
                  onChanged: (_) => settings.toggleColorblindMode(),
                ),
                _SettingToggle(
                  title: 'Reduced Motion',
                  subtitle: 'Skip cascade pacing and animations for fast play',
                  value: settings.reducedMotion,
                  onChanged: (_) => settings.toggleReducedMotion(),
                ),
                _SettingToggle(
                  title: 'Sound Effects',
                  subtitle: 'Acoustic tone feedback on shots and pops',
                  value: settings.soundEnabled,
                  onChanged: (_) => settings.toggleSound(),
                ),
                _SettingToggle(
                  title: 'Haptic Feedback',
                  subtitle: 'Tactile vibrations for chain reactions',
                  value: settings.hapticsEnabled,
                  onChanged: (_) => settings.toggleHaptics(),
                ),
                if (onClearData != null) ...[
                  const SizedBox(height: 12),
                  const Divider(color: Color(0x33FFFFFF)),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFFF5252),
                      ),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: const Color(0xF20B112C),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: const BorderSide(color: Color(0xFFFF5252)),
                            ),
                            title: const Text('Clear All Game Data?',
                                style: TextStyle(color: Colors.white)),
                            content: const Text(
                              'This will reset your stars, coins, high scores, and stage progress. This cannot be undone.',
                              style: TextStyle(color: Color(0xFFB0BEC5)),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFF5252),
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () {
                                  Navigator.of(ctx).pop();
                                  Navigator.of(context).pop();
                                  onClearData!();
                                },
                                child: const Text('Clear Data'),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: const Text('Clear Saved Game Data'),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SettingToggle extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingToggle({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: PrimalColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: PrimalColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
