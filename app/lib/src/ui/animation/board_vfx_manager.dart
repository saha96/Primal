import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Single crystalline shard particle emitted during crystal detonation
class ShardParticle {
  final double vx;
  final double vy;
  final double size;
  final double baseRotation;
  final double rotSpeed;
  final bool isSpark;
  final double drag;

  ShardParticle({
    required this.vx,
    required this.vy,
    required this.size,
    required this.baseRotation,
    required this.rotSpeed,
    this.isSpark = false,
    this.drag = 0.85,
  });
}

/// Joyous celebration confetti piece fluttering across the board on victory
class ConfettiParticle {
  final double x;
  double y;
  final double vx;
  final double vy;
  final double size;
  final Color color;
  double rotation;
  final double rotSpeed;
  final double swayFreq;
  final double swayAmp;
  double age = 0.0;

  ConfettiParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.color,
    required this.rotation,
    required this.rotSpeed,
    required this.swayFreq,
    required this.swayAmp,
  });
}

/// Full-board victory fireworks and fluttering golden confetti celebration
class VictoryCelebrationVfx {
  final List<ConfettiParticle> confetti;
  double progress = 0.0;

  VictoryCelebrationVfx({required this.confetti});

  bool get isFinished => progress >= 1.0;
}

/// Projectile shot traveling from launcher towards target tile (grid x, y)
class ProjectileVfx {
  final int targetX;
  final int targetY;
  final int primeIndex;
  double progress; // 0.0 .. 1.0

  ProjectileVfx({
    required this.targetX,
    required this.targetY,
    required this.primeIndex,
    this.progress = 0.0,
  });

  bool get isFinished => progress >= 1.0;
}

/// Detonation explosion at grid cell (x, y)
class ExplosionVfx {
  final int x;
  final int y;
  final int primeIndex;
  final List<ShardParticle> shards;
  double progress; // 0.0 .. 1.0

  ExplosionVfx({
    required this.x,
    required this.y,
    required this.primeIndex,
    required this.shards,
    this.progress = 0.0,
  });

  bool get isFinished => progress >= 1.0;
}

/// Expanding radial blast shockwave rippling into adjacent neighbor cells
class BlastWaveVfx {
  final int originX;
  final int originY;
  final int primeIndex;
  final int wave;
  final double maxRadius;
  double progress; // 0.0 .. 1.0

  BlastWaveVfx({
    required this.originX,
    required this.originY,
    required this.primeIndex,
    this.wave = 1,
    this.maxRadius = 1.5,
    this.progress = 0.0,
  });

  bool get isFinished => progress >= 1.0;
}

/// Shockwave / laser contagion beam radiating from exploded tile to neighbor (legacy / test support)
class ContagionBeamVfx {
  final int sourceX;
  final int sourceY;
  final int targetX;
  final int targetY;
  final int primeIndex;
  double progress; // 0.0 .. 1.0

  ContagionBeamVfx({
    required this.sourceX,
    required this.sourceY,
    required this.targetX,
    required this.targetY,
    required this.primeIndex,
    this.progress = 0.0,
  });

  bool get isFinished => progress >= 1.0;
}

/// Controller that manages live VFX instances and coordinates frame ticks
class BoardVfxManager extends ChangeNotifier {
  bool reducedMotion = false;
  final List<ProjectileVfx> projectiles = [];
  final List<ExplosionVfx> explosions = [];
  final List<BlastWaveVfx> blastWaves = [];
  final List<ContagionBeamVfx> contagionBeams = [];
  final List<VictoryCelebrationVfx> celebrations = [];

  // Laser Aiming & Interactive Targeting
  int? targetedX;
  int? targetedY;
  bool isTargetValid = false;
  int? targetedPrimeIndex;
  double laserPulse = 0.0; // 0.0 .. 1.0 for high-energy firing flash

  bool get hasActiveAim => targetedX != null && targetedY != null;

  bool get hasActiveVfx =>
      projectiles.isNotEmpty ||
      explosions.isNotEmpty ||
      blastWaves.isNotEmpty ||
      contagionBeams.isNotEmpty ||
      celebrations.isNotEmpty ||
      laserPulse > 0.0;

  void updateAim({
    required int? targetX,
    required int? targetY,
    required bool isValid,
    required int? primeIndex,
  }) {
    if (targetedX == targetX &&
        targetedY == targetY &&
        isTargetValid == isValid &&
        targetedPrimeIndex == primeIndex) {
      return;
    }
    targetedX = targetX;
    targetedY = targetY;
    isTargetValid = isValid;
    targetedPrimeIndex = primeIndex;
    notifyListeners();
  }

  void clearAim() {
    if (targetedX == null && targetedY == null) return;
    targetedX = null;
    targetedY = null;
    isTargetValid = false;
    targetedPrimeIndex = null;
    notifyListeners();
  }

  void triggerLaserShot({
    required int targetX,
    required int targetY,
    required int primeIndex,
  }) {
    laserPulse = 1.0;
    spawnShotProjectile(
      targetX: targetX,
      targetY: targetY,
      primeIndex: primeIndex,
    );
    notifyListeners();
  }

  void spawnShotProjectile({
    required int targetX,
    required int targetY,
    required int primeIndex,
  }) {
    if (reducedMotion) return;
    projectiles.add(ProjectileVfx(
      targetX: targetX,
      targetY: targetY,
      primeIndex: primeIndex,
    ));
    notifyListeners();
  }

  void spawnExplosion({
    required int x,
    required int y,
    required int primeIndex,
  }) {
    if (reducedMotion) return;
    final shards = <ShardParticle>[];
    final random = math.Random(x * 31 + y * 17);

    // 1. Faceted crystal glass shards (18 pieces with mass, drag, and gravity)
    const crystalCount = 18;
    for (int i = 0; i < crystalCount; i++) {
      final angle =
          (i * 2 * math.pi / crystalCount) + (random.nextDouble() - 0.5) * 0.45;
      final speed = 55.0 + random.nextDouble() * 75.0;
      shards.add(ShardParticle(
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed,
        size: 4.5 + random.nextDouble() * 5.5,
        baseRotation: random.nextDouble() * math.pi * 2,
        rotSpeed: (random.nextDouble() - 0.5) * 14.0,
        drag: 0.82,
        isSpark: false,
      ));
    }

    // 2. High-velocity incandescent spark embers (14 streaks that shoot outward fast)
    const sparkCount = 14;
    for (int i = 0; i < sparkCount; i++) {
      final angle =
          (i * 2 * math.pi / sparkCount) + (random.nextDouble() - 0.5) * 0.5;
      final speed = 120.0 + random.nextDouble() * 110.0;
      shards.add(ShardParticle(
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed,
        size: 2.0 + random.nextDouble() * 2.0,
        baseRotation: angle,
        rotSpeed: 0.0,
        drag: 0.70,
        isSpark: true,
      ));
    }

    explosions.add(ExplosionVfx(
      x: x,
      y: y,
      primeIndex: primeIndex,
      shards: shards,
    ));
    notifyListeners();
  }

  /// Spawns full-board golden stardust and confetti shower on victory
  void spawnVictoryCelebration({
    required int width,
    required int height,
  }) {
    if (reducedMotion) return;
    final confetti = <ConfettiParticle>[];
    final random = math.Random();
    const colors = [
      Color(0xFFFFD54F), // Gold
      Color(0xFFFFB300), // Amber
      Color(0xFF00E5FF), // Cyan
      Color(0xFFD500F9), // Magenta
      Color(0xFF00E676), // Emerald
      Colors.white,
    ];

    const particleCount = 55;
    for (int i = 0; i < particleCount; i++) {
      final x = random.nextDouble() * width;
      final y = -random.nextDouble() * 2.5; // start above the board
      final speedY = 1.2 + random.nextDouble() * 2.4;
      final speedX = (random.nextDouble() - 0.5) * 0.8;
      confetti.add(ConfettiParticle(
        x: x,
        y: y,
        vx: speedX,
        vy: speedY,
        size: 5.0 + random.nextDouble() * 6.0,
        color: colors[random.nextInt(colors.length)],
        rotation: random.nextDouble() * math.pi * 2,
        rotSpeed: (random.nextDouble() - 0.5) * 8.0,
        swayFreq: 2.0 + random.nextDouble() * 3.0,
        swayAmp: 0.3 + random.nextDouble() * 0.5,
      ));
    }

    celebrations.add(VictoryCelebrationVfx(confetti: confetti));
    notifyListeners();
  }

  void spawnBlastWave({
    required int x,
    required int y,
    required int primeIndex,
    int wave = 1,
    double maxRadius = 1.45,
  }) {
    if (reducedMotion) return;
    blastWaves.add(BlastWaveVfx(
      originX: x,
      originY: y,
      primeIndex: primeIndex,
      wave: wave,
      maxRadius: maxRadius,
    ));
    notifyListeners();
  }

  void spawnContagionBeam({
    required int sourceX,
    required int sourceY,
    required int targetX,
    required int targetY,
    required int primeIndex,
  }) {
    if (reducedMotion) return;
    contagionBeams.add(ContagionBeamVfx(
      sourceX: sourceX,
      sourceY: sourceY,
      targetX: targetX,
      targetY: targetY,
      primeIndex: primeIndex,
    ));
    notifyListeners();
  }

  /// Advance VFX simulation by dt seconds
  void update(double dt) {
    if (!hasActiveVfx) return;

    // Decay laser firing flash pulse (~160ms)
    if (laserPulse > 0.0) {
      laserPulse = (laserPulse - dt / 0.16).clamp(0.0, 1.0);
    }

    // Advance projectiles (~140ms total travel time for crisp kinetic flight)
    for (final p in projectiles) {
      p.progress += dt / 0.14;
    }
    projectiles.removeWhere((p) => p.isFinished);

    // Advance explosions (~400ms duration for dramatic shockwaves & tumbling shards)
    for (final e in explosions) {
      e.progress += dt / 0.40;
    }
    explosions.removeWhere((e) => e.isFinished);

    // Advance blast waves (~380ms duration for visceral, deliberate domino ripple)
    for (final w in blastWaves) {
      w.progress += dt / 0.38;
    }
    blastWaves.removeWhere((w) => w.isFinished);

    // Advance contagion beams (~220ms duration)
    for (final b in contagionBeams) {
      b.progress += dt / 0.22;
    }
    contagionBeams.removeWhere((b) => b.isFinished);

    // Advance celebrations (~2.4s duration for joyful victory flutter)
    for (final c in celebrations) {
      c.progress += dt / 2.4;
      for (final p in c.confetti) {
        p.age += dt;
        p.y += p.vy * dt;
        p.rotation += p.rotSpeed * dt;
      }
    }
    celebrations.removeWhere((c) => c.isFinished);

    notifyListeners();
  }

  void clear() {
    projectiles.clear();
    explosions.clear();
    blastWaves.clear();
    contagionBeams.clear();
    celebrations.clear();
    notifyListeners();
  }
}
