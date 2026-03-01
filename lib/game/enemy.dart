import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/sprite.dart'; // ¡NUEVA IMPORTACIÓN IMPORTANTE!
import 'package:flutter/material.dart';
import 'package:aztec_slug/game/aztec_adventure_game.dart';
import 'package:aztec_slug/game/obstacle.dart';
import 'package:aztec_slug/game/enemy_bullet.dart';
import 'dart:math';

class Enemy extends SpriteAnimationComponent
    with HasGameRef<AztecAdventureGame>, CollisionCallbacks {
  Enemy({required super.position})
      : super(
          size: Vector2(100, 100), // Tamaño ideal idéntico al jugador
          anchor: Anchor.center,
          priority: 1,
        );

  late double _moveSpeed;
  final double _gravity = 1000;
  bool _isOnGround = false;
  final Vector2 _velocity = Vector2.zero();

  late Timer _shootTimer;

  @override
  Future<void> onLoad() async {
    super.onLoad();

    // EL NUEVO MÉTODO: Usamos tu nueva imagen 'enemy_gun.png'
    final enemyImage = await game.images.load('enemy_gun.png');

    // La dividimos automáticamente en 4 columnas y 3 filas
    final spriteSheet = SpriteSheet(
      image: enemyImage,
      srcSize: Vector2(enemyImage.width / 4, enemyImage.height / 3),
    );

    // Animación de correr: Toma la primera fila completa (0) y lee hasta el cuadro 4.
    animation = spriteSheet.createAnimation(row: 0, stepTime: 0.15, to: 4);

    _moveSpeed = 40 + game.random.nextDouble() * 40;

    _shootTimer =
        Timer(2 + game.random.nextDouble() * 2, onTick: shoot, repeat: true);
    _shootTimer.start();

    // Hitbox ajustado
    add(RectangleHitbox(size: Vector2(35, 70), position: Vector2(30, 30)));

    _velocity.x = -_moveSpeed;
    scale.x = -1;
  }

  void shoot() {
    if (!isMounted || !(game.player?.isMounted ?? false)) return;
    final playerDirection = (game.player!.position.x - position.x).sign;
    scale.x = playerDirection;
    final bulletVelocity = Vector2(playerDirection * 250, 0);

    game.world.add(EnemyBullet(
      position: position.clone(),
      velocity: bulletVelocity,
    ));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _shootTimer.update(dt);

    if (!_isOnGround) {
      _velocity.y += _gravity * dt;
    }
    position += _velocity * dt;
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (other is Platform || other is Obstacle) {
      if (_velocity.y > 0) {
        final enemyRect = toAbsoluteRect();
        final otherRect = other.toAbsoluteRect();
        if (enemyRect.bottom > otherRect.top && enemyRect.top < otherRect.top) {
          _isOnGround = true;
          _velocity.y = 0;
          // Lo alineamos igual que al jugador
          position.y = otherRect.top - (size.y / 2) + 15;
        }
      }
    }
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is ScreenHitbox) {
      if (position.x < size.x / 2 ||
          position.x > AztecAdventureGame.virtualResolution.x - size.x / 2) {
        _velocity.x *= -1;
        scale.x *= -1;
      }
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);
    if (other is Platform || other is Obstacle) {
      _isOnGround = false;
    }
  }
}
