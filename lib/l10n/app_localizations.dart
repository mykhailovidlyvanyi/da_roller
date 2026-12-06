import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('uk'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Dice Roller'**
  String get appTitle;

  /// No description provided for @languageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTooltip;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @myCharacters.
  ///
  /// In en, this message translates to:
  /// **'MY CHARACTERS'**
  String get myCharacters;

  /// No description provided for @noCharactersYet.
  ///
  /// In en, this message translates to:
  /// **'No characters yet'**
  String get noCharactersYet;

  /// No description provided for @unnamedCharacter.
  ///
  /// In en, this message translates to:
  /// **'Unnamed character'**
  String get unnamedCharacter;

  /// No description provided for @openCharacterSheet.
  ///
  /// In en, this message translates to:
  /// **'Open character sheet'**
  String get openCharacterSheet;

  /// No description provided for @createNewCharacter.
  ///
  /// In en, this message translates to:
  /// **'CREATE NEW CHARACTER'**
  String get createNewCharacter;

  /// No description provided for @openDiceRoller.
  ///
  /// In en, this message translates to:
  /// **'OPEN DICE ROLLER'**
  String get openDiceRoller;

  /// No description provided for @createCharacter.
  ///
  /// In en, this message translates to:
  /// **'Create Character'**
  String get createCharacter;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'BACK'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'NEXT'**
  String get next;

  /// No description provided for @unableToRollDice.
  ///
  /// In en, this message translates to:
  /// **'Unable to roll dice: {error}'**
  String unableToRollDice(String error);

  /// No description provided for @noBackgroundBonusForRoll.
  ///
  /// In en, this message translates to:
  /// **'No Background bonus for this roll.'**
  String get noBackgroundBonusForRoll;

  /// No description provided for @duplicateBonusRollAgain.
  ///
  /// In en, this message translates to:
  /// **'Duplicate bonus. Roll again to get a different bonus.'**
  String get duplicateBonusRollAgain;

  /// No description provided for @diceRollTooltip.
  ///
  /// In en, this message translates to:
  /// **'Roll {subject}'**
  String diceRollTooltip(String subject);

  /// No description provided for @diceRerollTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reroll {subject}'**
  String diceRerollTooltip(String subject);

  /// No description provided for @diceRollingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Rolling {subject}'**
  String diceRollingTooltip(String subject);

  /// The subject starts with a capital letter.
  ///
  /// In en, this message translates to:
  /// **'{subject} already rolled'**
  String diceAlreadyRolledTooltip(String subject);

  /// No description provided for @noOptionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No options available.'**
  String get noOptionsAvailable;

  /// No description provided for @sectionDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get sectionDescription;

  /// No description provided for @attributesHint.
  ///
  /// In en, this message translates to:
  /// **'Roll 3d6 for each attribute. The total sets the attribute value.'**
  String get attributesHint;

  /// No description provided for @attributesRolledCount.
  ///
  /// In en, this message translates to:
  /// **'{rolled} of {total} rolled'**
  String attributesRolledCount(int rolled, int total);

  /// No description provided for @chooseRace.
  ///
  /// In en, this message translates to:
  /// **'Choose a race'**
  String get chooseRace;

  /// No description provided for @chooseRaceMessage.
  ///
  /// In en, this message translates to:
  /// **'Select a race from the list to see its details.'**
  String get chooseRaceMessage;

  /// No description provided for @chooseGender.
  ///
  /// In en, this message translates to:
  /// **'Choose a gender'**
  String get chooseGender;

  /// No description provided for @chooseGenderMessage.
  ///
  /// In en, this message translates to:
  /// **'Select a gender from the list to see its details.'**
  String get chooseGenderMessage;

  /// No description provided for @noBackgroundsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No backgrounds available for this race and gender.'**
  String get noBackgroundsAvailable;

  /// No description provided for @chooseBackground.
  ///
  /// In en, this message translates to:
  /// **'Choose a background'**
  String get chooseBackground;

  /// No description provided for @chooseBackgroundMessage.
  ///
  /// In en, this message translates to:
  /// **'Select a background from the list to see its description and benefits.'**
  String get chooseBackgroundMessage;

  /// No description provided for @homeCounty.
  ///
  /// In en, this message translates to:
  /// **'Home County'**
  String get homeCounty;

  /// No description provided for @selectHomeCounty.
  ///
  /// In en, this message translates to:
  /// **'Select Home County'**
  String get selectHomeCounty;

  /// No description provided for @selectHomeCountyToContinue.
  ///
  /// In en, this message translates to:
  /// **'Select a Home County to continue.'**
  String get selectHomeCountyToContinue;

  /// No description provided for @backgroundBenefits.
  ///
  /// In en, this message translates to:
  /// **'Background Benefits'**
  String get backgroundBenefits;

  /// No description provided for @attribute.
  ///
  /// In en, this message translates to:
  /// **'Attribute'**
  String get attribute;

  /// No description provided for @languages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get languages;

  /// No description provided for @focus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get focus;

  /// No description provided for @grantedAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Granted automatically:'**
  String get grantedAutomatically;

  /// No description provided for @chooseOneRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose one, required ({selected}/1 selected):'**
  String chooseOneRequired(int selected);

  /// No description provided for @selectFocusToContinue.
  ///
  /// In en, this message translates to:
  /// **'Select a Focus to continue.'**
  String get selectFocusToContinue;

  /// No description provided for @randomBackgroundBonuses.
  ///
  /// In en, this message translates to:
  /// **'Random Background Bonuses'**
  String get randomBackgroundBonuses;

  /// No description provided for @randomBonusesHint.
  ///
  /// In en, this message translates to:
  /// **'Roll 2d6 twice to receive two different bonuses from your Race and Background combination.'**
  String get randomBonusesHint;

  /// No description provided for @noRandomBonusesYet.
  ///
  /// In en, this message translates to:
  /// **'No random bonuses rolled yet.'**
  String get noRandomBonusesYet;

  /// No description provided for @rollNumber.
  ///
  /// In en, this message translates to:
  /// **'Roll {number}'**
  String rollNumber(int number);

  /// No description provided for @bonusRollSubject.
  ///
  /// In en, this message translates to:
  /// **'bonus {number}'**
  String bonusRollSubject(int number);

  /// No description provided for @duplicateBonusHint.
  ///
  /// In en, this message translates to:
  /// **'This bonus duplicates an existing one. Roll again to receive a different bonus.'**
  String get duplicateBonusHint;

  /// No description provided for @bothBonusesReceived.
  ///
  /// In en, this message translates to:
  /// **'Both random bonuses have been received.'**
  String get bothBonusesReceived;

  /// No description provided for @bonusesReceived.
  ///
  /// In en, this message translates to:
  /// **'{count}/2 bonuses received'**
  String bonusesReceived(int count);

  /// No description provided for @diceSum.
  ///
  /// In en, this message translates to:
  /// **'Dice: {dice} = {sum}'**
  String diceSum(String dice, int sum);

  /// No description provided for @languageBonus.
  ///
  /// In en, this message translates to:
  /// **'Language: {name}'**
  String languageBonus(String name);

  /// No description provided for @weaponProficiencyBonus.
  ///
  /// In en, this message translates to:
  /// **'Weapon Proficiency: {group}'**
  String weaponProficiencyBonus(String group);

  /// No description provided for @fallbackFocusNote.
  ///
  /// In en, this message translates to:
  /// **'If your class already grants {group}, you gain the {focus} Focus instead.'**
  String fallbackFocusNote(String group, String focus);

  /// No description provided for @noClassesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No classes available.'**
  String get noClassesAvailable;

  /// No description provided for @chooseClass.
  ///
  /// In en, this message translates to:
  /// **'Choose a class'**
  String get chooseClass;

  /// No description provided for @chooseClassMessage.
  ///
  /// In en, this message translates to:
  /// **'Select a class from the list to see its description, attributes, weapon groups, and class powers.'**
  String get chooseClassMessage;

  /// No description provided for @attributes.
  ///
  /// In en, this message translates to:
  /// **'Attributes'**
  String get attributes;

  /// No description provided for @primaryAttributes.
  ///
  /// In en, this message translates to:
  /// **'Primary Attributes'**
  String get primaryAttributes;

  /// No description provided for @secondaryAttributes.
  ///
  /// In en, this message translates to:
  /// **'Secondary Attributes'**
  String get secondaryAttributes;

  /// No description provided for @startingResources.
  ///
  /// In en, this message translates to:
  /// **'Starting Resources'**
  String get startingResources;

  /// No description provided for @health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get health;

  /// No description provided for @mana.
  ///
  /// In en, this message translates to:
  /// **'Mana'**
  String get mana;

  /// No description provided for @weaponGroups.
  ///
  /// In en, this message translates to:
  /// **'Weapon Groups'**
  String get weaponGroups;

  /// No description provided for @classPowersLevel1.
  ///
  /// In en, this message translates to:
  /// **'Class Powers - Level 1'**
  String get classPowersLevel1;

  /// No description provided for @chooseAdditionalWeaponGroups.
  ///
  /// In en, this message translates to:
  /// **'Additionally, choose {count} of the following groups ({selected}/{count} selected):'**
  String chooseAdditionalWeaponGroups(int count, int selected);

  /// No description provided for @choosePowerOptions.
  ///
  /// In en, this message translates to:
  /// **'Choose {count, plural, =1{1 option} other{{count} options}} ({selected}/{count} selected):'**
  String choosePowerOptions(int count, int selected);

  /// No description provided for @failedToSelectImage.
  ///
  /// In en, this message translates to:
  /// **'Failed to select character image.'**
  String get failedToSelectImage;

  /// No description provided for @characterPortrait.
  ///
  /// In en, this message translates to:
  /// **'Character Portrait'**
  String get characterPortrait;

  /// No description provided for @changeImage.
  ///
  /// In en, this message translates to:
  /// **'Change Image'**
  String get changeImage;

  /// No description provided for @addImage.
  ///
  /// In en, this message translates to:
  /// **'Add Image'**
  String get addImage;

  /// No description provided for @removeImage.
  ///
  /// In en, this message translates to:
  /// **'Remove Image'**
  String get removeImage;

  /// No description provided for @portraitHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Choose an image for your character.'**
  String get portraitHint;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get nameLabel;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter character name'**
  String get nameHint;

  /// No description provided for @ageLabel.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get ageLabel;

  /// No description provided for @ageHint.
  ///
  /// In en, this message translates to:
  /// **'Enter character age'**
  String get ageHint;

  /// No description provided for @genderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get genderLabel;

  /// No description provided for @notSelected.
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get notSelected;

  /// No description provided for @heightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get heightLabel;

  /// No description provided for @heightHint.
  ///
  /// In en, this message translates to:
  /// **'Enter character height'**
  String get heightHint;

  /// No description provided for @weightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weightLabel;

  /// No description provided for @weightHint.
  ///
  /// In en, this message translates to:
  /// **'Enter character weight'**
  String get weightHint;

  /// No description provided for @appearanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceLabel;

  /// No description provided for @appearanceHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your character'**
  String get appearanceHint;

  /// No description provided for @nameSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Name suggestions'**
  String get nameSuggestions;

  /// No description provided for @nameSuggestionsHint.
  ///
  /// In en, this message translates to:
  /// **'Examples based on your race and background. Use them as inspiration when creating your character name.'**
  String get nameSuggestionsHint;

  /// No description provided for @femaleNames.
  ///
  /// In en, this message translates to:
  /// **'Female names'**
  String get femaleNames;

  /// No description provided for @maleNames.
  ///
  /// In en, this message translates to:
  /// **'Male names'**
  String get maleNames;

  /// No description provided for @goalsLabel.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goalsLabel;

  /// No description provided for @goalsHint.
  ///
  /// In en, this message translates to:
  /// **'What does your character want to achieve?'**
  String get goalsHint;

  /// No description provided for @goalsHelper.
  ///
  /// In en, this message translates to:
  /// **'Consider short-term and long-term goals. At least three goals are recommended.'**
  String get goalsHelper;

  /// No description provided for @relationshipsLabel.
  ///
  /// In en, this message translates to:
  /// **'Relationships'**
  String get relationshipsLabel;

  /// No description provided for @relationshipsHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your character\'s connections...'**
  String get relationshipsHint;

  /// No description provided for @relationshipsHelper.
  ///
  /// In en, this message translates to:
  /// **'Think about bonds with other party members and important people in your character\'s life.'**
  String get relationshipsHelper;

  /// No description provided for @startingMoney.
  ///
  /// In en, this message translates to:
  /// **'Starting Money'**
  String get startingMoney;

  /// No description provided for @startingMoneySubject.
  ///
  /// In en, this message translates to:
  /// **'starting money'**
  String get startingMoneySubject;

  /// No description provided for @startingMoneyHint.
  ///
  /// In en, this message translates to:
  /// **'Roll 3d6 to determine your starting money.'**
  String get startingMoneyHint;

  /// No description provided for @startingMoneyUseHint.
  ///
  /// In en, this message translates to:
  /// **'Use your starting money to purchase additional equipment.'**
  String get startingMoneyUseHint;

  /// No description provided for @startingEquipment.
  ///
  /// In en, this message translates to:
  /// **'Starting Equipment'**
  String get startingEquipment;

  /// No description provided for @noStartingEquipment.
  ///
  /// In en, this message translates to:
  /// **'No starting equipment.'**
  String get noStartingEquipment;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity: {count}'**
  String quantity(int count);

  /// No description provided for @chooseYourWeapons.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Weapons'**
  String get chooseYourWeapons;

  /// No description provided for @chooseWeaponsHint.
  ///
  /// In en, this message translates to:
  /// **'Weapons available to your class are free. You can choose as many as you want.'**
  String get chooseWeaponsHint;

  /// No description provided for @noWeaponsForClass.
  ///
  /// In en, this message translates to:
  /// **'No weapons available for this class.'**
  String get noWeaponsForClass;

  /// No description provided for @unknownGroup.
  ///
  /// In en, this message translates to:
  /// **'Unknown group'**
  String get unknownGroup;

  /// No description provided for @minimumStrength.
  ///
  /// In en, this message translates to:
  /// **'Minimum Strength: {value}'**
  String minimumStrength(int value);

  /// No description provided for @strengthBelowRequirement.
  ///
  /// In en, this message translates to:
  /// **'Your Strength is below the requirement.'**
  String get strengthBelowRequirement;

  /// No description provided for @range.
  ///
  /// In en, this message translates to:
  /// **'Range: {short}/{long}'**
  String range(int short, int long);

  /// No description provided for @includes20Bolts.
  ///
  /// In en, this message translates to:
  /// **'Includes 20 bolts'**
  String get includes20Bolts;

  /// No description provided for @includes20Arrows.
  ///
  /// In en, this message translates to:
  /// **'Includes 20 arrows'**
  String get includes20Arrows;

  /// No description provided for @addFree.
  ///
  /// In en, this message translates to:
  /// **'Add free'**
  String get addFree;

  /// No description provided for @yourWeapons.
  ///
  /// In en, this message translates to:
  /// **'Your Weapons'**
  String get yourWeapons;

  /// No description provided for @meleeWeapons.
  ///
  /// In en, this message translates to:
  /// **'Melee Weapons'**
  String get meleeWeapons;

  /// No description provided for @rangedWeapons.
  ///
  /// In en, this message translates to:
  /// **'Ranged Weapons'**
  String get rangedWeapons;

  /// No description provided for @armour.
  ///
  /// In en, this message translates to:
  /// **'Armour'**
  String get armour;

  /// No description provided for @armorStats.
  ///
  /// In en, this message translates to:
  /// **'AR {rating} • Penalty {penalty}'**
  String armorStats(int rating, int penalty);

  /// No description provided for @availableForPurchase.
  ///
  /// In en, this message translates to:
  /// **'Available for purchase'**
  String get availableForPurchase;

  /// No description provided for @buy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buy;

  /// No description provided for @buy20.
  ///
  /// In en, this message translates to:
  /// **'Buy 20'**
  String get buy20;

  /// No description provided for @shields.
  ///
  /// In en, this message translates to:
  /// **'Shields'**
  String get shields;

  /// No description provided for @defenseBonus.
  ///
  /// In en, this message translates to:
  /// **'+{bonus} Defense'**
  String defenseBonus(int bonus);

  /// No description provided for @ammunition.
  ///
  /// In en, this message translates to:
  /// **'Ammunition'**
  String get ammunition;

  /// No description provided for @noAmmunition.
  ///
  /// In en, this message translates to:
  /// **'No ammunition.'**
  String get noAmmunition;

  /// No description provided for @costFor20.
  ///
  /// In en, this message translates to:
  /// **'{cost} for 20'**
  String costFor20(String cost);

  /// No description provided for @costPerUnit.
  ///
  /// In en, this message translates to:
  /// **'{cost} per unit'**
  String costPerUnit(String cost);

  /// No description provided for @otherEquipment.
  ///
  /// In en, this message translates to:
  /// **'Other Equipment'**
  String get otherEquipment;

  /// No description provided for @goldCoins.
  ///
  /// In en, this message translates to:
  /// **'Gold Coins'**
  String get goldCoins;

  /// No description provided for @silverCoins.
  ///
  /// In en, this message translates to:
  /// **'Silver Coins'**
  String get silverCoins;

  /// No description provided for @copperCoins.
  ///
  /// In en, this message translates to:
  /// **'Copper Coins'**
  String get copperCoins;

  /// No description provided for @goldCoinsAbbr.
  ///
  /// In en, this message translates to:
  /// **'GC'**
  String get goldCoinsAbbr;

  /// No description provided for @silverCoinsAbbr.
  ///
  /// In en, this message translates to:
  /// **'SC'**
  String get silverCoinsAbbr;

  /// No description provided for @copperCoinsAbbr.
  ///
  /// In en, this message translates to:
  /// **'CC'**
  String get copperCoinsAbbr;

  /// No description provided for @insufficientFunds.
  ///
  /// In en, this message translates to:
  /// **'Insufficient funds.'**
  String get insufficientFunds;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
