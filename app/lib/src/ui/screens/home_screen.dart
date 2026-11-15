import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';
import '../../state/game_controller.dart';
import '../../state/settings_controller.dart';
import '../../storage/player_profile.dart';
import '../../theme/primal_colors.dart';
import '../components/codex_dialog.dart';
import '../components/leaderboard_dialog.dart';
import '../components/season_pass_dialog.dart';
import '../components/settings_sheet.dart';
import '../components/weekly_challenge_dialog.dart';
import '../rendering/fantasy_landscape_painter.dart';
import 'primal_game_screen.dart';
import 'stage_select_screen.dart';

/// Main Home Menu Screen:
/// The primary gateway into Primal: Factor Chain.
/// Provides player status, mode selection (Campaign Saga, Endless, Weekly, Daily),
/// and direct access to Codex, Season Pass, and Settings.
class HomeScreen extends StatefulWidget {
  final SettingsController settings;

  const HomeScreen({super.key, required this.settings});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  PlayerProfile _profile = PlayerProfile.current;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _profile.addListener(_onProfileChanged);

    PlayerProfile.init().then((p) {
      if (mounted) {
        _profile.removeListener(_onProfileChanged);
        setState(() {
          _profile = p;
        });
        _profile.addListener(_onProfileChanged);
      }
    });
  }

  void _onProfileChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _profile.removeListener(_onProfileChanged);
    _ambientController.dispose();
    super.dispose();
  }

  void _openSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => SettingsSheet(
        settings: widget.settings,
        onClearData: () async {
          await _profile.clearData();
          setState(() {});
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('All game data cleared.'),
                backgroundColor: Color(0xFFFF5252),
              ),
            );
          }
        },
      ),
    );
  }

  void _openCodex() {
    showDialog(
      context: context,
      builder: (_) => CodexDialog(
        profile: _profile,
        onClose: () => Navigator.of(context).pop(),
      ),
    );
  }

  void _openLeaderboard() {
    LeaderboardDialog.show(context, _profile);
  }

  void _openSeasonPass() {
    SeasonPassDialog.show(context, _profile);
  }

  void _openWeeklyChallenge() {
    WeeklyChallengeDialog.show(
      context,
      profile: _profile,
      onStartWeeklyRun: () {
        final ctrl = GameController(
          initialMode: GameMode.weekly,
          profile: _profile,
        );
        ctrl.loadWeeklyChallenge();
        _launchGame(ctrl);
      },
    );
  }

  void _openStageSelect() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => StageSelectScreen(
              settings: widget.settings,
              profile: _profile,
              onLaunchStage: (stage) {
                final ctrl = GameController(
                  initialStage: stage,
                  profile: _profile,
                );
                _launchGame(ctrl);
              },
            ),
          ),
        )
        .then((_) => setState(() {}));
  }

  void _launchGame(GameController controller) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => PrimalGameScreen(
              controller: controller,
              settings: widget.settings,
              profile: _profile,
            ),
          ),
        )
        .then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;
    final bgAsset = isPortrait
        ? 'assets/images/fantasy_bg_portrait.jpg'
        : 'assets/images/fantasy_bg.jpg';

    return Scaffold(
      backgroundColor: PrimalColors.backgroundBase,
      body: Stack(
        children: [
          // 1. Fantasy Landscape Background Artwork
          Positioned.fill(
            child: Image.asset(
              bgAsset,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (context, error, stackTrace) => AnimatedBuilder(
                animation: _ambientController,
                builder: (context, _) => CustomPaint(
                  painter: FantasyLandscapePainter(
                    animationPhase: _ambientController.value,
                  ),
                ),
              ),
            ),
          ),

          // Vignette framing gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.25,
                  colors: [
                    Color(0x14060B1E),
                    Color(0x40060B1E),
                    Color(0xB3030612),
                  ],
                  stops: [0.0, 0.65, 1.0],
                ),
              ),
            ),
          ),

          // 2. Main Content
          SafeArea(
            child: Column(
              children: [
                // Top Player Header Bar
                _buildTopBar(),

                // Scrollable Mode Selection Hub
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    child: Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 540),
                        child: Column(
                          children: [
                            const SizedBox(height: 8),

                            // Hero Logo & Prime Talisman
                            _buildHeroHeader(),

                            const SizedBox(height: 24),

                            // MODE 1: Journey to Infinite Primes (Campaign)
                            _buildCampaignCard(),

                            const SizedBox(height: 14),

                            // MODE 2: Endless Survival 2.0
                            _buildEndlessCard(),

                            const SizedBox(height: 14),

                            // Two-column row for Daily & Weekly
                            Row(
                              children: [
                                // MODE 3: Daily UTC Challenge
                                Expanded(child: _buildDailyCard()),
                                const SizedBox(width: 12),
                                // MODE 4: Weekly Mutation
                                Expanded(child: _buildWeeklyCard()),
                              ],
                            ),

                            const SizedBox(height: 24),

                            // Version & Tagline Footer
                            _buildFooter(),

                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left: Stars & Coins
          Row(
            children: [
              _headerBadge(
                icon: Icons.star_rounded,
                iconColor: const Color(0xFFFFD54F),
                text: '${_profile.totalStars}',
              ),
              const SizedBox(width: 8),
              _headerBadge(
                icon: Icons.monetization_on_rounded,
                iconColor: const Color(0xFFFFCA28),
                text: '${_profile.coins}',
              ),
            ],
          ),

          // Right: Shortcuts for Leaderboard, Codex, Pass, Settings
          Row(
            children: [
              _circleShortcut(
                icon: Icons.emoji_events_rounded,
                tooltip: 'Leaderboard',
                onTap: _openLeaderboard,
              ),
              const SizedBox(width: 8),
              _circleShortcut(
                icon: Icons.auto_stories_rounded,
                tooltip: 'Prime Codex',
                onTap: _openCodex,
              ),
              const SizedBox(width: 8),
              _circleShortcut(
                icon: Icons.stars_rounded,
                tooltip: 'Sky Journey',
                onTap: _openSeasonPass,
              ),
              const SizedBox(width: 8),
              _circleShortcut(
                icon: Icons.settings_rounded,
                tooltip: 'Settings',
                onTap: _openSettings,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerBadge({
    required IconData icon,
    required Color iconColor,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xE60A1028),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x66B388FF), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x44000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleShortcut({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xE60A1028),
            border: Border.all(color: const Color(0x66B388FF), width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x44000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Center(
            child: Icon(icon, size: 20, color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroHeader() {
    return Column(
      children: [
        // App Prime Talisman Logo Icon
        Container(
          width: 86,
          height: 86,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0x99BA68C8),
                blurRadius: 28,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/images/app_logo.png',
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Title Text with Golden Sheen
        Text(
          'PRIMAL',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w900,
            letterSpacing: 3.5,
            foreground: Paint()
              ..shader = const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white,
                  Color(0xFFF3E5F5),
                  Color(0xFFE1BEE7),
                  Color(0xFFBA68C8),
                ],
              ).createShader(const Rect.fromLTWH(0, 0, 200, 40)),
            shadows: const [
              Shadow(
                color: Color(0xFF000000),
                offset: Offset(0, 4),
                blurRadius: 10,
              ),
              Shadow(
                color: Color(0x99BA68C8),
                blurRadius: 20,
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'FACTOR CHAIN · THE PRIME ODYSSEY',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.0,
            color: Color(0xFF00E5FF),
            shadows: [
              Shadow(
                color: Color(0x8000E5FF),
                blurRadius: 8,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCampaignCard() {
    final nextStage = _profile.unlockedStage;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openStageSelect,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xEE1A1344),
                Color(0xEE2A1254),
                Color(0xEE381168),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFFBA68C8),
              width: 1.8,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x807B1FA2),
                blurRadius: 20,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon Badge
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [Color(0xFFE040FB), Color(0xFF7B1FA2)],
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x80E040FB),
                      blurRadius: 14,
                    ),
                  ],
                ),
                child: const Icon(Icons.explore_rounded,
                    size: 32, color: Colors.white),
              ),
              const SizedBox(width: 16),
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Journey to Infinite Primes',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: const Color(0x40FFD54F),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFFFFD54F),
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            'Stage $nextStage',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFFFD54F),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Explore 150 harmonic realms of increasing prime complexity.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFFE1BEE7),
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.map_rounded,
                            size: 14, color: Color(0xFF00E5FF)),
                        const SizedBox(width: 4),
                        const Text(
                          'View Saga Map',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF00E5FF),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF9100), Color(0xFFFF3D00)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x80FF3D00),
                                blurRadius: 10,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Text(
                                'PLAY',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(Icons.play_arrow_rounded,
                                  size: 16, color: Colors.white),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEndlessCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          final ctrl = GameController(initialMode: GameMode.endless);
          _launchGame(ctrl);
        },
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xEE0B1E38),
                Color(0xEE0A2A48),
                Color(0xEE083358),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xFF00E5FF),
              width: 1.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x6600E5FF),
                blurRadius: 16,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0xFF00E5FF), Color(0xFF0091EA)],
                  ),
                ),
                child: const Icon(Icons.all_inclusive_rounded,
                    size: 28, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Continuum',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'The infinite cascade. Drop new primes from above, chain combos & sustain the flow.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFFB0BEC5),
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded,
                  color: Color(0xFF00E5FF), size: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDailyCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          final ctrl = GameController(initialMode: GameMode.daily);
          _launchGame(ctrl);
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xEE0E1B2C),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF64B5F6), width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0xFF64B5F6), Color(0xFF1976D2)],
                  ),
                ),
                child: const Icon(Icons.today_rounded,
                    size: 20, color: Colors.white),
              ),
              const SizedBox(height: 10),
              const Text(
                'Daily UTC',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Deterministic puzzle with undo budget.',
                style: TextStyle(
                  fontSize: 10,
                  color: Color(0xFF90A4AE),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklyCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openWeeklyChallenge,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xEE1E112C),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFFB74D), width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0xFFFFB74D), Color(0xFFF57C00)],
                  ),
                ),
                child: const Icon(Icons.bolt_rounded,
                    size: 22, color: Colors.white),
              ),
              const SizedBox(height: 10),
              const Text(
                'Weekly Run',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Mutations & modifier bonuses.',
                style: TextStyle(
                  fontSize: 10,
                  color: Color(0xFFB0BEC5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: const [
        Text(
          'PRIMAL v0.5.0 · PURE FACTOR ACTION',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: Color(0x80FFFFFF),
          ),
        ),
        SizedBox(height: 2),
        Text(
          'Zero permissions · Fully offline · 100% Deterministic',
          style: TextStyle(
            fontSize: 9,
            color: Color(0x55FFFFFF),
          ),
        ),
      ],
    );
  }
}
