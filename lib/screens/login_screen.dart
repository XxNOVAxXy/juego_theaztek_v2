import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // ✨ Importación de Supabase
import '../providers/audio_provider.dart';
import 'main_menu_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // ✨ Instancia de Supabase
  final supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _setupAuthListener();
  }

  // ✨ Escucha si el usuario ya inició sesión para dejarlo pasar
  void _setupAuthListener() {
    supabase.auth.onAuthStateChange.listen((data) {
      final AuthChangeEvent event = data.event;
      if (event == AuthChangeEvent.signedIn) {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MainMenuScreen()),
          );
        }
      }
    });
  }

  // ✨ LOGIN REAL CON GOOGLE
  Future<void> _signInWithGoogle(BuildContext context) async {
    context.read<AudioProvider>().playClickSound();
    
    try {
      await supabase.auth.signInWithOAuth(
        OAuthProvider.google,
        // Tu URL de redirección exacta
        redirectTo: 'com.rolando.juegoazteca://login-callback/', 
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error con Google: $e')),
        );
      }
    }
  }

  // ✨ LOGIN REAL CON FACEBOOK
  Future<void> _signInWithFacebook(BuildContext context) async {
    context.read<AudioProvider>().playClickSound();
    
    try {
      await supabase.auth.signInWithOAuth(
        OAuthProvider.facebook,
        // Tu URL de redirección exacta
        redirectTo: 'com.rolando.juegoazteca://login-callback/', 
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error con Facebook: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/fondo-menu.png',
            fit: BoxFit.cover,
            alignment: Alignment.centerLeft,
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          const SizedBox(height: 50),
                          Text(
                            'THE AZTEK',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.pressStart2p(
                              fontSize: 46,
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
                          const SizedBox(height: 16),
                          Text(
                            'INICIAR SESIÓN',
                            style: GoogleFonts.pressStart2p(
                              fontSize: 14,
                              color: Colors.white.withAlpha(200),
                              shadows: const [
                                Shadow(
                                  blurRadius: 0,
                                  color: Colors.black,
                                  offset: Offset(2, 2),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: () => _signInWithGoogle(context),
                                child: Image.asset(
                                  'assets/images/boton-google.png',
                                  height: 95,
                                ),
                              ),
                              const SizedBox(width: 50), 
                              GestureDetector(
                                onTap: () => _signInWithFacebook(context),
                                child: Image.asset(
                                  'assets/images/boton-facebook.png',
                                  height: 95,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}