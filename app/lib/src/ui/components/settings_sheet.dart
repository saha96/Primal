import 'package:flutter/material.dart';
import '../../state/settings_controller.dart';
import '../../theme/primal_colors.dart';
import '../../theme/primal_typography.dart';

/// Modal bottom sheet for user preferences and accessibility settings.
class SettingsSheet extends StatelessWidget {
  final SettingsController settings;

  const SettingsSheet({super.key, required this.settings});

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
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Language / زبان',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: PrimalColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'English · فارسی (RTL)',
                              style: TextStyle(
                                fontSize: 12,
                                color: PrimalColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: PrimalColors.accent,
                          backgroundColor: PrimalColors.surfaceHighlight,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () => settings.toggleLocale(),
                        child: Text(
                          settings.locale.languageCode == 'en'
                              ? 'فارسی'
                              : 'English',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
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
