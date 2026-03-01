import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/audio_provider.dart';

class MenuButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final String imageAsset;
  final double width;
  final double height;

  const MenuButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.imageAsset,
    // ✨ LA MEDIDA DORADA PARA TUS PNGs RECORTADOS ✨
    this.width = 190, 
    this.height = 48, 
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.read<AudioProvider>().playClickSound();
        onTap();
      },
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(imageAsset),
            fit: BoxFit.fill, // Se adapta perfecto porque ya no hay transparencia
          ),
        ),
        alignment: Alignment.center,
        // Un padding ligero para que el texto respire
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,      
            softWrap: false,  
            style: GoogleFonts.pressStart2p(
              fontSize: 13, // Tamaño de letra ajustado para que encaje hermoso
              color: Colors.white,
              shadows: const [
                Shadow(
                  color: Colors.black,
                  offset: Offset(2, 2),
                  blurRadius: 0,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}