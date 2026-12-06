// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Dice Roller';

  @override
  String get languageTooltip => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get myCharacters => 'MY CHARACTERS';

  @override
  String get noCharactersYet => 'No characters yet';

  @override
  String get unnamedCharacter => 'Unnamed character';

  @override
  String get openCharacterSheet => 'Open character sheet';

  @override
  String get createNewCharacter => 'CREATE NEW CHARACTER';

  @override
  String get openDiceRoller => 'OPEN DICE ROLLER';

  @override
  String get createCharacter => 'Create Character';

  @override
  String get back => 'BACK';

  @override
  String get next => 'NEXT';

  @override
  String unableToRollDice(String error) {
    return 'Unable to roll dice: $error';
  }

  @override
  String get noBackgroundBonusForRoll => 'No Background bonus for this roll.';

  @override
  String get duplicateBonusRollAgain =>
      'Duplicate bonus. Roll again to get a different bonus.';

  @override
  String diceRollTooltip(String subject) {
    return 'Roll $subject';
  }

  @override
  String diceRerollTooltip(String subject) {
    return 'Reroll $subject';
  }

  @override
  String diceRollingTooltip(String subject) {
    return 'Rolling $subject';
  }

  @override
  String diceAlreadyRolledTooltip(String subject) {
    return '$subject already rolled';
  }

  @override
  String get noOptionsAvailable => 'No options available.';

  @override
  String get sectionDescription => 'Description';

  @override
  String get attributesHint =>
      'Roll 3d6 for each attribute. The total sets the attribute value.';

  @override
  String attributesRolledCount(int rolled, int total) {
    return '$rolled of $total rolled';
  }

  @override
  String get chooseRace => 'Choose a race';

  @override
  String get chooseRaceMessage =>
      'Select a race from the list to see its details.';

  @override
  String get chooseGender => 'Choose a gender';

  @override
  String get chooseGenderMessage =>
      'Select a gender from the list to see its details.';

  @override
  String get noBackgroundsAvailable =>
      'No backgrounds available for this race and gender.';

  @override
  String get chooseBackground => 'Choose a background';

  @override
  String get chooseBackgroundMessage =>
      'Select a background from the list to see its description and benefits.';

  @override
  String get homeCounty => 'Home County';

  @override
  String get selectHomeCounty => 'Select Home County';

  @override
  String get selectHomeCountyToContinue => 'Select a Home County to continue.';

  @override
  String get backgroundBenefits => 'Background Benefits';

  @override
  String get attribute => 'Attribute';

  @override
  String get languages => 'Languages';

  @override
  String get focus => 'Focus';

  @override
  String get grantedAutomatically => 'Granted automatically:';

  @override
  String chooseOneRequired(int selected) {
    return 'Choose one, required ($selected/1 selected):';
  }

  @override
  String get selectFocusToContinue => 'Select a Focus to continue.';

  @override
  String get randomBackgroundBonuses => 'Random Background Bonuses';

  @override
  String get randomBonusesHint =>
      'Roll 2d6 twice to receive two different bonuses from your Race and Background combination.';

  @override
  String get noRandomBonusesYet => 'No random bonuses rolled yet.';

  @override
  String rollNumber(int number) {
    return 'Roll $number';
  }

  @override
  String bonusRollSubject(int number) {
    return 'bonus $number';
  }

  @override
  String get duplicateBonusHint =>
      'This bonus duplicates an existing one. Roll again to receive a different bonus.';

  @override
  String get bothBonusesReceived => 'Both random bonuses have been received.';

  @override
  String bonusesReceived(int count) {
    return '$count/2 bonuses received';
  }

  @override
  String diceSum(String dice, int sum) {
    return 'Dice: $dice = $sum';
  }

  @override
  String languageBonus(String name) {
    return 'Language: $name';
  }

  @override
  String weaponProficiencyBonus(String group) {
    return 'Weapon Proficiency: $group';
  }

  @override
  String fallbackFocusNote(String group, String focus) {
    return 'If your class already grants $group, you gain the $focus Focus instead.';
  }

  @override
  String get noClassesAvailable => 'No classes available.';

  @override
  String get chooseClass => 'Choose a class';

  @override
  String get chooseClassMessage =>
      'Select a class from the list to see its description, attributes, weapon groups, and class powers.';

  @override
  String get attributes => 'Attributes';

  @override
  String get primaryAttributes => 'Primary Attributes';

  @override
  String get secondaryAttributes => 'Secondary Attributes';

  @override
  String get startingResources => 'Starting Resources';

  @override
  String get health => 'Health';

  @override
  String get mana => 'Mana';

  @override
  String get weaponGroups => 'Weapon Groups';

  @override
  String get classPowersLevel1 => 'Class Powers - Level 1';

  @override
  String chooseAdditionalWeaponGroups(int count, int selected) {
    return 'Additionally, choose $count of the following groups ($selected/$count selected):';
  }

  @override
  String choosePowerOptions(int count, int selected) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count options',
      one: '1 option',
    );
    return 'Choose $_temp0 ($selected/$count selected):';
  }

  @override
  String get failedToSelectImage => 'Failed to select character image.';

  @override
  String get characterPortrait => 'Character Portrait';

  @override
  String get changeImage => 'Change Image';

  @override
  String get addImage => 'Add Image';

  @override
  String get removeImage => 'Remove Image';

  @override
  String get portraitHint => 'Optional. Choose an image for your character.';

  @override
  String get nameLabel => 'Name *';

  @override
  String get nameHint => 'Enter character name';

  @override
  String get ageLabel => 'Age';

  @override
  String get ageHint => 'Enter character age';

  @override
  String get genderLabel => 'Gender';

  @override
  String get notSelected => 'Not selected';

  @override
  String get heightLabel => 'Height';

  @override
  String get heightHint => 'Enter character height';

  @override
  String get weightLabel => 'Weight';

  @override
  String get weightHint => 'Enter character weight';

  @override
  String get appearanceLabel => 'Appearance';

  @override
  String get appearanceHint => 'Describe your character';

  @override
  String get nameSuggestions => 'Name suggestions';

  @override
  String get nameSuggestionsHint =>
      'Examples based on your race and background. Use them as inspiration when creating your character name.';

  @override
  String get femaleNames => 'Female names';

  @override
  String get maleNames => 'Male names';

  @override
  String get goalsLabel => 'Goals';

  @override
  String get goalsHint => 'What does your character want to achieve?';

  @override
  String get goalsHelper =>
      'Consider short-term and long-term goals. At least three goals are recommended.';

  @override
  String get relationshipsLabel => 'Relationships';

  @override
  String get relationshipsHint => 'Describe your character\'s connections...';

  @override
  String get relationshipsHelper =>
      'Think about bonds with other party members and important people in your character\'s life.';

  @override
  String get startingMoney => 'Starting Money';

  @override
  String get startingMoneySubject => 'starting money';

  @override
  String get startingMoneyHint => 'Roll 3d6 to determine your starting money.';

  @override
  String get startingMoneyUseHint =>
      'Use your starting money to purchase additional equipment.';

  @override
  String get startingEquipment => 'Starting Equipment';

  @override
  String get noStartingEquipment => 'No starting equipment.';

  @override
  String quantity(int count) {
    return 'Quantity: $count';
  }

  @override
  String get chooseYourWeapons => 'Choose Your Weapons';

  @override
  String get chooseWeaponsHint =>
      'Weapons available to your class are free. You can choose as many as you want.';

  @override
  String get noWeaponsForClass => 'No weapons available for this class.';

  @override
  String get unknownGroup => 'Unknown group';

  @override
  String minimumStrength(int value) {
    return 'Minimum Strength: $value';
  }

  @override
  String get strengthBelowRequirement =>
      'Your Strength is below the requirement.';

  @override
  String range(int short, int long) {
    return 'Range: $short/$long';
  }

  @override
  String get includes20Bolts => 'Includes 20 bolts';

  @override
  String get includes20Arrows => 'Includes 20 arrows';

  @override
  String get addFree => 'Add free';

  @override
  String get yourWeapons => 'Your Weapons';

  @override
  String get meleeWeapons => 'Melee Weapons';

  @override
  String get rangedWeapons => 'Ranged Weapons';

  @override
  String get armour => 'Armour';

  @override
  String armorStats(int rating, int penalty) {
    return 'AR $rating • Penalty $penalty';
  }

  @override
  String get availableForPurchase => 'Available for purchase';

  @override
  String get buy => 'Buy';

  @override
  String get buy20 => 'Buy 20';

  @override
  String get shields => 'Shields';

  @override
  String defenseBonus(int bonus) {
    return '+$bonus Defense';
  }

  @override
  String get ammunition => 'Ammunition';

  @override
  String get noAmmunition => 'No ammunition.';

  @override
  String costFor20(String cost) {
    return '$cost for 20';
  }

  @override
  String costPerUnit(String cost) {
    return '$cost per unit';
  }

  @override
  String get otherEquipment => 'Other Equipment';

  @override
  String get goldCoins => 'Gold Coins';

  @override
  String get silverCoins => 'Silver Coins';

  @override
  String get copperCoins => 'Copper Coins';

  @override
  String get goldCoinsAbbr => 'GC';

  @override
  String get silverCoinsAbbr => 'SC';

  @override
  String get copperCoinsAbbr => 'CC';

  @override
  String get insufficientFunds => 'Insufficient funds.';
}
