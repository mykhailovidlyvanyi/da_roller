//lib/models/character/character_money.dart

class CharacterMoney {
  final int totalCopperCoins;

  CharacterMoney({this.totalCopperCoins = 0}) {
    if (totalCopperCoins < 0) {
      throw ArgumentError('Total coins cannot be negative.');
    }
  }

  int get goldCoins => totalCopperCoins ~/ 10000;

  int get silverCoins => (totalCopperCoins % 10000) ~/ 100;

  int get copperCoins => totalCopperCoins % 100;

  factory CharacterMoney.fromDenominations({
    int goldCoins = 0,
    int silverCoins = 0,
    int copperCoins = 0,
  }) {
    if (goldCoins < 0 || silverCoins < 0 || copperCoins < 0) {
      throw ArgumentError('Coin denominations cannot be negative.');
    }

    return CharacterMoney(
      totalCopperCoins: goldCoins * 10000 + silverCoins * 100 + copperCoins,
    );
  }
}
