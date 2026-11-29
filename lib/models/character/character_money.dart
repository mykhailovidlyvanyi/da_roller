//lib/models/character/character_money.dart

class CharacterMoney {
  final int totalCopperCoins;

  const CharacterMoney({this.totalCopperCoins = 0});

  int get goldCoins => totalCopperCoins ~/ 10000;

  int get silverCoins => (totalCopperCoins % 10000) ~/ 100;

  int get copperCoins => totalCopperCoins % 100;

  factory CharacterMoney.fromDenominations({
    int goldCoins = 0,
    int silverCoins = 0,
    int copperCoins = 0,
  }) {
    return CharacterMoney(
      totalCopperCoins: goldCoins * 10000 + silverCoins * 100 + copperCoins,
    );
  }
}
