import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

class Obstacle extends SpriteComponent with CollisionCallbacks {
  // El tamaño se pasará desde aztec_adventure_game.dart
  Obstacle({required super.position, required super.size});

  @override
  Future<void> onLoad() async {
    super.onLoad();
    // Cargamos la imagen de la serpiente
    sprite = await Sprite.load('obstacle.png');
    
    // El hitbox tomará el 'size' que le pasamos al constructor.
    // Esto es crucial para que coincida con el sprite recortado.
    add(RectangleHitbox());
  }
}