import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../../state/settings_controller.dart';
import '../../storage/player_profile.dart';
import '../../theme/primal_colors.dart';
import '../rendering/realm_background_painter.dart';

/// Stage Realm Metadata
class StageRealm {
  final int realmIndex;
  final String title;
  final String subtitle;
  final int startStage;
  final int endStage;
  final Color primaryColor;
  final Color accentColor;
  final IconData icon;

  const StageRealm({
    required this.realmIndex,
    required this.title,
    required this.subtitle,
    required this.startStage,
    required this.endStage,
    required this.primaryColor,
    required this.accentColor,
    required this.icon,
  });
}

const List<StageRealm> kStageRealms = [
  StageRealm(
    realmIndex: 1,
    title: 'Valley of 2 & 3',
    subtitle: 'Harmonic Genesis · The Duality of Primes',
    startStage: 1,
    endStage: 20,
    primaryColor: Color(0xFF7B1FA2),
    accentColor: Color(0xFF00E5FF),
    icon: Icons.filter_2_rounded,
  ),
  StageRealm(
    realmIndex: 2,
    title: 'Prismatic 5 & 7',
    subtitle: 'Chromatic Synergy · Pentagonal Lattice',
    startStage: 21,
    endStage: 50,
    primaryColor: Color(0xFF00897B),
    accentColor: Color(0xFFFFB300),
    icon: Icons.filter_5_rounded,
  ),
  StageRealm(
    realmIndex: 3,
    title: 'Crystal Spire 11 & 13',
    subtitle: 'High Resonance · Deep Contagion Cascades',
    startStage: 51,
    endStage: 90,
    primaryColor: Color(0xFF1E88E5),
    accentColor: Color(0xFFE040FB),
    icon: Icons.diamond_rounded,
  ),
  StageRealm(
    realmIndex: 4,
    title: 'Celestial Zenith',
    subtitle: 'Infinite Primes · The Cosmic Frontier',
    startStage: 91,
    endStage: 150,
    primaryColor: Color(0xFFFF6F00),
    accentColor: Color(0xFFFFD54F),
    icon: Icons.auto_awesome_rounded,
  ),
];

/// Dedicated Saga Map & Stage Selection Screen
/// "Journey to Infinite Primes".
class StageSelectScreen extends StatefulWidget {
  final SettingsController settings;
  final PlayerProfile profile;
  final ValueChanged<int> onLaunchStage;

  const StageSelectScreen({
    super.key,
    required this.settings,
    required this.profile,
    required this.onLaunchStage,
  });

  @override
  State<StageSelectScreen> createState() => _StageSelectScreenState();
}

class _StageSelectScreenState extends State<StageSelectScreen>
    with SingleTickerProviderStateMixin {
  late final ScrollController _scrollController;
  late final AnimationController _pulseController;
  int _selectedRealm = 1;

  @override
  void initState() {
    super.initState();
    widget.profile.addListener(_onProfileChanged);
    _scrollController = ScrollController();
    _scrollController.addListener(_onScrollChanged);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    // Auto-scroll near current unlocked level
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final unlocked = widget.profile.unlockedStage;
      final targetOffset = ((unlocked - 1) * 76.0).clamp(0.0, 5000.0);
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          targetOffset,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _onScrollChanged() {
    if (mounted) {
      final progress = _getRealmProgress();
      final currentRealmIdx = progress.round() + 1;
      if (_selectedRealm != currentRealmIdx &&
          currentRealmIdx >= 1 &&
          currentRealmIdx <= 4) {
        _selectedRealm = currentRealmIdx;
      }
      setState(() {});
    }
  }

  void _onProfileChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    widget.profile.removeListener(_onProfileChanged);
    _scrollController.removeListener(_onScrollChanged);
    _scrollController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  double _getRealmProgress() {
    if (!_scrollController.hasClients) return 0.0;
    final offset = _scrollController.offset.clamp(0.0, 20000.0);
    const itemHeight = 96.0;
    final currentStage = (offset / itemHeight) + 1.0;
    if (currentStage <= 20.0) {
      return ((currentStage - 1.0) / 19.0).clamp(0.0, 1.0);
    } else if (currentStage <= 50.0) {
      return 1.0 + ((currentStage - 20.0) / 30.0).clamp(0.0, 1.0);
    } else if (currentStage <= 90.0) {
      return 2.0 + ((currentStage - 50.0) / 40.0).clamp(0.0, 1.0);
    } else {
      return (2.0 + ((currentStage - 90.0) / 60.0)).clamp(0.0, 3.0);
    }
  }

  StageRealm _realmForStage(int stage) {
    for (final realm in kStageRealms) {
      if (stage >= realm.startStage && stage <= realm.endStage) {
        return realm;
      }
    }
    return kStageRealms.last;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.profile,
      builder: (context, _) {
        final unlocked = widget.profile.unlockedStage;

        return Scaffold(
          backgroundColor: const Color(0xFF070B1A),
          body: Stack(
            children: [
              // Dynamic Procedural Realm Background that seamlessly morphs as the player scrolls
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, _) {
                    final progress = _getRealmProgress();
                    final offset = _scrollController.hasClients
                        ? _scrollController.offset
                        : 0.0;
                    return CustomPaint(
                      painter: RealmBackgroundPainter(
                        realmProgress: progress,
                        scrollOffset: offset,
                        animationPhase: _pulseController.value,
                      ),
                    );
                  },
                ),
              ),

              SafeArea(
                child: Column(
                  children: [
                    // Top Header Bar
                    _buildHeader(context),

                    // Realm Quick Tabs
                    _buildRealmTabs(),

                    // Scrollable Celestial Path
                    Expanded(
                      child: ListView.builder(
                        controller: _scrollController,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 24),
                        itemCount: 151,
                        itemBuilder: (context, index) {
                          if (index == 150) {
                            return _buildEndOfStagesCard(context);
                          }

                          final stageNum = index + 1;
                          final isUnlocked = stageNum <= unlocked;
                          final isCurrent = stageNum == unlocked;
                          final stars =
                              widget.profile.stageStars[stageNum] ?? 0;
                          final realm = _realmForStage(stageNum);
                          final isRealmStart = stageNum == realm.startStage;
                          final isChestMilestone = stageNum % 10 == 0;

                          return Column(
                            children: [
                              if (isRealmStart) _buildRealmBanner(realm),
                              _buildStageRow(
                                stage: stageNum,
                                isUnlocked: isUnlocked,
                                isCurrent: isCurrent,
                                stars: stars,
                                realm: realm,
                              ),
                              if (isChestMilestone)
                                _buildChestVault(context, stageNum),
                              _buildConnectingPath(index),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final homeText = l10n?.homeLabel ?? 'Home';
    final sagaTitle = l10n?.sagaMapTitle ?? 'Journey to Infinite Primes';
    final sagaSubtitle = l10n?.sagaMapSubtitle ?? 'SAGA MAP · 150 STAGES';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xCC0A1028),
        border: Border(bottom: BorderSide(color: Color(0x33B388FF))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back to Home (>= 48x48dp target)
          Semantics(
            button: true,
            label: homeText,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0x33B388FF),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0x66B388FF)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.arrow_back_rounded,
                          size: 18, color: Colors.white),
                      const SizedBox(width: 6),
                      Text(
                        homeText,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Title
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                sagaTitle,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                sagaSubtitle,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: Color(0xFF00E5FF),
                ),
              ),
            ],
          ),

          // Total Stars
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xE60A1028),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFFFD54F), width: 1.2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded,
                    size: 18, color: Color(0xFFFFD54F)),
                const SizedBox(width: 4),
                Text(
                  '${widget.profile.totalStars}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRealmTabs() {
    return Container(
      height: 44,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: kStageRealms.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final realm = kStageRealms[index];
          final isSelected = _selectedRealm == realm.realmIndex;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedRealm = realm.realmIndex;
              });
              final targetOffset = ((realm.startStage - 1) * 76.0);
              _scrollController.animateTo(
                targetOffset,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected
                    ? realm.primaryColor.withValues(alpha: 0.6)
                    : const Color(0x400A1028),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color:
                      isSelected ? realm.accentColor : const Color(0x33B388FF),
                  width: isSelected ? 1.5 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  Icon(realm.icon,
                      size: 14,
                      color: isSelected ? realm.accentColor : Colors.white70),
                  const SizedBox(width: 6),
                  Text(
                    realm.title,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? Colors.white : Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRealmBanner(StageRealm realm) {
    return Container(
      margin: const EdgeInsets.only(top: 16, bottom: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            realm.primaryColor.withValues(alpha: 0.5),
            const Color(0x33000000),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: realm.accentColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(realm.icon, size: 28, color: realm.accentColor),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'REALM ${realm.realmIndex}: ${realm.title.toUpperCase()}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: realm.accentColor,
                  letterSpacing: 0.8,
                ),
              ),
              Text(
                realm.subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStageRow({
    required int stage,
    required bool isUnlocked,
    required bool isCurrent,
    required int stars,
    required StageRealm realm,
  }) {
    // Gentle 3-column serpentine flow (Left, Center, Right, Center...)
    // Avoids rapid horizontal drift so vertical scrolling feels grounded and natural
    final pattern = (stage - 1) % 4;
    final double offset = switch (pattern) {
      0 => -48.0,
      1 => 0.0,
      2 => 48.0,
      3 => 0.0,
      _ => 0.0,
    };

    return Transform.translate(
      offset: Offset(offset, 0),
      child: GestureDetector(
        onTap: isUnlocked ? () => widget.onLaunchStage(stage) : null,
        child: AnimatedBuilder(
          animation: _pulseController,
          builder: (context, _) {
            final pulse = isCurrent ? _pulseController.value * 4.0 : 0.0;

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 58 + pulse,
                  height: 58 + pulse,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isUnlocked
                        ? RadialGradient(
                            colors: isCurrent
                                ? [
                                    const Color(0xFFFFD54F),
                                    const Color(0xFFFF9100)
                                  ]
                                : [
                                    realm.accentColor.withValues(alpha: 0.8),
                                    realm.primaryColor,
                                  ],
                          )
                        : const RadialGradient(
                            colors: [Color(0xFF263238), Color(0xFF102027)],
                          ),
                    border: Border.all(
                      color: isUnlocked
                          ? (isCurrent
                              ? Colors.white
                              : realm.accentColor.withValues(alpha: 0.8))
                          : const Color(0x33FFFFFF),
                      width: isCurrent ? 2.5 : 1.8,
                    ),
                    boxShadow: [
                      if (isCurrent)
                        BoxShadow(
                          color: const Color(0xFFFFD54F).withValues(alpha: 0.6),
                          blurRadius: 18,
                          spreadRadius: 2,
                        )
                      else if (isUnlocked)
                        BoxShadow(
                          color: realm.primaryColor.withValues(alpha: 0.5),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                    ],
                  ),
                  child: Center(
                    child: isUnlocked
                        ? Text(
                            '$stage',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: isCurrent ? Colors.black : Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.lock_rounded,
                            size: 20,
                            color: Color(0x66FFFFFF),
                          ),
                  ),
                ),
                const SizedBox(height: 4),
                // Star ratings (0 to 3)
                if (isUnlocked)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (starIdx) {
                      final earned = starIdx < stars;
                      return Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: earned
                            ? const Color(0xFFFFD54F)
                            : const Color(0x40FFFFFF),
                      );
                    }),
                  )
                else
                  const SizedBox(height: 14),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildChestVault(BuildContext context, int stage) {
    final l10n = AppLocalizations.of(context);
    final vaultText =
        l10n?.vaultMilestone(stage) ?? 'Stage $stage Vault Milestone';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xEE1E1638),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFD54F), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40FFD54F),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.card_giftcard_rounded,
              size: 20, color: Color(0xFFFFD54F)),
          const SizedBox(width: 8),
          Text(
            vaultText,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectingPath(int index) {
    return Container(
      width: 2.5,
      height: 22,
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            PrimalColors.primePurple.withValues(alpha: 0.4),
            PrimalColors.primePurple.withValues(alpha: 0.15),
          ],
        ),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildEndOfStagesCard(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = l10n?.stayTunedTitle ??
        'Stay tuned for new stages in upcoming updates!';
    final desc = l10n?.stayTunedDesc ??
        'You have conquered all 150 cosmic stages!\nNext realms and challenges beyond infinity are coming soon.';

    return Container(
      margin: const EdgeInsets.only(top: 24, bottom: 48, left: 8, right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2E1065),
            Color(0xFF0F172A),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFFFD54F).withValues(alpha: 0.8),
          width: 1.6,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x667C3AED),
            blurRadius: 20,
            spreadRadius: 2,
            offset: Offset(0, 4),
          ),
          BoxShadow(
            color: Color(0x40FFD54F),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0xFFFFD54F), Color(0xFFFF9100)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x80FFD54F),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 32,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Color(0xFFFFD54F),
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            desc,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
