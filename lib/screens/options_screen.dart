import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/audio_provider.dart';
import '../widgets/menu_button.dart';

class OptionsScreen extends StatefulWidget {
  const OptionsScreen({super.key});

  @override
  State<OptionsScreen> createState() => _OptionsScreenState();
}

class _OptionsScreenState extends State<OptionsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Consumer<AudioProvider>(
            builder: (context, audio, child) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ── Header ────────────────────────────────────────────────
                  const SizedBox(height: 48),
                  const Text(
                    'OPCIONES',
                    style: TextStyle(
                      fontFamily: 'Times New Roman', // Matches StoreScreen style
                      fontSize: 48,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // ── Volume sliders ────────────────────────────────────────
                  _buildVolumeRow(
                    icon: Icons.music_note,
                    value: audio.musicVolume * 100,
                    onChanged: (v) => audio.setMusicVolume(v / 100),
                  ),
                  const SizedBox(height: 30),
                  _buildVolumeRow(
                    icon: Icons.volume_up,
                    value: audio.sfxVolume * 100,
                    onChanged: (v) => audio.setSfxVolume(v / 100),
                  ),

                  const SizedBox(height: 50),

                  // ── Back button ───────────────────────────────────────────
                  MenuButton(
                    imageAsset: 'assets/images/boton-rojo.png',
                    label: 'VOLVER',
                    width: 190,  // Mismo tamaño que en el menú principal
                    height: 48,  // Mismo tamaño que en el menú principal
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                  ),
                  const SizedBox(height: 40),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildVolumeRow({
    required IconData icon,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: Row(
        children: [
          // Icon Left
          Icon(icon, color: const Color(0xFFFFC107), size: 36),
          const SizedBox(width: 24),

          // Stacked Slider Middle
          Expanded(
            child: SizedBox(
              height: 40,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Track Image
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        // Capa de Fondo (Barra de piedra vacía)
                        Image.asset(
                          'assets/images/boton-volumen2.png',
                          width: double.infinity,
                          fit: BoxFit.fill,
                        ),
                        // Capa Frontal (Barra Verde Dinámica)
                        ClipRect(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            widthFactor: value / 100,
                            child: Image.asset(
                              'assets/images/boton-volumen.png',
                              width: double.infinity,
                              fit: BoxFit.fill,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Native invisible Slider rendering the thumb only
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 0,
                      activeTrackColor: Colors.transparent,
                      inactiveTrackColor: Colors.transparent,
                      // El color del thumb se define ahora en la clase _CustomThumbShape
                      thumbShape: const _CustomThumbShape(
                        enabledThumbRadius: 14,
                      ),
                      overlayColor: Colors.red.withAlpha(50), // Destello rojo al tocar
                    ),
                    child: Slider(
                      value: value,
                      onChanged: onChanged,
                      min: 0,
                      max: 100,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Value Right
          const SizedBox(width: 24),
          SizedBox(
            width: 40,
            child: Text(
              value.toInt().toString(),
              style: const TextStyle(fontSize: 18, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomThumbShape extends SliderComponentShape {
  final double enabledThumbRadius;

  const _CustomThumbShape({required this.enabledThumbRadius});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(enabledThumbRadius);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;

    // Sombra oscura debajo del círculo
    final paintShadow = Paint()
      ..color = Colors.black87
      ..style = PaintingStyle.fill;

    // ✨ EL CÍRCULO ROJO ✨
    final paintThumb = Paint()
      ..color = const Color(0xFFE53935) // Rojo intenso
      ..style = PaintingStyle.fill;

    // Borde oscuro
    final paintBorder = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // 1. Dibujamos la sombra
    canvas.drawCircle(
        center + const Offset(-2, 3), enabledThumbRadius, paintShadow);
    
    // 2. Dibujamos el círculo rojo
    canvas.drawCircle(center, enabledThumbRadius, paintThumb);

    // 3. Dibujamos el borde negro
    canvas.drawCircle(center, enabledThumbRadius, paintBorder);
  }
}