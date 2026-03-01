import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:aztec_slug/game/player.dart';
import 'package:flutter/material.dart';

class EnemyBullet extends CircleComponent with CollisionCallbacks {
  final Vector2 velocity;

  EnemyBullet({required super.position, required this.velocity})
      : super(
          radius: 8,
          anchor: Anchor.center,
          priority: 2,
        );

  @override
  Future<void> onLoad() async {
    super.onLoad();
    paint = Paint()..color = Colors.red;
    add(CircleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    position += velocity * dt;
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);

    // ¡CORRECCIÓN! Ya no borramos al Player.
    // Ahora el Player se encarga de recibir su propio daño.
    if (other is Player) {
      removeFromParent(); // La bala sí se destruye al chocar
    }

    if (other is ScreenHitbox) {
      removeFromParent();
    }
  }
}
