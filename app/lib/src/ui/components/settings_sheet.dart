import 'package:flutter/material.dart';
import '../../state/settings_controller.dart';

/// Overhauled Modern Glass Settings & Accessibility Modal Sheet.
/// Features Bento-Grid grouped preferences, ambient icons, full-card touch targets,
/// clean English descriptions, and modern adaptive switches.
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
          decoration: const BoxDecoration(
            color: Color(0xF2080D22), // Deep cosmic navy frosted glass
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            border: Border(
              top: BorderSide(color: Color(0x66B388FF), width: 1.5),
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x99000000),
                blurRadius: 24,
                spreadRadius: 4,
              ),
            ],
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Modern Grab Handle
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: const Color(0x44FFFFFF),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header with Icon
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0x33B388FF),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0x66B388FF)),
                        ),
                        child: const Icon(
                          Icons.tune_rounded,
                          color: Color(0xFF00E5FF),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SETTINGS & ACCESSIBILITY',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.8,
                            ),
                          ),
                          Text(
                            'Customize feedback, presentation, and gameplay',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Quick Action Buttons (Restart Level / Main Menu)
                  if (onRestart != null || onHome != null) ...[
                    Row(
                      children: [
                        if (onRestart != null)
                          Expanded(
                            child: _ActionPillButton(
                              icon: Icons.refresh_rounded,
                              label: 'Restart Stage',
                              primaryColor: const Color(0xFFFFB300),
                              onPressed: () {
                                Navigator.of(context).pop();
                                onRestart!();
                              },
                            ),
                          ),
                        if (onRestart != null && onHome != null)
                          const SizedBox(width: 10),
                        if (onHome != null)
                          Expanded(
                            child: _ActionPillButton(
                              icon: Icons.home_rounded,
                              label: 'Main Menu',
                              primaryColor: const Color(0xFF00E5FF),
                              onPressed: () {
                                Navigator.of(context).pop();
                                onHome!();
                              },
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                  ],

                  // ──────── SECTION 1: Audio & Haptics ────────
                  _buildSectionHeader(
                    title: 'AUDIO & SENSORY',
                    icon: Icons.music_note_rounded,
                  ),
                  const SizedBox(height: 8),
                  _ModernSettingCard(
                    icon: Icons.volume_up_rounded,
                    iconColor: const Color(0xFF00E5FF),
                    title: 'Sound Effects',
                    subtitle:
                        'Acoustic tone feedback on shots and crystal pops',
                    value: settings.soundEnabled,
                    onChanged: (_) => settings.toggleSound(),
                  ),
                  _ModernSettingCard(
                    icon: Icons.vibration_rounded,
                    iconColor: const Color(0xFFE040FB),
                    title: 'Haptic Feedback',
                    subtitle: 'Tactile vibrations for domino chain reactions',
                    value: settings.hapticsEnabled,
                    onChanged: (_) => settings.toggleHaptics(),
                  ),
                  const SizedBox(height: 16),

                  // ──────── SECTION 2: Accessibility & Presentation ────────
                  _buildSectionHeader(
                    title: 'ACCESSIBILITY & GRAPHICS',
                    icon: Icons.visibility_rounded,
                  ),
                  const SizedBox(height: 8),
                  _ModernSettingCard(
                    icon: Icons.calculate_rounded,
                    iconColor: const Color(0xFFFFB300),
                    title: 'Math Mode',
                    subtitle: 'Overlay exact integer values over factor rings',
                    value: settings.mathMode,
                    onChanged: (_) => settings.toggleMathMode(),
                  ),
                  _ModernSettingCard(
                    icon: Icons.remove_red_eye_rounded,
                    iconColor: const Color(0xFF00E676),
                    title: 'Colorblind Mode',
                    subtitle: 'Show distinct geometric glyphs per prime',
                    value: settings.colorblindMode,
                    onChanged: (_) => settings.toggleColorblindMode(),
                  ),
                  _ModernSettingCard(
                    icon: Icons.motion_photos_off_rounded,
                    iconColor: const Color(0xFF29B6F6),
                    title: 'Reduced Motion',
                    subtitle:
                        'Skip animations and domino pacing for instant play',
                    value: settings.reducedMotion,
                    onChanged: (_) => settings.toggleReducedMotion(),
                  ),

                  // ──────── Clear Game Data (Danger Zone) ────────
                  if (onClearData != null) ...[
                    const SizedBox(height: 20),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              backgroundColor: const Color(0xF20B112C),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                                side:
                                    const BorderSide(color: Color(0xFFFF5252)),
                              ),
                              title: const Row(
                                children: [
                                  Icon(Icons.warning_amber_rounded,
                                      color: Color(0xFFFF5252), size: 28),
                                  SizedBox(width: 8),
                                  Text(
                                    'Clear Saved Game Data?',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                              content: const Text(
                                'All stars, coins, high scores, and stage progress will be reset permanently. This action cannot be undone.',
                                style: TextStyle(
                                  color: Color(0xFFB0BEC5),
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(),
                                  child: const Text('Cancel',
                                      style: TextStyle(color: Colors.white70)),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFF5252),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: () {
                                    Navigator.of(ctx).pop();
                                    Navigator.of(context).pop();
                                    onClearData!();
                                  },
                                  child: const Text('Reset All Data'),
                                ),
                              ],
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0x22FF5252),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: const Color(0x66FF5252), width: 1.2),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.delete_outline_rounded,
                                  size: 18, color: Color(0xFFFF5252)),
                              SizedBox(width: 8),
                              Text(
                                'Clear Saved Game Data',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFFF5252),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 12),
                  // Close Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0x33FFFFFF),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: const BorderSide(color: Color(0x44FFFFFF)),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Done',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF00E5FF)),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: Color(0xFF00E5FF),
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }
}

/// Action Button with glowing border
class _ActionPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color primaryColor;
  final VoidCallback onPressed;

  const _ActionPillButton({
    required this.icon,
    required this.label,
    required this.primaryColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: primaryColor.withValues(alpha: 0.5),
              width: 1.4,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: primaryColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Modern interactive card for individual settings toggle
class _ModernSettingCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ModernSettingCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0x330D1B3E),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: value
              ? iconColor.withValues(alpha: 0.4)
              : const Color(0x22B388FF),
          width: 1.2,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onChanged(!value),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                // Icon in circular badge
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: iconColor.withValues(alpha: 0.18),
                    border: Border.all(
                      color: iconColor.withValues(alpha: 0.4),
                      width: 1.2,
                    ),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 12),

                // Title & Subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ),

                // Adaptive Switch
                Switch.adaptive(
                  value: value,
                  activeColor: const Color(0xFF00E5FF),
                  activeTrackColor: const Color(0x6600E5FF),
                  inactiveThumbColor: const Color(0xFF90A4AE),
                  inactiveTrackColor: const Color(0x33FFFFFF),
                  onChanged: onChanged,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
