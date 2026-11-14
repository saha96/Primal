import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';
import '../../theme/primal_colors.dart';

/// Interactive Mode Selector & Level Browser Dialog
/// Allows switching between:
/// 1. Level Progression (Stages 1..25+ with direct stage selection)
/// 2. Daily UTC Challenge (with 3-undo quota)
/// 3. Endless Survival Mode (with dynamic row pressure & overdrive)
class ModeSelectorDialog extends StatelessWidget {
  final GameMode currentMode;
  final int currentStage;
  final ValueChanged<GameMode> onSelectMode;
  final ValueChanged<int> onSelectStage;

  const ModeSelectorDialog({
    super.key,
    required this.currentMode,
    required this.currentStage,
    required this.onSelectMode,
    required this.onSelectStage,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: PrimalColors.surfaceElevated.withAlpha(245),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: PrimalColors.glassBorder, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x99000000),
              blurRadius: 28,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.gamepad_rounded,
                        size: 24, color: PrimalColors.accent),
                    SizedBox(width: 8),
                    Text(
                      'Game Modes',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded,
                      color: PrimalColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Mode Cards List
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // 1. LEVELS MODE
                    _buildModeCard(
                      context,
                      mode: GameMode.levels,
                      icon: Icons.stairs_rounded,
                      iconColor: PrimalColors.accent,
                      title: 'Level Progression',
                      subtitle:
                          'Master the prime domino chain reactions across handcrafted and procedural stages.',
                      isSelected: currentMode == GameMode.levels,
                      badge: 'Stage $currentStage',
                      extraContent: _buildStagePicker(context),
                    ),
                    const SizedBox(height: 12),

                    // 2. DAILY UTC PUZZLE
                    _buildModeCard(
                      context,
                      mode: GameMode.daily,
                      icon: Icons.calendar_month_rounded,
                      iconColor: const Color(0xFFFFB300),
                      title: 'Daily UTC Puzzle',
                      subtitle:
                          'Global synchronized puzzle seeded by UTC date. Limited to 3 undos with shareable skyline report.',
                      isSelected: currentMode == GameMode.daily,
                      badge: 'UTC Challenge',
                      extraContent: null,
                    ),
                    const SizedBox(height: 12),

                    // 3. ENDLESS MODE
                    _buildModeCard(
                      context,
                      mode: GameMode.endless,
                      icon: Icons.all_inclusive_rounded,
                      iconColor: const Color(0xFF00E676),
                      title: 'Endless Survival',
                      subtitle:
                          'Infinite pressure with guaranteed solvability. Trigger 3+ wave cascades for OVERDRIVE to freeze pressure!',
                      isSelected: currentMode == GameMode.endless,
                      badge: 'Self-Sustaining',
                      extraContent: null,
                    ),
                    const SizedBox(height: 12),

                    // 4. WEEKLY MUTATION CHALLENGE
                    _buildModeCard(
                      context,
                      mode: GameMode.weekly,
                      icon: Icons.bolt_rounded,
                      iconColor: const Color(0xFFFFB300),
                      title: 'Weekly Mutation',
                      subtitle:
                          'Special gameplay modifiers and endless procedural challenges resetting every Monday.',
                      isSelected: currentMode == GameMode.weekly,
                      badge: 'Weekly LiveOps',
                      extraContent: null,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeCard(
    BuildContext context, {
    required GameMode mode,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool isSelected,
    required String badge,
    required Widget? extraContent,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          onSelectMode(mode);
          if (extraContent == null) {
            Navigator.of(context).pop();
          }
        },
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color:
                isSelected ? const Color(0x3300BCD4) : const Color(0x330A1028),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? PrimalColors.accent : const Color(0x338CB4FF),
              width: isSelected ? 2.0 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: iconColor.withAlpha(40),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, size: 26, color: iconColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? PrimalColors.accent.withAlpha(60)
                                    : const Color(0x33FFFFFF),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                badge,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected
                                      ? PrimalColors.accent
                                      : PrimalColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 11,
                            color: PrimalColors.textSecondary,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (extraContent != null && isSelected) ...[
                const SizedBox(height: 12),
                const Divider(color: Color(0x22FFFFFF), height: 1),
                const SizedBox(height: 10),
                extraContent,
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStagePicker(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Stage:',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: PrimalColors.textMuted,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: List.generate(15, (index) {
            final stageNum = index + 1;
            final isCurrent = stageNum == currentStage;

            return InkWell(
              onTap: () {
                onSelectStage(stageNum);
                Navigator.of(context).pop();
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 40,
                height: 34,
                decoration: BoxDecoration(
                  color:
                      isCurrent ? PrimalColors.accent : const Color(0x22FFFFFF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isCurrent ? Colors.white : const Color(0x33FFFFFF),
                  ),
                ),
                child: Center(
                  child: Text(
                    '$stageNum',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: isCurrent ? Colors.black : Colors.white,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
