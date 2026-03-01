import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/store_provider.dart';
import '../widgets/animated_sprite_sheet.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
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
          'INVENTARIO',
          style: TextStyle(
            fontFamily: 'Courier',
            fontSize: 26,
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
      ),
      body: Consumer<StoreProvider>(
        builder: (context, store, child) {
          final ownedIds = store.ownedCharacters;
          final allCharacters = store.allCharacters;

          final ownedCharacters = allCharacters
              .where((item) => ownedIds.contains(item.id))
              .toList();

          if (ownedCharacters.isEmpty) {
            return const Center(
              child: Text(
                'No tienes personajes.',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            );
          }

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 24,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final item = ownedCharacters[index];
                    final isEquipped = store.equippedCharacterId == item.id;

                    return InventoryItemCard(
                      item: item,
                      isEquipped: isEquipped,
                      onEquip: () => store.equipCharacter(item.id),
                    );
                  }, childCount: ownedCharacters.length),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class InventoryItemCard extends StatelessWidget {
  final CharacterItem item;
  final bool isEquipped;
  final VoidCallback onEquip;

  const InventoryItemCard({
    super.key,
    required this.item,
    required this.isEquipped,
    required this.onEquip,
  });

  @override
  Widget build(BuildContext context) {
    final Color borderColor = isEquipped ? Colors.amber : Colors.transparent;
    final List<BoxShadow> boxShadow = isEquipped
        ? const [
            BoxShadow(color: Colors.amber, blurRadius: 10, spreadRadius: 1)
          ]
        : [];

    return AnimatedContainer(
      duration: 300.ms,
      curve: Curves.easeOutBack,
      decoration: BoxDecoration(
        color: const Color(0xFF152A38),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 2),
        boxShadow: boxShadow,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: Center(
              child: AnimatedSpriteSheet(
                imagePath: item.imagePath,
                frameSequence: item.frameSequence,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (isEquipped)
                    const Text(
                      'EQUIPADO',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF67C246),
                      ),
                    )
                  else
                    ElevatedButton(
                      onPressed: onEquip,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(80, 26),
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: const Text(
                        'EQUIPAR',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
