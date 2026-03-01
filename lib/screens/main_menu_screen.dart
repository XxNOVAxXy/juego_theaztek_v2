import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/menu_button.dart';
import 'login_screen.dart';
import 'options_screen.dart';
import 'store_screen.dart';
import 'inventory_screen.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/fondo-menu.png',
            fit: BoxFit.cover,
          ),
          SafeArea(
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 25),
                    child: Text(
                      'THE AZTEK',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.pressStart2p(
                        fontSize: 42,
                        color: const Color(0xFFFFD700),
                        shadows: const [
                          Shadow(
                            blurRadius: 0,
                            color: Colors.black,
                            offset: Offset(4, 4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // ✨ ANCLAMOS LA COLUMNA ABAJO A LA DERECHA ✨
                Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    // Le damos el mismo bottom (16) que tiene el botón SALIR
                    padding: const EdgeInsets.only(right: 32, bottom: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize
                          .min, // 🛑 VITAL: Evita que floten en el centro
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        MenuButton(
                          imageAsset: 'assets/images/boton_verde.png',
                          label: 'JUGAR',
                          onTap: () {
                            Navigator.of(context).pushReplacementNamed('/game');
                          },
                        ),
                        const SizedBox(height: 12),
                        MenuButton(
                          imageAsset: 'assets/images/boton-azul.png',
                          label: 'OPCIONES',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const OptionsScreen()),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        MenuButton(
                          imageAsset: 'assets/images/boton_morado.png',
                          label: 'TIENDA',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const StoreScreen()),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        MenuButton(
                          imageAsset: 'assets/images/boton-amarrillo.png',
                          label: 'INVENTARIO',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const InventoryScreen()),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        MenuButton(
                          imageAsset: 'assets/images/boton-rojo.png',
                          label: 'CERRAR SESIÓN',
                          onTap: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                  builder: (_) => const LoginScreen()),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, bottom: 16),
                    child: MenuButton(
                      imageAsset: 'assets/images/boton-rojo.png',
                      label: 'SALIR',
                      onTap: () {
                        SystemNavigator.pop();
                      },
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
}
