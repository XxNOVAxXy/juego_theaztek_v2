import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // ✨ Importación de Supabase

import 'package:aztec_slug/screens/game_play_screen.dart';
import 'package:aztec_slug/screens/login_screen.dart';
import 'providers/store_provider.dart';
import 'providers/audio_provider.dart';

// ✨ main ahora es "async"
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✨ INICIALIZAMOS SUPABASE AQUÍ ✨
  await Supabase.initialize(
    url: 'https://kpbngfurkxvqbhmekhri.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImtwYm5nZnVya3h2cWJobWVraHJpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjMxNTY5NTQsImV4cCI6MjA3ODczMjk1NH0.3jyCs-xcGFoyvYS1q8080coMae8Ls7vCsMI01srHbRc',
  );

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]).then((_) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => StoreProvider()),
          ChangeNotifierProvider(create: (_) => AudioProvider(), lazy: false),
        ],
        child: const MyApp(),
      ),
    );
  });
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'The Aztek',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/game': (context) => const GamePlayScreen(),
      },
    );
  }
}