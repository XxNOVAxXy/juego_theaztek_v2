import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart'; // ✨ IMPORTACIÓN DE PROVIDER
import 'package:aztec_slug/game/aztec_adventure_game.dart';
import 'package:aztec_slug/game/player.dart';
import '../providers/store_provider.dart'; // ✨ IMPORTACIÓN DE TU TIENDA

class GamePlayScreen extends StatelessWidget {
  const GamePlayScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ✨ MAGIA: Leemos el inventario justo antes de arrancar el nivel
    final store = context.read<StoreProvider>();
    
    // Obtenemos el ID del personaje equipado (o el Guerrero Águila por defecto)
    final equippedId = store.equippedCharacterId ?? 'guerrero_aguila';
    
    // Buscamos toda la información (como la ruta de la imagen) de ese personaje
    final equippedCharacter = store.allCharacters.firstWhere(
      (char) => char.id == equippedId,
      orElse: () => store.allCharacters.first, // Por si ocurre algún error raro
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: GameWidget<AztecAdventureGame>(
        // ✨ ¡AQUÍ ESTÁ LA CONEXIÓN! Le pasamos los datos al juego al nacer
        game: AztecAdventureGame(
          characterId: equippedCharacter.id,
          imagePath: equippedCharacter.imagePath,
        ),
        overlayBuilderMap: {
          'Hud': (context, game) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Align(
                      alignment: Alignment.topLeft,
                      child: ValueListenableBuilder<int>(
                        valueListenable: game.health,
                        builder: (context, currentHealth, child) {
                          return Row(
                            children: List.generate(3, (index) {
                              if (index < currentHealth) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: Image.asset(
                                      'assets/images/corazon.png',
                                      width: 40,
                                      height: 40),
                                );
                              } else {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: ColorFiltered(
                                    colorFilter: const ColorFilter.matrix([
                                      0.2126, 0.7152, 0.0722, 0, 0,
                                      0.2126, 0.7152, 0.0722, 0, 0,
                                      0.2126, 0.7152, 0.0722, 0, 0,
                                      0,      0,      0,      1, 0,
                                    ]),
                                    child: Image.asset(
                                        'assets/images/corazon.png',
                                        width: 40,
                                        height: 40),
                                  ),
                                );
                              }
                            }),
                          );
                        },
                      ),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTapDown: (_) =>
                                  game.player?.move(PlayerDirection.left),
                              onTapUp: (_) =>
                                  game.player?.move(PlayerDirection.none),
                              onTapCancel: () =>
                                  game.player?.move(PlayerDirection.none),
                              child: Container(
                                padding: const EdgeInsets.all(8.0),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.3),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.arrow_back,
                                    color: Colors.white, size: 48),
                              ),
                            ),
                            const SizedBox(width: 20),
                            GestureDetector(
                              onTapDown: (_) =>
                                  game.player?.move(PlayerDirection.right),
                              onTapUp: (_) =>
                                  game.player?.move(PlayerDirection.none),
                              onTapCancel: () =>
                                  game.player?.move(PlayerDirection.none),
                              child: Container(
                                padding: const EdgeInsets.all(8.0),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.3),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.arrow_forward,
                                    color: Colors.white, size: 48),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            // Botón de Ataque
                            GestureDetector(
                              onTapDown: (_) => game.player?.attack(),
                              child: Container(
                                padding: const EdgeInsets.all(12.0),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.3),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.gpp_good,
                                    color: Colors.white, size: 48),
                              ),
                            ),
                            const SizedBox(width: 20),
                            // Botón de Salto
                            GestureDetector(
                              onTapDown: (_) => game.player?.jump(),
                              child: Container(
                                padding: const EdgeInsets.all(12.0),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.3),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.arrow_upward,
                                    color: Colors.white, size: 48),
                              ),
                            ),
                          ],
                        )
                      ],
                    )
                  ],
                ),
              ),
            );
          },
          'GameOver': (context, game) {
            return Container(
              color: Colors.black.withOpacity(0.7),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'GAME OVER',
                      style: GoogleFonts.cinzel(
                          fontSize: 64,
                          color: Colors.red.shade400,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber.shade700),
                          onPressed: () => Navigator.of(context)
                              .pushReplacementNamed('/game'),
                          child: const Text('Revivir'),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber.shade700),
                          onPressed: () =>
                              Navigator.of(context).pushReplacementNamed('/'),
                          child: const Text('Menú Principal'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        },
      ),
    );
  }
}