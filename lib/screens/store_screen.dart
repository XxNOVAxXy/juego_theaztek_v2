import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:audioplayers/audioplayers.dart';

import '../providers/store_provider.dart';
import '../widgets/animated_sprite_sheet.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  String? _selectedCharacterId;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playSound(String name) async {
    try {
      await _audioPlayer.play(AssetSource('audio/$name'));
    } catch (_) {
      // Ignore if audio asset is missing
    }
  }

  void _handleSelection(String id) {
    setState(() {
      _selectedCharacterId = _selectedCharacterId == id ? null : id;
    });
  }

  Future<void> _processIAP(int amount) async {
    // Navigate to PaypalScreen
    final result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PaypalScreen()),
    );

    if (result == true && mounted) {
      context.read<StoreProvider>().addCoins(amount);
      _playSound('coin.mp3');

      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '¡+$amount Oro añadido!',
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: const Color(0xFF67C246),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E3B4D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'TIENDA',
          style: TextStyle(
            fontFamily:
                'Courier', // Using monospace/serif stand-in for pixel art feel
            fontSize: 26,
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          Consumer<StoreProvider>(
            builder: (context, store, child) {
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Row(
                  children: [
                    Text(
                      'Monedas: ${store.userCoins}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFFFFC107),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFA000),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.monetization_on,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // ── User Profile Chip ──
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white
                            .withAlpha(30), // Semitransparent background
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.grey[400],
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Sk...',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Character Grid ──
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: Consumer<StoreProvider>(
              builder: (context, store, child) {
                final characters = store.allCharacters;
                return SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.75, // Adjust height
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 24,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final item = characters[index];
                    return StoreItemCard(
                      item: item,
                      isSelected: _selectedCharacterId == item.id,
                      onSelect: () => _handleSelection(item.id),
                      playSound: _playSound,
                    );
                  }, childCount: characters.length),
                );
              },
            ),
          ),

          // ── Real Money Purchases ──
          SliverList(
            delegate: SliverChildListDelegate([
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Divider(color: Color(0xFF2E5B6D), thickness: 2),
              ),
              _buildIAPCard(
                title: 'Bolsa de Oro',
                subtitle: '1000 monedas',
                priceLabel: 'USD 0.99',
                onTap: () => _processIAP(1000),
              ),
              _buildIAPCard(
                title: 'Cofre de Oro',
                subtitle: '5000 monedas',
                priceLabel: 'USD 3.99',
                onTap: () => _processIAP(5000),
              ),
              const SizedBox(height: 32),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildIAPCard({
    required String title,
    required String subtitle,
    required String priceLabel,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF152A38),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 14, color: Color(0xFFFFC107)),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF67C246),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: Text(
              priceLabel,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Interactive Character Card Widget ─────────────────────────────────────────

class StoreItemCard extends StatefulWidget {
  final CharacterItem item;
  final bool isSelected;
  final VoidCallback onSelect;
  final Future<void> Function(String name) playSound;

  const StoreItemCard({
    super.key,
    required this.item,
    required this.isSelected,
    required this.onSelect,
    required this.playSound,
  });

  @override
  State<StoreItemCard> createState() => _StoreItemCardState();
}

class _StoreItemCardState extends State<StoreItemCard>
    with TickerProviderStateMixin {
  late final AnimationController _flipController = AnimationController(
    vsync: this,
    duration: 400.ms,
  );
  late final AnimationController _shakeController = AnimationController(
    vsync: this,
    duration: 400.ms,
  );

  bool _isProcessing = false;

  @override
  void dispose() {
    _flipController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _buy() async {
    if (_isProcessing) return;

    final provider = context.read<StoreProvider>();
    final isOwned = provider.isCharacterOwned(widget.item.id);
    if (isOwned) return;

    setState(() => _isProcessing = true);
    ScaffoldMessenger.of(context).clearSnackBars();

    if (provider.userCoins >= widget.item.price) {
      // Success
      widget.playSound('coin.mp3');

      // Perform 360 flip
      await _flipController.forward(from: 0);

      if (mounted) {
        // Update state after flip completes
        provider.buyCharacter(widget.item.id, widget.item.price);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '¡${widget.item.name} comprado!',
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: const Color(0xFF67C246),
          ),
        );
      }
    } else {
      // Failure
      widget.playSound('error.mp3');

      // Perform horizontal shake
      await _shakeController.forward(from: 0);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Fondos insuficientes',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red[800],
          ),
        );
      }
    }

    if (mounted) setState(() => _isProcessing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StoreProvider>(
      builder: (context, store, child) {
        final isOwned = store.isCharacterOwned(widget.item.id);
        final effectivelySelected = widget.isSelected && !isOwned;

        final double scaleValue = effectivelySelected ? 1.1 : 1.0;
        final Color borderColor =
            effectivelySelected ? Colors.amber : Colors.transparent;
        final List<BoxShadow> boxShadow = effectivelySelected
            ? <BoxShadow>[
                const BoxShadow(
                  color: Colors.amber,
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ]
            : <BoxShadow>[];

        // Build the physical card layout
        Widget cardContent = AnimatedOpacity(
          duration: 300.ms,
          opacity: isOwned ? 0.7 : 1.0,
          child: AnimatedContainer(
            duration: 300.ms,
            curve: Curves.easeOutBack,
            transformAlignment: Alignment.center,
            transform: Matrix4.diagonal3Values(scaleValue, scaleValue, 1.0),
            decoration: BoxDecoration(
              color: const Color(0xFF152A38),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 2),
              boxShadow: boxShadow,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated Sprite rendering
                Expanded(
                  flex: 3,
                  child: Center(
                    child: AnimatedSpriteSheet(
                      imagePath: widget.item.imagePath,
                      frameSequence: widget.item.frameSequence,
                    ),
                  ),
                ),

                // Name
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.item.name,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Price / Status
                        if (isOwned)
                          const Text(
                            'ADQUIRIDO',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF67C246),
                            ),
                          )
                        else
                          Text(
                            '${widget.item.price} Oro',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFFC107),
                            ),
                          ),

                        // Conditional Comprar Button
                        AnimatedSize(
                          duration: 200.ms,
                          child: effectivelySelected
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: ElevatedButton(
                                    onPressed: _buy,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.black,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(80, 26),
                                      padding: EdgeInsets.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ), // Slightly rounded rectangular button
                                    ),
                                    child: const Text(
                                      'COMPRAR',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

        // Apply flutter_animate triggers for flip and shake
        cardContent = cardContent
            .animate(controller: _flipController, autoPlay: false)
            .flipH(end: 1.0, duration: 400.ms, curve: Curves.easeInOut)
            .animate(controller: _shakeController, autoPlay: false)
            .shakeX(amount: 5, duration: 400.ms);

        return GestureDetector(
          onTap: isOwned ? null : widget.onSelect,
          child: cardContent,
        );
      },
    );
  }
}

// ── Paypal Mock Screen ───────────────────────────────────────────

class PaypalScreen extends StatefulWidget {
  const PaypalScreen({super.key});

  @override
  State<PaypalScreen> createState() => _PaypalScreenState();
}

class _PaypalScreenState extends State<PaypalScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Simulate initial loading state for 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isLoading ? Colors.black : Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(false),
        ),
        title: const Text(
          'Paypal Payment',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
              ),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),
                    // PayPal text logo representation
                    const Text(
                      'PayPal',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF003087),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 48),
                    const Text(
                      'Pagar con PayPal',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Ingrese su dirección de correo electrónico para empezar',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 32),
                    const TextField(
                      decoration: InputDecoration(
                        hintText: 'Correo electrónico',
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.black26),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide:
                              BorderSide(color: Color(0xFF0079C1), width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0079C1),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text(
                        'Siguiente',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF0079C1),
                      ),
                      child: const Text(
                        'Cancelar',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

// ── Animated Sprite Sheet Widget ─────────────────────────────────────────────
