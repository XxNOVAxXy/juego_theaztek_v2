import 'package:aztec_slug/game/enemy.dart';
import 'package:aztec_slug/game/player.dart';
import 'package:aztec_slug/game/obstacle.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/parallax.dart';
import 'package:flutter/foundation.dart'; // Para ValueNotifier
import 'dart:math';
import 'package:flutter/painting.dart';

class AztecAdventureGame extends FlameGame with HasCollisionDetection {
  Player? player;
  final random = Random();

  int enemiesToDefeat = 10;
  int enemiesDefeated = 0;
  bool bossSpawned = false;

  // --- SISTEMA DE VIDAS ---
  final ValueNotifier<int> health = ValueNotifier<int>(3);

  static final Vector2 virtualResolution = Vector2(1280, 720);

  // ✨ NUEVO: Variables para recibir la skin desde la pantalla de Flutter
  final String characterId;
  final String imagePath;

  // ✨ NUEVO: Pedimos la skin obligatoriamente al crear el juego
  AztecAdventureGame({
    required this.characterId,
    required this.imagePath,
  }) : super(
          world: World(),
          camera: CameraComponent.withFixedResolution(
            width: virtualResolution.x,
            height: virtualResolution.y,
          ),
        );

  @override
  Future<void> onLoad() async {
    super.onLoad();

    camera.world = world;
    camera.viewfinder.position =
        Vector2(virtualResolution.x / 2, virtualResolution.y / 2);

    final parallax = await loadParallaxComponent(
      [
        ParallaxImageData('background_jungle.png'),
        ParallaxImageData('background_ruins.png'),
      ],
      baseVelocity: Vector2.zero(),
      size: virtualResolution,
    );
    camera.backdrop.add(parallax);

    world.add(ScreenHitbox());

    final screenWidth = virtualResolution.x;
    final screenHeight = virtualResolution.y;
    const double platformWidth = 64.0;
    const double platformHeight = 64.0;

    for (var i = 0; i * platformWidth < screenWidth; i++) {
      world.add(Platform(
          position: Vector2(i * platformWidth, screenHeight - platformHeight)));
    }

    final List<Vector2> spawnPoints = [];
    spawnPoints.add(Vector2(50, screenHeight - platformHeight - 32));
    spawnPoints
        .add(Vector2(screenWidth - 50, screenHeight - platformHeight - 32));

    const originalObstacleWidth = 1270.0;
    const originalObstacleHeight = 293.0;
    const newObstacleWidth = 256.0;

    final obstacleSize = Vector2(newObstacleWidth,
        newObstacleWidth * (originalObstacleHeight / originalObstacleWidth));

    final plat1Pos = Vector2(screenWidth * 0.1, screenHeight * 0.7);
    world.add(Obstacle(position: plat1Pos, size: obstacleSize));
    spawnPoints.add(Vector2(plat1Pos.x + obstacleSize.x / 2, plat1Pos.y - 32));

    final plat2Pos = Vector2(
        screenWidth - (screenWidth * 0.1) - obstacleSize.x, screenHeight * 0.7);
    world.add(Obstacle(position: plat2Pos, size: obstacleSize));
    spawnPoints.add(Vector2(plat2Pos.x + obstacleSize.x / 2, plat2Pos.y - 32));

    final plat3Pos =
        Vector2(screenWidth / 2 - obstacleSize.x / 2, screenHeight * 0.5);
    world.add(Obstacle(position: plat3Pos, size: obstacleSize));
    spawnPoints.add(Vector2(plat3Pos.x + obstacleSize.x / 2, plat3Pos.y - 32));

    // ✨ MAGIA: Le pasamos los datos de la skin al jugador cuando lo creamos
    player = Player(
      position: Vector2(screenWidth / 2, screenHeight - 132),
      characterId: characterId,
      imagePath: imagePath,
    );
    await world.add(player!);

    world.add(TimerComponent(
      period: 3.0,
      repeat: true,
      onTick: () => spawnEnemy(spawnPoints),
    ));

    overlays.add('Hud');
  }

  // --- LÓGICA DE DAÑO ---
  void takeDamage() {
    if (health.value > 0) {
      health.value--;
      if (health.value <= 0) {
        onPlayerDied();
      }
    }
  }

  void spawnEnemy(List<Vector2> spawnPoints) {
    if (bossSpawned || spawnPoints.isEmpty) return;

    // ¡CORRECCIÓN! Limitamos a máximo 3 enemigos a la vez
    int currentEnemies = world.children.whereType<Enemy>().length;
    if (currentEnemies >= 3) {
      return;
    }

    final spawnPoint = spawnPoints[random.nextInt(spawnPoints.length)];
    world.add(Enemy(position: spawnPoint));
  }

  void onEnemyDefeated() {
    if (bossSpawned) return;
    enemiesDefeated++;
    if (enemiesDefeated >= enemiesToDefeat) {
      spawnBoss();
    }
  }

  void spawnBoss() {
    bossSpawned = true;
    final timer = world.children.whereType<TimerComponent>().firstOrNull;
    if (timer != null) world.remove(timer);
  }

  void onPlayerDied() {
    pauseEngine();
    player?.removeFromParent();
    overlays.add('GameOver');
  }
}

class Platform extends SpriteComponent with CollisionCallbacks {
  Platform({required super.position}) : super(size: Vector2(64, 64));

  @override
  Future<void> onLoad() async {
    super.onLoad();
    sprite = await Sprite.load('platform.png');
    add(RectangleHitbox());
  }
}