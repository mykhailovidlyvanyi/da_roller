// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'Кидач кубиків';

  @override
  String get languageTooltip => 'Мова';

  @override
  String get languageSystem => 'Системна';

  @override
  String get myCharacters => 'МОЇ ПЕРСОНАЖІ';

  @override
  String get noCharactersYet => 'Персонажів ще немає';

  @override
  String get unnamedCharacter => 'Персонаж без імені';

  @override
  String get openCharacterSheet => 'Відкрити аркуш персонажа';

  @override
  String get createNewCharacter => 'СТВОРИТИ ПЕРСОНАЖА';

  @override
  String get openDiceRoller => 'ВІДКРИТИ КУБИКИ';

  @override
  String get createCharacter => 'Створення персонажа';

  @override
  String get back => 'НАЗАД';

  @override
  String get next => 'ДАЛІ';

  @override
  String unableToRollDice(String error) {
    return 'Не вдалося кинути кубики: $error';
  }

  @override
  String get noBackgroundBonusForRoll =>
      'Для цього кидка немає бонусу походження.';

  @override
  String get duplicateBonusRollAgain =>
      'Такий бонус уже є. Киньте ще раз, щоб отримати інший.';

  @override
  String diceRollTooltip(String subject) {
    return 'Кинути: $subject';
  }

  @override
  String diceRerollTooltip(String subject) {
    return 'Перекинути: $subject';
  }

  @override
  String diceRollingTooltip(String subject) {
    return 'Кидок: $subject';
  }

  @override
  String diceAlreadyRolledTooltip(String subject) {
    return '$subject: уже кинуто';
  }

  @override
  String get noOptionsAvailable => 'Немає доступних варіантів.';

  @override
  String get sectionDescription => 'Опис';

  @override
  String get attributesHint =>
      'Киньте 3d6 для кожного атрибута. Сума визначає значення атрибута.';

  @override
  String attributesRolledCount(int rolled, int total) {
    return 'Кинуто $rolled з $total';
  }

  @override
  String get chooseRace => 'Оберіть расу';

  @override
  String get chooseRaceMessage =>
      'Оберіть расу зі списку, щоб побачити подробиці.';

  @override
  String get chooseGender => 'Оберіть стать';

  @override
  String get chooseGenderMessage =>
      'Оберіть стать зі списку, щоб побачити подробиці.';

  @override
  String get noBackgroundsAvailable =>
      'Для цієї раси та статі немає доступних походжень.';

  @override
  String get chooseBackground => 'Оберіть походження';

  @override
  String get chooseBackgroundMessage =>
      'Оберіть походження зі списку, щоб побачити його опис і переваги.';

  @override
  String get homeCounty => 'Батьківщина';

  @override
  String get selectHomeCounty => 'Оберіть батьківщину';

  @override
  String get selectHomeCountyToContinue =>
      'Оберіть батьківщину, щоб продовжити.';

  @override
  String get backgroundBenefits => 'Переваги походження';

  @override
  String get attribute => 'Атрибут';

  @override
  String get languages => 'Мови';

  @override
  String get focus => 'Фокус';

  @override
  String get grantedAutomatically => 'Надається автоматично:';

  @override
  String chooseOneRequired(int selected) {
    return 'Оберіть один, обов\'язково (обрано $selected/1):';
  }

  @override
  String get selectFocusToContinue => 'Оберіть фокус, щоб продовжити.';

  @override
  String get randomBackgroundBonuses => 'Випадкові бонуси походження';

  @override
  String get randomBonusesHint =>
      'Двічі киньте 2d6, щоб отримати два різні бонуси за поєднання раси та походження.';

  @override
  String get noRandomBonusesYet => 'Випадкових бонусів ще не кинуто.';

  @override
  String rollNumber(int number) {
    return 'Кидок $number';
  }

  @override
  String bonusRollSubject(int number) {
    return 'бонус $number';
  }

  @override
  String get duplicateBonusHint =>
      'Цей бонус повторює наявний. Киньте ще раз, щоб отримати інший.';

  @override
  String get bothBonusesReceived => 'Обидва випадкові бонуси отримано.';

  @override
  String bonusesReceived(int count) {
    return 'Отримано бонусів: $count/2';
  }

  @override
  String diceSum(String dice, int sum) {
    return 'Кубики: $dice = $sum';
  }

  @override
  String languageBonus(String name) {
    return 'Мова: $name';
  }

  @override
  String weaponProficiencyBonus(String group) {
    return 'Володіння зброєю: $group';
  }

  @override
  String fallbackFocusNote(String group, String focus) {
    return 'Якщо ваш клас уже дає $group, натомість ви отримуєте фокус $focus.';
  }

  @override
  String get noClassesAvailable => 'Немає доступних класів.';

  @override
  String get chooseClass => 'Оберіть клас';

  @override
  String get chooseClassMessage =>
      'Оберіть клас зі списку, щоб побачити його опис, атрибути, групи зброї та здібності класу.';

  @override
  String get attributes => 'Атрибути';

  @override
  String get primaryAttributes => 'Основні атрибути';

  @override
  String get secondaryAttributes => 'Другорядні атрибути';

  @override
  String get startingResources => 'Стартові ресурси';

  @override
  String get health => 'Здоров\'я';

  @override
  String get mana => 'Мана';

  @override
  String get weaponGroups => 'Групи зброї';

  @override
  String get classPowersLevel1 => 'Здібності класу - рівень 1';

  @override
  String chooseAdditionalWeaponGroups(int count, int selected) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count груп',
      few: '$count групи',
      one: '$count групу',
    );
    return 'Додатково оберіть $_temp0 з наведених (обрано $selected/$count):';
  }

  @override
  String choosePowerOptions(int count, int selected) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count варіантів',
      few: '$count варіанти',
      one: '$count варіант',
    );
    return 'Оберіть $_temp0 (обрано $selected/$count):';
  }

  @override
  String get failedToSelectImage => 'Не вдалося вибрати зображення персонажа.';

  @override
  String get characterPortrait => 'Портрет персонажа';

  @override
  String get changeImage => 'Змінити зображення';

  @override
  String get addImage => 'Додати зображення';

  @override
  String get removeImage => 'Прибрати зображення';

  @override
  String get portraitHint =>
      'Необов\'язково. Оберіть зображення для свого персонажа.';

  @override
  String get nameLabel => 'Ім\'я *';

  @override
  String get nameHint => 'Введіть ім\'я персонажа';

  @override
  String get ageLabel => 'Вік';

  @override
  String get ageHint => 'Введіть вік персонажа';

  @override
  String get genderLabel => 'Стать';

  @override
  String get notSelected => 'Не обрано';

  @override
  String get heightLabel => 'Зріст';

  @override
  String get heightHint => 'Введіть зріст персонажа';

  @override
  String get weightLabel => 'Вага';

  @override
  String get weightHint => 'Введіть вагу персонажа';

  @override
  String get appearanceLabel => 'Зовнішність';

  @override
  String get appearanceHint => 'Опишіть свого персонажа';

  @override
  String get nameSuggestions => 'Варіанти імен';

  @override
  String get nameSuggestionsHint =>
      'Приклади на основі вашої раси та походження. Використовуйте їх як натхнення, вигадуючи ім\'я персонажа.';

  @override
  String get femaleNames => 'Жіночі імена';

  @override
  String get maleNames => 'Чоловічі імена';

  @override
  String get goalsLabel => 'Цілі';

  @override
  String get goalsHint => 'Чого прагне ваш персонаж?';

  @override
  String get goalsHelper =>
      'Подумайте про короткострокові та довгострокові цілі. Радимо щонайменше три цілі.';

  @override
  String get relationshipsLabel => 'Стосунки';

  @override
  String get relationshipsHint => 'Опишіть зв\'язки свого персонажа...';

  @override
  String get relationshipsHelper =>
      'Подумайте про зв\'язки з іншими членами загону та важливими людьми в житті персонажа.';

  @override
  String get startingMoney => 'Стартові гроші';

  @override
  String get startingMoneySubject => 'стартові гроші';

  @override
  String get startingMoneyHint => 'Киньте 3d6, щоб визначити стартові гроші.';

  @override
  String get startingMoneyUseHint =>
      'Витратьте стартові гроші на додаткове спорядження.';

  @override
  String get startingEquipment => 'Стартове спорядження';

  @override
  String get noStartingEquipment => 'Стартового спорядження немає.';

  @override
  String quantity(int count) {
    return 'Кількість: $count';
  }

  @override
  String get chooseYourWeapons => 'Оберіть зброю';

  @override
  String get chooseWeaponsHint =>
      'Зброя, доступна вашому класу, безкоштовна. Можна обрати скільки завгодно.';

  @override
  String get noWeaponsForClass => 'Для цього класу немає доступної зброї.';

  @override
  String get unknownGroup => 'Невідома група';

  @override
  String minimumStrength(int value) {
    return 'Мінімальна Сила: $value';
  }

  @override
  String get strengthBelowRequirement => 'Ваша Сила нижча за вимогу.';

  @override
  String range(int short, int long) {
    return 'Дальність: $short/$long';
  }

  @override
  String get includes20Bolts => 'Разом із 20 болтами';

  @override
  String get includes20Arrows => 'Разом із 20 стрілами';

  @override
  String get addFree => 'Додати безкоштовно';

  @override
  String get yourWeapons => 'Ваша зброя';

  @override
  String get meleeWeapons => 'Зброя ближнього бою';

  @override
  String get rangedWeapons => 'Дистанційна зброя';

  @override
  String get armour => 'Обладунки';

  @override
  String armorStats(int rating, int penalty) {
    return 'РО $rating • Штраф $penalty';
  }

  @override
  String get availableForPurchase => 'Можна придбати';

  @override
  String get buy => 'Купити';

  @override
  String get buy20 => 'Купити 20';

  @override
  String get shields => 'Щити';

  @override
  String defenseBonus(int bonus) {
    return '+$bonus до Захисту';
  }

  @override
  String get ammunition => 'Боєприпаси';

  @override
  String get noAmmunition => 'Боєприпасів немає.';

  @override
  String costFor20(String cost) {
    return '$cost за 20';
  }

  @override
  String costPerUnit(String cost) {
    return '$cost за одиницю';
  }

  @override
  String get otherEquipment => 'Інше спорядження';

  @override
  String get goldCoins => 'Золоті монети';

  @override
  String get silverCoins => 'Срібні монети';

  @override
  String get copperCoins => 'Мідні монети';

  @override
  String get goldCoinsAbbr => 'ЗМ';

  @override
  String get silverCoinsAbbr => 'СМ';

  @override
  String get copperCoinsAbbr => 'ММ';

  @override
  String get insufficientFunds => 'Недостатньо коштів.';
}
