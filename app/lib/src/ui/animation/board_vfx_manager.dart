import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Single crystalline shard particle emitted during crystal detonation
class ShardParticle {
  final double vx;
  final double vy;
  final double size;
  final double baseRotation;
  final double rotSpeed;

  ShardParticle({
    required this.vx,
    required this.vy,
    required this.size,
    required this.baseRotation,
    required this.rotSpeed,
  });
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
  final double maxRadius;
  double progress; // 0.0 .. 1.0

  BlastWaveVfx({
    required this.originX,
    required this.originY,
    required this.primeIndex,
    this.maxRadius = 1.35,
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

  bool get hasActiveVfx =>
      projectiles.isNotEmpty ||
      explosions.isNotEmpty ||
      blastWaves.isNotEmpty ||
      contagionBeams.isNotEmpty;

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
    const count = 20;

    for (int i = 0; i < count; i++) {
      final angle =
          (i * 2 * math.pi / count) + (random.nextDouble() - 0.5) * 0.45;
      final speed = 40.0 + random.nextDouble() * 55.0;
      shards.add(ShardParticle(
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed,
        size: 4.0 + random.nextDouble() * 4.5,
        baseRotation: random.nextDouble() * math.pi * 2,
        rotSpeed: (random.nextDouble() - 0.5) * 12.0,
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

  void spawnBlastWave({
    required int x,
    required int y,
    required int primeIndex,
    double maxRadius = 1.35,
  }) {
    if (reducedMotion) return;
    blastWaves.add(BlastWaveVfx(
      originX: x,
      originY: y,
      primeIndex: primeIndex,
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

    // Advance projectiles (~180ms total travel time for crisp kinetic flight)
    for (final p in projectiles) {
      p.progress += dt / 0.18;
    }
    projectiles.removeWhere((p) => p.isFinished);

    // Advance explosions (~380ms duration for dramatic shockwaves & tumbling shards)
    for (final e in explosions) {
      e.progress += dt / 0.38;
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

    notifyListeners();
  }

  void clear() {
    projectiles.clear();
    explosions.clear();
    blastWaves.clear();
    contagionBeams.clear();
    notifyListeners();
  }
}
