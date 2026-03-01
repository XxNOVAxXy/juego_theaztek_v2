import 'dart:async';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:aztec_slug/game/aztec_adventure_game.dart';
import 'package:aztec_slug/game/obstacle.dart';
import 'package:aztec_slug/game/enemy.dart';
import 'package:aztec_slug/game/enemy_bullet.dart';

enum PlayerDirection { left, right, none }
enum PlayerState { idle, running, jumping, attacking }

class Player extends SpriteAnimationGroupComponent<PlayerState>
    with HasGameRef<AztecAdventureGame>, CollisionCallbacks {
  
  final String characterId;
  final String imagePath;
  final List<int>? frameSequence;

  Player({
    required super.position,
    required this.characterId,
    required this.imagePath,
    this.frameSequence,
  }) : super(
          size: Vector2(100, 100),
          anchor: Anchor.center,
          priority: 1,
        );

  final double _jumpForce = 450;
  final double _gravity = 1000;
  final double _moveSpeed = 200;
  final Vector2 _velocity = Vector2.zero();
  bool _isOnGround = false;
  bool _isAttacking = false;

  late Timer _attackCooldown;
  RectangleHitbox? _attackHitbox;

  bool _isInvulnerable = false;
  double _blinkTime = 0;
  late Timer _invulnerabilityTimer;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    
    _attackCooldown = Timer(0.5, autoStart: false, onTick: () => _attackCooldown.stop());
    _invulnerabilityTimer = Timer(1.0, autoStart: false, onTick: () {
      _isInvulnerable = false;
      _invulnerabilityTimer.stop();
      opacity = 1.0;
    });

    final String cleanImagePath = imagePath.replaceAll('assets/images/', '');
    final playerImage = await game.images.load(cleanImagePath);
    
    // ✨ SOLUCIÓN A LOS SPRITES TEMBLOROSOS ✨
    // Como dijo tu compañero, AHORA TODOS SON 2x2 (2 columnas, 2 filas = 4 cuadros)
    int columns = 2;
    int rows = 2;

    final spriteSheet = SpriteSheet(
      image: playerImage,
      srcSize: Vector2(playerImage.width / columns, playerImage.height / rows),
    );

    // ✨ ASIGNAMOS LOS 4 CUADROS A CADA ACCIÓN ✨
    // Fila 0, Cuadro 0 = Reposo
    // Fila 0, Cuadro 1 = Corriendo
    // Fila 1, Cuadro 0 = Saltando
    // Fila 1, Cuadro 1 = Atacando
    animations = {
      PlayerState.idle: spriteSheet.createAnimation(row: 0, from: 0, to: 1, stepTime: 1.0),
      PlayerState.running: spriteSheet.createAnimation(row: 0, from: 1, to: 2, stepTime: 0.2),
      PlayerState.jumping: spriteSheet.createAnimation(row: 1, from: 0, to: 1, stepTime: 1.0),
      PlayerState.attacking: spriteSheet.createAnimation(row: 1, from: 1, to: 2, stepTime: 0.2, loop: false),
    };

    current = PlayerState.idle;
    
    // Caja de colisión del cuerpo (la hacemos invisible por si acaso)
    add(RectangleHitbox(size: Vector2(40, 70), position: Vector2(30, 30))..renderShape = false);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _attackCooldown.update(dt);
    _invulnerabilityTimer.update(dt);

    if (_isInvulnerable) {
      _blinkTime += dt;
      opacity = (_blinkTime * 10 % 2).floor() == 0 ? 0.3 : 1.0;
    } else {
      opacity = 1.0;
    }

    if (!_isOnGround) {
      _velocity.y += _gravity * dt;
    }

    position += _velocity * dt;
    position.x = position.x
        .clamp(size.x / 2, AztecAdventureGame.virtualResolution.x - size.x / 2)
        .toDouble();

    if (_isAttacking) {
      current = PlayerState.attacking;
    } else if (!_isOnGround) {
      current = PlayerState.jumping;
    } else if (_velocity.x != 0) {
      current = PlayerState.running;
    } else {
      current = PlayerState.idle;
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);

    if (other is Obstacle || other is Platform) { 
      if (_velocity.y > 0) {
        final playerRect = toAbsoluteRect();
        final otherRect = other.toAbsoluteRect();

        if (playerRect.bottom > otherRect.top && playerRect.top < otherRect.top) {
          _isOnGround = true;
          _velocity.y = 0;
          position.y = otherRect.top - (size.y / 2) + 15;
        }
      }
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);
    if (other is Obstacle || other is Platform) {
      _isOnGround = false;
    }
  }

  void jump() {
    if (_isOnGround) {
      _velocity.y = -_jumpForce;
      _isOnGround = false;
    }
  }

  void move(PlayerDirection direction) {
    if (direction == PlayerDirection.none) {
      _velocity.x = 0;
    } else if (direction == PlayerDirection.left) {
      _velocity.x = -_moveSpeed;
      scale.x = -1;
    } else if (direction == PlayerDirection.right) {
      _velocity.x = _moveSpeed;
      scale.x = 1;
    }
  }

  void attack() {
    if (!_attackCooldown.isRunning()) {
      _attackCooldown.start();
      _isAttacking = true;

      final direction = scale.x > 0 ? 1.0 : -1.0;
      _attackHitbox = RectangleHitbox(
        position: Vector2(direction * 50, 20),
        size: Vector2(60, 80),
      )
        ..collisionType = CollisionType.passive
        ..renderShape = false; // ✨ ¡ESTO OCULTA EL CUADRO ROJO! ✨
        
      add(_attackHitbox!);

      Future.delayed(const Duration(milliseconds: 400)).then((_) {
        _isAttacking = false;
        if (_attackHitbox?.isMounted ?? false) {
          remove(_attackHitbox!);
          _attackHitbox = null;
        }
      });
    }
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    final isHitboxAttacking = _attackHitbox != null;

    if (isHitboxAttacking && other is Enemy) {
      if (other.isMounted) {
        other.removeFromParent();
        game.onEnemyDefeated();
      }
    }

    if (other is EnemyBullet) {
      other.removeFromParent();
      if (!_isInvulnerable) {
        game.takeDamage();
        _isInvulnerable = true;
        _invulnerabilityTimer.start();
      }
    }
  }
}