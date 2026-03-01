import 'package:flutter/foundation.dart';

class CharacterItem {
  final String id;
  final String name;
  final int price;
  final String imagePath;
  final List<int>? frameSequence;

  const CharacterItem({
    required this.id,
    required this.name,
    required this.price,
    required this.imagePath,
    this.frameSequence,
  });
}

class StoreProvider with ChangeNotifier {
  int _userCoins = 500;
  final List<String> _ownedCharacters = ['guerrero_aguila'];
  String? _equippedCharacterId = 'guerrero_aguila';

  final List<CharacterItem> _allCharacters = const [
    CharacterItem(
      id: 'guerrero_aguila',
      name: 'Guerrero Águila',
      price: 200,
      imagePath: 'assets/images/guerro-aguila.png',
    ),
    CharacterItem(
      id: 'guerrera_jaguar',
      name: 'Guerrera Jaguar',
      price: 150,
      imagePath: 'assets/images/guerrero-jaguar.png',
    ),
    CharacterItem(
      id: 'guerrero_macana',
      name: 'Guerrero Macana',
      price: 100,
      imagePath: 'assets/images/guerrero-con-mazo.png',
    ),
    CharacterItem(
      id: 'guerrero_lanza',
      name: 'Guerrero Lanza',
      price: 200,
      imagePath: 'assets/images/guerrero-lanza.png',
    ),
    CharacterItem(
      id: 'arquero_jaguar',
      name: 'Arquero Jaguar',
      price: 350,
      imagePath: 'assets/images/guerrero-arco.png',
    ),
    CharacterItem(
      id: 'sacerdote',
      name: 'Sacerdote',
      price: 500,
      imagePath: 'assets/images/mago.png',
    ),
  ];

  int get userCoins => _userCoins;
  List<String> get ownedCharacters => _ownedCharacters;
  String? get equippedCharacterId => _equippedCharacterId;
  List<CharacterItem> get allCharacters => _allCharacters;

  bool isCharacterOwned(String id) {
    return _ownedCharacters.contains(id);
  }

  void equipCharacter(String id) {
    if (isCharacterOwned(id)) {
      _equippedCharacterId = id;
      notifyListeners();
    }
  }

  bool buyCharacter(String id, int price) {
    if (isCharacterOwned(id)) return false; // Already owned
    if (_userCoins < price) return false; // Not enough coins

    _userCoins -= price;
    _ownedCharacters.add(id);
    notifyListeners();
    return true;
  }

  void addCoins(int amount) {
    _userCoins += amount;
    notifyListeners();
  }
}
