import 'dart:async';
import 'package:flutter/material.dart';

class AnimatedSpriteSheet extends StatefulWidget {
  final String imagePath;
  final List<int>? frameSequence;

  const AnimatedSpriteSheet(
      {super.key, required this.imagePath, this.frameSequence});

  @override
  State<AnimatedSpriteSheet> createState() => _AnimatedSpriteSheetState();
}

class _AnimatedSpriteSheetState extends State<AnimatedSpriteSheet> {
  int _frameIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (timer) {
      if (mounted) {
        setState(() {
          int maxFrames = widget.frameSequence?.length ?? 4;
          _frameIndex = (_frameIndex + 1) % maxFrames;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double frameSize = 100.0;
    int actualFrame = widget.frameSequence != null
        ? widget.frameSequence![_frameIndex]
        : _frameIndex;

    return SizedBox(
      width: frameSize,
      height: frameSize,
      child: ClipRect(
        child: Stack(
          children: [
            Positioned(
              left: (actualFrame % 2) * -frameSize,
              top: (actualFrame ~/ 2) * -frameSize,
              child: Image.asset(
                widget.imagePath,
                width: frameSize * 2,
                height: frameSize * 2,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.none,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.person,
                  color: Colors.white54,
                  size: 40,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
