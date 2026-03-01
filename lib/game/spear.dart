// lib/game/spear.dart

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:aztec_slug/game/enemy.dart';
import 'package:aztec_slug/game/aztec_adventure_game.dart';

class Spear extends SpriteComponent with CollisionCallbacks, HasGameRef<AztecAdventureGame> {
  final Vector2 velocity;

  Spear({required super.position, required this.velocity})
      : super(
          size: Vector2(48, 12), // Tamaño rectangular para una lanza
          anchor: Anchor.center,
        );

  @override
  Future<void> onLoad() async {
    super.onLoad();
    // Asegúrate de tener una imagen llamada 'spear.png' en tu carpeta assets/images
    sprite = await Sprite.load('spear.png');
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    position += velocity * dt;
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    
    // Si la lanza choca con un enemigo
    if (other is Enemy) {
      other.removeFromParent(); // Elimina al enemigo
      removeFromParent(); // Elimina la lanza
      game.onEnemyDefeated(); // Notifica al juego que un enemigo ha sido derrotado
    }
    
    // Si choca con el borde de la pantalla
    if (other is ScreenHitbox) {
      removeFromParent(); // Elimina la lanza para no acumularlas
    }
  }
}