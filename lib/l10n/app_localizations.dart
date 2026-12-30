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

  /// No description provided for @continueCharacterCreation.
  ///
  /// In en, this message translates to:
  /// **'Continue character creation'**
  String get continueCharacterCreation;

  /// No description provided for @createNewCharacter.
  ///
  /// In en, this message translates to:
  /// **'CREATE NEW CHARACTER'**
  String get createNewCharacter;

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

  /// No description provided for @saveAsDraft.
  ///
  /// In en, this message translates to:
  /// **'SAVE AS DRAFT'**
  String get saveAsDraft;

  /// No description provided for @draftSaved.
  ///
  /// In en, this message translates to:
  /// **'SAVED'**
  String get draftSaved;

  /// No description provided for @saveDraftDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Save draft?'**
  String get saveDraftDialogTitle;

  /// No description provided for @saveDraftDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'The character is not saved. Save it as a draft to continue creation later from this step?'**
  String get saveDraftDialogMessage;

  /// No description provided for @dontSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'DON\'T SAVE'**
  String get dontSaveDraft;

  /// No description provided for @saveDraft.
  ///
  /// In en, this message translates to:
  /// **'SAVE DRAFT'**
  String get saveDraft;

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

  /// No description provided for @selectHomeCountyToContinue.
  ///
  /// In en, this message translates to:
  /// **'Select a Home County to continue.'**
  String get selectHomeCountyToContinue;

  /// No description provided for @homeCountySelected.
  ///
  /// In en, this message translates to:
  /// **'Home County selected.'**
  String get homeCountySelected;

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

  /// No description provided for @chooseFocusOfCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Choose the Focus to continue.} other{Choose 1 of {count} Focuses to continue.}}'**
  String chooseFocusOfCount(int count);

  /// No description provided for @focusSelected.
  ///
  /// In en, this message translates to:
  /// **'Focus selected.'**
  String get focusSelected;

  /// No description provided for @caste.
  ///
  /// In en, this message translates to:
  /// **'Caste'**
  String get caste;

  /// No description provided for @race.
  ///
  /// In en, this message translates to:
  /// **'Race'**
  String get race;

  /// No description provided for @resistances.
  ///
  /// In en, this message translates to:
  /// **'Resistances'**
  String get resistances;

  /// No description provided for @resistanceTo.
  ///
  /// In en, this message translates to:
  /// **'Resistance: {name}'**
  String resistanceTo(String name);

  /// No description provided for @resistanceHint.
  ///
  /// In en, this message translates to:
  /// **'Tap before such a test: it counts only for your next attribute or focus test'**
  String get resistanceHint;

  /// No description provided for @greyWarden.
  ///
  /// In en, this message translates to:
  /// **'Grey Warden'**
  String get greyWarden;

  /// No description provided for @tranquil.
  ///
  /// In en, this message translates to:
  /// **'Tranquil'**
  String get tranquil;

  /// No description provided for @chooseCasteOfCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Choose the caste to continue.} other{Choose 1 of {count} castes to continue.}}'**
  String chooseCasteOfCount(int count);

  /// No description provided for @casteSelected.
  ///
  /// In en, this message translates to:
  /// **'Caste selected.'**
  String get casteSelected;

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

  /// No description provided for @notRolledYet.
  ///
  /// In en, this message translates to:
  /// **'Not rolled yet'**
  String get notRolledYet;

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

  /// No description provided for @chooseWeaponGroupsToContinue.
  ///
  /// In en, this message translates to:
  /// **'Choose {count} additional {count, plural, =1{weapon group} other{weapon groups}} to continue ({selected}/{count} selected).'**
  String chooseWeaponGroupsToContinue(int count, int selected);

  /// No description provided for @weaponGroupsSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Weapon group selected.} other{Weapon groups selected.}}'**
  String weaponGroupsSelected(int count);

  /// No description provided for @choosePowerOptionsToContinue.
  ///
  /// In en, this message translates to:
  /// **'Choose {count, plural, =1{1 option} other{{count} options}} to continue ({selected}/{count} selected).'**
  String choosePowerOptionsToContinue(int count, int selected);

  /// No description provided for @powerOptionsSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Option selected.} other{Options selected.}}'**
  String powerOptionsSelected(int count);

  /// No description provided for @talentLanguagesTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{New language} other{New languages}}'**
  String talentLanguagesTitle(int count);

  /// No description provided for @chooseLanguagesToContinue.
  ///
  /// In en, this message translates to:
  /// **'Choose {count, plural, =1{1 language} other{{count} languages}} to continue ({selected}/{count} selected).'**
  String chooseLanguagesToContinue(int count, int selected);

  /// No description provided for @languagesSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Language selected.} other{Languages selected.}}'**
  String languagesSelected(int count);

  /// No description provided for @languageKnown.
  ///
  /// In en, this message translates to:
  /// **'You already know this language.'**
  String get languageKnown;

  /// No description provided for @talentFocusesTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Focus to reroll failed tests with} other{Focuses to reroll failed tests with}}'**
  String talentFocusesTitle(int count);

  /// No description provided for @chooseTalentFocusesToContinue.
  ///
  /// In en, this message translates to:
  /// **'Choose {count, plural, =1{1 focus} other{{count} focuses}} to continue ({selected}/{count} selected).'**
  String chooseTalentFocusesToContinue(int count, int selected);

  /// No description provided for @talentFocusesSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Focus selected.} other{Focuses selected.}}'**
  String talentFocusesSelected(int count);

  /// No description provided for @talentFocusTaken.
  ///
  /// In en, this message translates to:
  /// **'This focus is already chosen for the talent.'**
  String get talentFocusTaken;

  /// No description provided for @talentFocusesChosen.
  ///
  /// In en, this message translates to:
  /// **'{talent} - rerolls failed tests: {focuses}'**
  String talentFocusesChosen(String talent, String focuses);

  /// No description provided for @talentFocusesMissing.
  ///
  /// In en, this message translates to:
  /// **'{talent}: {count, plural, =1{choose a focus} other{choose {count} focuses}}'**
  String talentFocusesMissing(int count, String talent);

  /// No description provided for @grimoire.
  ///
  /// In en, this message translates to:
  /// **'Grimoire'**
  String get grimoire;

  /// No description provided for @chooseSpellsToContinue.
  ///
  /// In en, this message translates to:
  /// **'Add {count, plural, =1{1 spell} other{{count} spells}} to the grimoire to continue ({selected}/{count} added).'**
  String chooseSpellsToContinue(int count, int selected);

  /// No description provided for @grimoireComplete.
  ///
  /// In en, this message translates to:
  /// **'The grimoire is complete.'**
  String get grimoireComplete;

  /// No description provided for @grimoireEmpty.
  ///
  /// In en, this message translates to:
  /// **'No spells yet. Choose a spell from the list and add it to the grimoire.'**
  String get grimoireEmpty;

  /// No description provided for @noSpellsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No spells available.'**
  String get noSpellsAvailable;

  /// No description provided for @chooseSpell.
  ///
  /// In en, this message translates to:
  /// **'Choose a spell'**
  String get chooseSpell;

  /// No description provided for @chooseSpellMessage.
  ///
  /// In en, this message translates to:
  /// **'Select a spell from the list to see its description and add it to the grimoire.'**
  String get chooseSpellMessage;

  /// No description provided for @addToGrimoire.
  ///
  /// In en, this message translates to:
  /// **'Add to Grimoire'**
  String get addToGrimoire;

  /// No description provided for @removeFromGrimoire.
  ///
  /// In en, this message translates to:
  /// **'Remove from Grimoire'**
  String get removeFromGrimoire;

  /// No description provided for @grimoireFullHint.
  ///
  /// In en, this message translates to:
  /// **'The grimoire is full. Remove a spell to add another one.'**
  String get grimoireFullHint;

  /// No description provided for @spellManaCost.
  ///
  /// In en, this message translates to:
  /// **'Mana cost'**
  String get spellManaCost;

  /// No description provided for @spellCastingTime.
  ///
  /// In en, this message translates to:
  /// **'Casting time'**
  String get spellCastingTime;

  /// No description provided for @spellTargetNumber.
  ///
  /// In en, this message translates to:
  /// **'Target number'**
  String get spellTargetNumber;

  /// No description provided for @spellTest.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get spellTest;

  /// No description provided for @spellPrerequisites.
  ///
  /// In en, this message translates to:
  /// **'Requirements'**
  String get spellPrerequisites;

  /// No description provided for @spellInGrimoire.
  ///
  /// In en, this message translates to:
  /// **'Already in the grimoire'**
  String get spellInGrimoire;

  /// No description provided for @spellRequires.
  ///
  /// In en, this message translates to:
  /// **'Requires: {requirements}'**
  String spellRequires(String requirements);

  /// No description provided for @levelUpChooseSpell.
  ///
  /// In en, this message translates to:
  /// **'Choose a spell'**
  String get levelUpChooseSpell;

  /// No description provided for @spells.
  ///
  /// In en, this message translates to:
  /// **'Spells'**
  String get spells;

  /// No description provided for @spellTargetNumberShort.
  ///
  /// In en, this message translates to:
  /// **'TN'**
  String get spellTargetNumberShort;

  /// No description provided for @spellResist.
  ///
  /// In en, this message translates to:
  /// **'Resist'**
  String get spellResist;

  /// No description provided for @spellPower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get spellPower;

  /// No description provided for @spellEffect.
  ///
  /// In en, this message translates to:
  /// **'Effect'**
  String get spellEffect;

  /// No description provided for @spellResistAgainst.
  ///
  /// In en, this message translates to:
  /// **'{test} vs {power}'**
  String spellResistAgainst(String test, int power);

  /// No description provided for @spellOpposedAgainst.
  ///
  /// In en, this message translates to:
  /// **'{test} vs {casterTest}'**
  String spellOpposedAgainst(String test, String casterTest);

  /// No description provided for @targetTestAwaited.
  ///
  /// In en, this message translates to:
  /// **'The target has not made its test yet'**
  String get targetTestAwaited;

  /// No description provided for @targetTestPassed.
  ///
  /// In en, this message translates to:
  /// **'The target passed its test: this spell deals no damage to them'**
  String get targetTestPassed;

  /// No description provided for @targetTestRollFirst.
  ///
  /// In en, this message translates to:
  /// **'Roll the highlighted test against {name} first'**
  String targetTestRollFirst(String name);

  /// No description provided for @targetTestRequest.
  ///
  /// In en, this message translates to:
  /// **'{name}: {spell} - roll the highlighted test'**
  String targetTestRequest(String name, String spell);

  /// No description provided for @targetTestWaitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the test of {name}'**
  String targetTestWaitingFor(String name);

  /// No description provided for @targetTestMayReroll.
  ///
  /// In en, this message translates to:
  /// **'{name} may still roll the test again'**
  String targetTestMayReroll(String name);

  /// No description provided for @testMayReroll.
  ///
  /// In en, this message translates to:
  /// **'The test has failed, but it may still be rolled again'**
  String get testMayReroll;

  /// No description provided for @targetTestWon.
  ///
  /// In en, this message translates to:
  /// **'{name} wins the opposed test'**
  String targetTestWon(String name);

  /// No description provided for @targetTestTie.
  ///
  /// In en, this message translates to:
  /// **'A tie: both roll again'**
  String get targetTestTie;

  /// No description provided for @npcTests.
  ///
  /// In en, this message translates to:
  /// **'NPC tests'**
  String get npcTests;

  /// No description provided for @npcTestAgainst.
  ///
  /// In en, this message translates to:
  /// **'{name}: {spell}'**
  String npcTestAgainst(String name, String spell);

  /// No description provided for @spellSecondaryTargets.
  ///
  /// In en, this message translates to:
  /// **'Targets ({count})'**
  String spellSecondaryTargets(int count);

  /// No description provided for @spellPickSecondaryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pick up to {count} more targets within {meters} m of the first one on the map'**
  String spellPickSecondaryTooltip(int count, int meters);

  /// No description provided for @spellPickSecondaryDone.
  ///
  /// In en, this message translates to:
  /// **'Done picking the targets'**
  String get spellPickSecondaryDone;

  /// No description provided for @areaPickButton.
  ///
  /// In en, this message translates to:
  /// **'Pick a place'**
  String get areaPickButton;

  /// No description provided for @areaPickTargetsButton.
  ///
  /// In en, this message translates to:
  /// **'Pick targets'**
  String get areaPickTargetsButton;

  /// No description provided for @areaPickTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pick on the map whom the spell works on. The Mana is spent only when you cast it ({cost} Mana)'**
  String areaPickTooltip(int cost);

  /// No description provided for @areaPickPlace.
  ///
  /// In en, this message translates to:
  /// **'Tap a hexagon to place the area'**
  String get areaPickPlace;

  /// No description provided for @areaPickTargetPlace.
  ///
  /// In en, this message translates to:
  /// **'Tap a token to place the area around it'**
  String get areaPickTargetPlace;

  /// No description provided for @areaPickDirection.
  ///
  /// In en, this message translates to:
  /// **'Tap a hexagon to pick the direction'**
  String get areaPickDirection;

  /// No description provided for @areaPickMove.
  ///
  /// In en, this message translates to:
  /// **'Tap another hexagon to move the area'**
  String get areaPickMove;

  /// No description provided for @areaPickChangeTargets.
  ///
  /// In en, this message translates to:
  /// **'Tap a token in the area to add it or take it out'**
  String get areaPickChangeTargets;

  /// No description provided for @areaPickChangeSecondary.
  ///
  /// In en, this message translates to:
  /// **'Tap a token in the area to add it or take it out. Tap the main target to start over'**
  String get areaPickChangeSecondary;

  /// No description provided for @areaPickTargets.
  ///
  /// In en, this message translates to:
  /// **'Tap the tokens to pick up to {count} targets'**
  String areaPickTargets(int count);

  /// No description provided for @castTestResults.
  ///
  /// In en, this message translates to:
  /// **'{spell}: test failed - {failed}; passed - {passed}'**
  String castTestResults(String spell, String failed, String passed);

  /// No description provided for @spellpowerValue.
  ///
  /// In en, this message translates to:
  /// **'Spellpower {power}'**
  String spellpowerValue(int power);

  /// No description provided for @spellNoResist.
  ///
  /// In en, this message translates to:
  /// **'No test. Spellpower {power}'**
  String spellNoResist(int power);

  /// No description provided for @spellCast.
  ///
  /// In en, this message translates to:
  /// **'Cast'**
  String get spellCast;

  /// No description provided for @spellCasting.
  ///
  /// In en, this message translates to:
  /// **'Casting'**
  String get spellCasting;

  /// No description provided for @spellpower.
  ///
  /// In en, this message translates to:
  /// **'Spellpower'**
  String get spellpower;

  /// No description provided for @spellCastTooltip.
  ///
  /// In en, this message translates to:
  /// **'Cast: spend {cost} Mana and roll 3d6 + Magic + focus'**
  String spellCastTooltip(int cost);

  /// No description provided for @spellRollHealing.
  ///
  /// In en, this message translates to:
  /// **'Roll healing'**
  String get spellRollHealing;

  /// No description provided for @spellCastOnSelf.
  ///
  /// In en, this message translates to:
  /// **'On yourself'**
  String get spellCastOnSelf;

  /// No description provided for @spellCastOnSelfTooltip.
  ///
  /// In en, this message translates to:
  /// **'Cast the spell on yourself ({cost} Mana)'**
  String spellCastOnSelfTooltip(int cost);

  /// No description provided for @spellCastTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get spellCastTarget;

  /// No description provided for @spellCastTargetGone.
  ///
  /// In en, this message translates to:
  /// **'{name} is out of reach now'**
  String spellCastTargetGone(String name);

  /// No description provided for @spellCastOutOfFight.
  ///
  /// In en, this message translates to:
  /// **'The casting takes longer than a turn: only out of a fight'**
  String get spellCastOutOfFight;

  /// No description provided for @spellCastFromGrimoire.
  ///
  /// In en, this message translates to:
  /// **'Cast from the grimoire'**
  String get spellCastFromGrimoire;

  /// No description provided for @revivalRefused.
  ///
  /// In en, this message translates to:
  /// **'{name} is not dying: their Health has not changed'**
  String revivalRefused(String name);

  /// No description provided for @spellStrengthen.
  ///
  /// In en, this message translates to:
  /// **'Strengthen: +{cost} Mana'**
  String spellStrengthen(int cost);

  /// No description provided for @spellWeaken.
  ///
  /// In en, this message translates to:
  /// **'Weaken: -{cost} Mana'**
  String spellWeaken(int cost);

  /// No description provided for @spellStrongest.
  ///
  /// In en, this message translates to:
  /// **'This is the strongest version'**
  String get spellStrongest;

  /// No description provided for @spellWeakest.
  ///
  /// In en, this message translates to:
  /// **'This is the weakest version'**
  String get spellWeakest;

  /// No description provided for @spellNotEnoughManaToStrengthen.
  ///
  /// In en, this message translates to:
  /// **'Not enough Mana to strengthen the spell'**
  String get spellNotEnoughManaToStrengthen;

  /// No description provided for @spellPowerStep.
  ///
  /// In en, this message translates to:
  /// **'Power {step}'**
  String spellPowerStep(int step);

  /// No description provided for @spellPenetratingShort.
  ///
  /// In en, this message translates to:
  /// **'pen.'**
  String get spellPenetratingShort;

  /// No description provided for @spellPenetratingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Penetrating damage ignores armor'**
  String get spellPenetratingTooltip;

  /// No description provided for @spellBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get spellBonus;

  /// No description provided for @spellRounds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 round} other{{count} rounds}}'**
  String spellRounds(int count);

  /// No description provided for @spellMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String spellMinutes(int count);

  /// No description provided for @spellHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String spellHours(int count);

  /// No description provided for @spellTargets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 target} other{{count} targets}}'**
  String spellTargets(int count);

  /// No description provided for @openGrimoireTooltip.
  ///
  /// In en, this message translates to:
  /// **'Open the grimoire with the full descriptions'**
  String get openGrimoireTooltip;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @diceTargetNumber.
  ///
  /// In en, this message translates to:
  /// **'TN {target}'**
  String diceTargetNumber(int target);

  /// No description provided for @diceHitTooltip.
  ///
  /// In en, this message translates to:
  /// **'The total reached the Defence of the target'**
  String get diceHitTooltip;

  /// No description provided for @diceMissTooltip.
  ///
  /// In en, this message translates to:
  /// **'The total fell short of the Defence of the target'**
  String get diceMissTooltip;

  /// No description provided for @healthNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get healthNoteLabel;

  /// No description provided for @healthNoteFull.
  ///
  /// In en, this message translates to:
  /// **'maximum'**
  String get healthNoteFull;

  /// No description provided for @healthNoteNotDying.
  ///
  /// In en, this message translates to:
  /// **'no change, not dying'**
  String get healthNoteNotDying;

  /// No description provided for @diceSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get diceSuccess;

  /// No description provided for @diceFailure.
  ///
  /// In en, this message translates to:
  /// **'Failure'**
  String get diceFailure;

  /// No description provided for @diceSuccessTooltip.
  ///
  /// In en, this message translates to:
  /// **'The total reached the target number {target}'**
  String diceSuccessTooltip(int target);

  /// No description provided for @diceFailureTooltip.
  ///
  /// In en, this message translates to:
  /// **'The total fell short of the target number {target}'**
  String diceFailureTooltip(int target);

  /// No description provided for @startingHealthSubject.
  ///
  /// In en, this message translates to:
  /// **'starting health'**
  String get startingHealthSubject;

  /// No description provided for @rollStartingHealthToContinue.
  ///
  /// In en, this message translates to:
  /// **'Roll {dice} to determine your starting Health and continue.'**
  String rollStartingHealthToContinue(String dice);

  /// No description provided for @startingHealthRolled.
  ///
  /// In en, this message translates to:
  /// **'Starting Health: {health}.'**
  String startingHealthRolled(int health);

  /// No description provided for @startingManaSubject.
  ///
  /// In en, this message translates to:
  /// **'starting mana'**
  String get startingManaSubject;

  /// No description provided for @rollStartingManaToContinue.
  ///
  /// In en, this message translates to:
  /// **'Roll {dice} to determine your starting Mana and continue.'**
  String rollStartingManaToContinue(String dice);

  /// No description provided for @startingManaRolled.
  ///
  /// In en, this message translates to:
  /// **'Starting Mana: {mana}.'**
  String startingManaRolled(int mana);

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
  /// **'Choose free weapons from the groups you are proficient in. You can choose the same weapon more than once.'**
  String get chooseWeaponsHint;

  /// No description provided for @freeWeaponsChosen.
  ///
  /// In en, this message translates to:
  /// **'Chosen: {chosen} of {total}'**
  String freeWeaponsChosen(int chosen, int total);

  /// No description provided for @mageStaffHint.
  ///
  /// In en, this message translates to:
  /// **'The Staff is given automatically and does not count.'**
  String get mageStaffHint;

  /// No description provided for @noWeaponsForClass.
  ///
  /// In en, this message translates to:
  /// **'No weapons available for your proficiencies.'**
  String get noWeaponsForClass;

  /// No description provided for @minimumStrength.
  ///
  /// In en, this message translates to:
  /// **'Minimum Strength: {value}'**
  String minimumStrength(int value);

  /// No description provided for @addFree.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get addFree;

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

  /// No description provided for @buy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buy;

  /// No description provided for @ammunitionPackName.
  ///
  /// In en, this message translates to:
  /// **'{name} (pack of 20)'**
  String ammunitionPackName(String name);

  /// No description provided for @buyOneMorePackTooltip.
  ///
  /// In en, this message translates to:
  /// **'Buy one more pack of 20 {name}'**
  String buyOneMorePackTooltip(String name);

  /// No description provided for @sellOnePackTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sell one pack of 20 {name}'**
  String sellOnePackTooltip(String name);

  /// No description provided for @chooseFreeWeaponTooltip.
  ///
  /// In en, this message translates to:
  /// **'Choose free weapon'**
  String get chooseFreeWeaponTooltip;

  /// No description provided for @addFreeWeaponTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add one more free {name} as a class weapon'**
  String addFreeWeaponTooltip(String name);

  /// No description provided for @removeFreeWeaponTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove free {name}'**
  String removeFreeWeaponTooltip(String name);

  /// No description provided for @freeWeaponLimitReachedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Free class weapon limit reached'**
  String get freeWeaponLimitReachedTooltip;

  /// No description provided for @freeWeaponCannotBeRemovedTooltip.
  ///
  /// In en, this message translates to:
  /// **'This free class weapon cannot be removed'**
  String get freeWeaponCannotBeRemovedTooltip;

  /// No description provided for @notEnoughStrengthTooltip.
  ///
  /// In en, this message translates to:
  /// **'Not enough Strength for this weapon'**
  String get notEnoughStrengthTooltip;

  /// No description provided for @buyItemTooltip.
  ///
  /// In en, this message translates to:
  /// **'Buy {name}'**
  String buyItemTooltip(String name);

  /// No description provided for @buyOneMoreTooltip.
  ///
  /// In en, this message translates to:
  /// **'Buy one more {name}'**
  String buyOneMoreTooltip(String name);

  /// No description provided for @sellOneTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sell one {name}'**
  String sellOneTooltip(String name);

  /// No description provided for @notEnoughFundsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Not enough funds'**
  String get notEnoughFundsTooltip;

  /// No description provided for @rollStartingMoneyFirstTooltip.
  ///
  /// In en, this message translates to:
  /// **'Roll starting money first'**
  String get rollStartingMoneyFirstTooltip;

  /// No description provided for @cannotSellClassItemTooltip.
  ///
  /// In en, this message translates to:
  /// **'This item cannot be sold due to class rules'**
  String get cannotSellClassItemTooltip;

  /// No description provided for @startingItemCannotBeSoldTooltip.
  ///
  /// In en, this message translates to:
  /// **'Starting equipment cannot be sold'**
  String get startingItemCannotBeSoldTooltip;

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

  /// No description provided for @weaponProficiencies.
  ///
  /// In en, this message translates to:
  /// **'Weapon Proficiencies'**
  String get weaponProficiencies;

  /// No description provided for @abilitiesAndTalents.
  ///
  /// In en, this message translates to:
  /// **'Abilities & Talents'**
  String get abilitiesAndTalents;

  /// No description provided for @equipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get equipment;

  /// No description provided for @money.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get money;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @characterNotesHint.
  ///
  /// In en, this message translates to:
  /// **'What to remember: events, names, debts, promises'**
  String get characterNotesHint;

  /// No description provided for @characterAbilities.
  ///
  /// In en, this message translates to:
  /// **'Character abilities'**
  String get characterAbilities;

  /// No description provided for @hero.
  ///
  /// In en, this message translates to:
  /// **'Hero'**
  String get hero;

  /// No description provided for @biography.
  ///
  /// In en, this message translates to:
  /// **'Biography'**
  String get biography;

  /// No description provided for @editName.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get editName;

  /// No description provided for @finishEditingName.
  ///
  /// In en, this message translates to:
  /// **'Finish editing the name'**
  String get finishEditingName;

  /// No description provided for @collapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get collapse;

  /// No description provided for @expand.
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get expand;

  /// No description provided for @focusLetter.
  ///
  /// In en, this message translates to:
  /// **'f'**
  String get focusLetter;

  /// No description provided for @rollFocusTooltip.
  ///
  /// In en, this message translates to:
  /// **'Roll a focus test'**
  String get rollFocusTooltip;

  /// No description provided for @loadingUpper.
  ///
  /// In en, this message translates to:
  /// **'LOADING...'**
  String get loadingUpper;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'ADD PHOTO'**
  String get addPhoto;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @background.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get background;

  /// No description provided for @characterClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get characterClass;

  /// No description provided for @experience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get experience;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get level;

  /// No description provided for @characterAppearanceHint.
  ///
  /// In en, this message translates to:
  /// **'Describe character appearance'**
  String get characterAppearanceHint;

  /// No description provided for @combat.
  ///
  /// In en, this message translates to:
  /// **'Combat'**
  String get combat;

  /// No description provided for @combatStatistics.
  ///
  /// In en, this message translates to:
  /// **'Combat statistics'**
  String get combatStatistics;

  /// No description provided for @defense.
  ///
  /// In en, this message translates to:
  /// **'Defense'**
  String get defense;

  /// No description provided for @defence.
  ///
  /// In en, this message translates to:
  /// **'Defence'**
  String get defence;

  /// No description provided for @shieldBonus.
  ///
  /// In en, this message translates to:
  /// **'Shield bonus'**
  String get shieldBonus;

  /// No description provided for @shieldActive.
  ///
  /// In en, this message translates to:
  /// **'Shield active'**
  String get shieldActive;

  /// No description provided for @armor.
  ///
  /// In en, this message translates to:
  /// **'Armor'**
  String get armor;

  /// No description provided for @shield.
  ///
  /// In en, this message translates to:
  /// **'Shield'**
  String get shield;

  /// No description provided for @armorPenalty.
  ///
  /// In en, this message translates to:
  /// **'Armor penalty'**
  String get armorPenalty;

  /// No description provided for @armorType.
  ///
  /// In en, this message translates to:
  /// **'Armor type'**
  String get armorType;

  /// No description provided for @armorOfType.
  ///
  /// In en, this message translates to:
  /// **'Armor ({type})'**
  String armorOfType(String type);

  /// No description provided for @leatherArmor.
  ///
  /// In en, this message translates to:
  /// **'Leather'**
  String get leatherArmor;

  /// No description provided for @mailArmor.
  ///
  /// In en, this message translates to:
  /// **'Mail'**
  String get mailArmor;

  /// No description provided for @plateArmor.
  ///
  /// In en, this message translates to:
  /// **'Plate'**
  String get plateArmor;

  /// No description provided for @movement.
  ///
  /// In en, this message translates to:
  /// **'Movement'**
  String get movement;

  /// No description provided for @speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speed;

  /// No description provided for @charge.
  ///
  /// In en, this message translates to:
  /// **'Charge'**
  String get charge;

  /// No description provided for @run.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get run;

  /// No description provided for @mounted.
  ///
  /// In en, this message translates to:
  /// **'Mounted'**
  String get mounted;

  /// No description provided for @prone.
  ///
  /// In en, this message translates to:
  /// **'Prone'**
  String get prone;

  /// No description provided for @maxHealth.
  ///
  /// In en, this message translates to:
  /// **'Max health'**
  String get maxHealth;

  /// No description provided for @currentHealth.
  ///
  /// In en, this message translates to:
  /// **'Current health'**
  String get currentHealth;

  /// No description provided for @bonusHealth.
  ///
  /// In en, this message translates to:
  /// **'Bonus health'**
  String get bonusHealth;

  /// No description provided for @bonusHealthTooltip.
  ///
  /// In en, this message translates to:
  /// **'Lost before current Health. Never below 0 and not restored by rest or healing'**
  String get bonusHealthTooltip;

  /// No description provided for @dyingRounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds until death'**
  String get dyingRounds;

  /// No description provided for @dyingRound.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String dyingRound(int round);

  /// No description provided for @dyingRoundsHint.
  ///
  /// In en, this message translates to:
  /// **'Health is 0: the character can only speak. Heal them before the rounds run out'**
  String get dyingRoundsHint;

  /// No description provided for @dyingRoundsOver.
  ///
  /// In en, this message translates to:
  /// **'No rounds left without healing'**
  String get dyingRoundsOver;

  /// No description provided for @maxMana.
  ///
  /// In en, this message translates to:
  /// **'Max mana'**
  String get maxMana;

  /// No description provided for @currentMana.
  ///
  /// In en, this message translates to:
  /// **'Current mana'**
  String get currentMana;

  /// No description provided for @clearBonusHealth.
  ///
  /// In en, this message translates to:
  /// **'Clear bonus health'**
  String get clearBonusHealth;

  /// No description provided for @clearBonusMana.
  ///
  /// In en, this message translates to:
  /// **'Clear bonus mana'**
  String get clearBonusMana;

  /// No description provided for @bonusBlockedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Health is 0: the character is dying and needs healing before getting a bonus'**
  String get bonusBlockedTooltip;

  /// No description provided for @bonusMana.
  ///
  /// In en, this message translates to:
  /// **'Bonus mana'**
  String get bonusMana;

  /// No description provided for @bonusManaTooltip.
  ///
  /// In en, this message translates to:
  /// **'Spent before current Mana. Never below 0 and not restored by rest or meditation'**
  String get bonusManaTooltip;

  /// No description provided for @damage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get damage;

  /// No description provided for @damageTaken.
  ///
  /// In en, this message translates to:
  /// **'Damage taken'**
  String get damageTaken;

  /// No description provided for @includeArmor.
  ///
  /// In en, this message translates to:
  /// **'Include armor'**
  String get includeArmor;

  /// No description provided for @penetratingDamage.
  ///
  /// In en, this message translates to:
  /// **'Penetrating damage'**
  String get penetratingDamage;

  /// No description provided for @healingReceived.
  ///
  /// In en, this message translates to:
  /// **'Healing received'**
  String get healingReceived;

  /// No description provided for @breather.
  ///
  /// In en, this message translates to:
  /// **'Breather {minutes} min'**
  String breather(int minutes);

  /// No description provided for @sleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep {hours} h'**
  String sleep(int hours);

  /// No description provided for @restManaHour.
  ///
  /// In en, this message translates to:
  /// **'Rest 1 h'**
  String get restManaHour;

  /// No description provided for @breatherTooltip.
  ///
  /// In en, this message translates to:
  /// **'Only after an encounter: {base} + Constitution ({constitution}) + level ({level}) = {total}. Restores {gain} Health'**
  String breatherTooltip(
    int base,
    int constitution,
    int level,
    int total,
    int gain,
  );

  /// No description provided for @sleepTooltip.
  ///
  /// In en, this message translates to:
  /// **'At least {hours} h of quiet sleep: {base} + Constitution ({constitution}) + level ({level}) = {total}. Restores {gain} Health'**
  String sleepTooltip(
    int hours,
    int base,
    int constitution,
    int level,
    int total,
    int gain,
  );

  /// No description provided for @restManaHourTooltip.
  ///
  /// In en, this message translates to:
  /// **'Each hour of rest or meditation: 1d6 + Magic ({magic}), rolled on the dice panel. Up to {max} Mana per roll'**
  String restManaHourTooltip(int magic, int max);

  /// No description provided for @restManaFullTooltip.
  ///
  /// In en, this message translates to:
  /// **'{hours} h of rest or meditation without a break: restores {missing} Mana'**
  String restManaFullTooltip(int hours, int missing);

  /// No description provided for @healthFullTooltip.
  ///
  /// In en, this message translates to:
  /// **'Health is full: nothing to restore'**
  String get healthFullTooltip;

  /// No description provided for @manaFullTooltip.
  ///
  /// In en, this message translates to:
  /// **'Mana is full: nothing to restore'**
  String get manaFullTooltip;

  /// No description provided for @damageTakenTooltip.
  ///
  /// In en, this message translates to:
  /// **'Subtracted after armor ({armor}): from bonus Health first, then from current Health'**
  String damageTakenTooltip(int armor);

  /// No description provided for @damageTakenNoArmorTooltip.
  ///
  /// In en, this message translates to:
  /// **'Subtracted in full, armor is not counted: from bonus Health first, then from current Health'**
  String get damageTakenNoArmorTooltip;

  /// No description provided for @damageTakenPenetratingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Penetrating damage, subtracted after half the armor ({armor}, Armor Training Master): from bonus Health first, then from current Health'**
  String damageTakenPenetratingTooltip(int armor);

  /// No description provided for @damageTakenPenetratingNoArmorTooltip.
  ///
  /// In en, this message translates to:
  /// **'Penetrating damage ignores armor, subtracted in full: from bonus Health first, then from current Health'**
  String get damageTakenPenetratingNoArmorTooltip;

  /// No description provided for @shieldBonusUntrainedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Without Weapon and Shield Style a shield gives at most +1'**
  String get shieldBonusUntrainedTooltip;

  /// No description provided for @shieldBonusFullTooltip.
  ///
  /// In en, this message translates to:
  /// **'Weapon and Shield Style: the full bonus of the shield'**
  String get shieldBonusFullTooltip;

  /// No description provided for @shieldBonusMasterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Weapon and Shield Style (Master): the bonus of the shield +1'**
  String get shieldBonusMasterTooltip;

  /// No description provided for @shieldPutAwayTooltip.
  ///
  /// In en, this message translates to:
  /// **'The shield does not protect while the bow or crossbow is drawn'**
  String get shieldPutAwayTooltip;

  /// No description provided for @damageBlockedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Health is 0: the character is already dying, there is no Health left to lose'**
  String get damageBlockedTooltip;

  /// No description provided for @healingReceivedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Potions, spells or an ally\'s help. Added to Health, up to {missing}'**
  String healingReceivedTooltip(int missing);

  /// No description provided for @healingBlockedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Health is full: nothing to heal'**
  String get healingBlockedTooltip;

  /// No description provided for @armorStrain.
  ///
  /// In en, this message translates to:
  /// **'Armor strain'**
  String get armorStrain;

  /// No description provided for @armorStrainStat.
  ///
  /// In en, this message translates to:
  /// **'Strain {strain}'**
  String armorStrainStat(int strain);

  /// No description provided for @armorStrainTooltip.
  ///
  /// In en, this message translates to:
  /// **'Extra Mana for each spell cast in the equipped armor: +{strain}'**
  String armorStrainTooltip(int strain);

  /// No description provided for @armorDexterityPenaltyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Armor penalty without the training for this armor: -{penalty} to Dexterity, its tests, attacks and Defence'**
  String armorDexterityPenaltyTooltip(int penalty);

  /// No description provided for @notEnoughManaForSpell.
  ///
  /// In en, this message translates to:
  /// **'Not enough Mana: the spell needs {total} with armor strain, only {available} left'**
  String notEnoughManaForSpell(int total, int available);

  /// No description provided for @dyingRestTooltip.
  ///
  /// In en, this message translates to:
  /// **'Health is 0: rest does not help, the character needs healing'**
  String get dyingRestTooltip;

  /// No description provided for @restManaFull.
  ///
  /// In en, this message translates to:
  /// **'Rest {hours} h'**
  String restManaFull(int hours);

  /// No description provided for @rollAttack.
  ///
  /// In en, this message translates to:
  /// **'Roll attack'**
  String get rollAttack;

  /// No description provided for @rollDamage.
  ///
  /// In en, this message translates to:
  /// **'Roll damage'**
  String get rollDamage;

  /// No description provided for @rollDamageOfFirst.
  ///
  /// In en, this message translates to:
  /// **'Roll damage against {target}. Attacks waiting for their damage: {count}'**
  String rollDamageOfFirst(String target, int count);

  /// No description provided for @removeWeapon.
  ///
  /// In en, this message translates to:
  /// **'Remove weapon'**
  String get removeWeapon;

  /// No description provided for @addWeaponDetails.
  ///
  /// In en, this message translates to:
  /// **'Add weapon details...'**
  String get addWeaponDetails;

  /// No description provided for @attack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get attack;

  /// No description provided for @attackBonus.
  ///
  /// In en, this message translates to:
  /// **'Attack Bonus'**
  String get attackBonus;

  /// No description provided for @damageModifier.
  ///
  /// In en, this message translates to:
  /// **'Damage Modifier'**
  String get damageModifier;

  /// No description provided for @focusShort.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get focusShort;

  /// No description provided for @weaponShort.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get weaponShort;

  /// No description provided for @talentShort.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get talentShort;

  /// No description provided for @equip.
  ///
  /// In en, this message translates to:
  /// **'Equip'**
  String get equip;

  /// No description provided for @unequip.
  ///
  /// In en, this message translates to:
  /// **'Unequip'**
  String get unequip;

  /// No description provided for @noRangedWeapons.
  ///
  /// In en, this message translates to:
  /// **'No ranged weapons added'**
  String get noRangedWeapons;

  /// No description provided for @rangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get rangeLabel;

  /// No description provided for @reload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reload;

  /// No description provided for @majorAction.
  ///
  /// In en, this message translates to:
  /// **'Major Action'**
  String get majorAction;

  /// No description provided for @minorAction.
  ///
  /// In en, this message translates to:
  /// **'Minor Action'**
  String get minorAction;

  /// No description provided for @usualReloadCost.
  ///
  /// In en, this message translates to:
  /// **'Usually: {cost}'**
  String usualReloadCost(String cost);

  /// No description provided for @freeAction.
  ///
  /// In en, this message translates to:
  /// **'Free Action'**
  String get freeAction;

  /// No description provided for @notApplicable.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notApplicable;

  /// No description provided for @quantityShort.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get quantityShort;

  /// No description provided for @ammunitionTypeShort.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get ammunitionTypeShort;

  /// No description provided for @notSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get notSpecified;

  /// No description provided for @removeAmmunition.
  ///
  /// In en, this message translates to:
  /// **'Remove ammunition'**
  String get removeAmmunition;

  /// No description provided for @addAmmunitionDetails.
  ///
  /// In en, this message translates to:
  /// **'Add ammunition details...'**
  String get addAmmunitionDetails;

  /// No description provided for @addAmmunition.
  ///
  /// In en, this message translates to:
  /// **'Add Ammunition'**
  String get addAmmunition;

  /// No description provided for @addMeleeWeapon.
  ///
  /// In en, this message translates to:
  /// **'Add Melee Weapon'**
  String get addMeleeWeapon;

  /// No description provided for @editItem.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editItem;

  /// No description provided for @editMeleeWeapon.
  ///
  /// In en, this message translates to:
  /// **'Edit Melee Weapon'**
  String get editMeleeWeapon;

  /// No description provided for @addRangedWeapon.
  ///
  /// In en, this message translates to:
  /// **'Add Ranged Weapon'**
  String get addRangedWeapon;

  /// No description provided for @editRangedWeapon.
  ///
  /// In en, this message translates to:
  /// **'Edit Ranged Weapon'**
  String get editRangedWeapon;

  /// No description provided for @editAmmunition.
  ///
  /// In en, this message translates to:
  /// **'Edit Ammunition'**
  String get editAmmunition;

  /// No description provided for @addMiscellaneousItem.
  ///
  /// In en, this message translates to:
  /// **'Add Miscellaneous Item'**
  String get addMiscellaneousItem;

  /// No description provided for @editMiscellaneousItem.
  ///
  /// In en, this message translates to:
  /// **'Edit Miscellaneous Item'**
  String get editMiscellaneousItem;

  /// No description provided for @addArmor.
  ///
  /// In en, this message translates to:
  /// **'Add Armor'**
  String get addArmor;

  /// No description provided for @editArmor.
  ///
  /// In en, this message translates to:
  /// **'Edit Armor'**
  String get editArmor;

  /// No description provided for @addShield.
  ///
  /// In en, this message translates to:
  /// **'Add Shield'**
  String get addShield;

  /// No description provided for @editShield.
  ///
  /// In en, this message translates to:
  /// **'Edit Shield'**
  String get editShield;

  /// No description provided for @armorRating.
  ///
  /// In en, this message translates to:
  /// **'Armor rating'**
  String get armorRating;

  /// No description provided for @shieldDefenseBonus.
  ///
  /// In en, this message translates to:
  /// **'Defense bonus'**
  String get shieldDefenseBonus;

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get itemName;

  /// No description provided for @weaponGroup.
  ///
  /// In en, this message translates to:
  /// **'Weapon Group'**
  String get weaponGroup;

  /// No description provided for @mainAttribute.
  ///
  /// In en, this message translates to:
  /// **'Main Attribute'**
  String get mainAttribute;

  /// No description provided for @minStrength.
  ///
  /// In en, this message translates to:
  /// **'Min Strength'**
  String get minStrength;

  /// No description provided for @cost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get cost;

  /// No description provided for @weaponDetails.
  ///
  /// In en, this message translates to:
  /// **'Weapon Details'**
  String get weaponDetails;

  /// No description provided for @twoHandedWeapon.
  ///
  /// In en, this message translates to:
  /// **'Two-handed'**
  String get twoHandedWeapon;

  /// No description provided for @strikeType.
  ///
  /// In en, this message translates to:
  /// **'Strike Type'**
  String get strikeType;

  /// No description provided for @strikeTypePiercing.
  ///
  /// In en, this message translates to:
  /// **'Piercing'**
  String get strikeTypePiercing;

  /// No description provided for @strikeTypeSlashing.
  ///
  /// In en, this message translates to:
  /// **'Slashing'**
  String get strikeTypeSlashing;

  /// No description provided for @strikeTypeNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get strikeTypeNone;

  /// No description provided for @mageWeapon.
  ///
  /// In en, this message translates to:
  /// **'Mage Weapon'**
  String get mageWeapon;

  /// No description provided for @shortRange.
  ///
  /// In en, this message translates to:
  /// **'Short Range'**
  String get shortRange;

  /// No description provided for @longRange.
  ///
  /// In en, this message translates to:
  /// **'Long Range'**
  String get longRange;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityLabel;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @ammunitionType.
  ///
  /// In en, this message translates to:
  /// **'Ammunition Type'**
  String get ammunitionType;

  /// No description provided for @ammunitionTypeArrows.
  ///
  /// In en, this message translates to:
  /// **'Arrows'**
  String get ammunitionTypeArrows;

  /// No description provided for @ammunitionTypeBolts.
  ///
  /// In en, this message translates to:
  /// **'Bolts'**
  String get ammunitionTypeBolts;

  /// No description provided for @noAmmunitionNeeded.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noAmmunitionNeeded;

  /// No description provided for @ammunitionDetails.
  ///
  /// In en, this message translates to:
  /// **'Ammunition Details'**
  String get ammunitionDetails;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @enterValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get enterValidNumber;

  /// No description provided for @minimumValue.
  ///
  /// In en, this message translates to:
  /// **'Minimum value is {value}'**
  String minimumValue(int value);

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get addItem;

  /// No description provided for @meleeWeapon.
  ///
  /// In en, this message translates to:
  /// **'Melee Weapon'**
  String get meleeWeapon;

  /// No description provided for @rangedWeapon.
  ///
  /// In en, this message translates to:
  /// **'Ranged Weapon'**
  String get rangedWeapon;

  /// No description provided for @miscellaneous.
  ///
  /// In en, this message translates to:
  /// **'Miscellaneous'**
  String get miscellaneous;

  /// No description provided for @deleteItem.
  ///
  /// In en, this message translates to:
  /// **'Delete item'**
  String get deleteItem;

  /// No description provided for @equipped.
  ///
  /// In en, this message translates to:
  /// **'Equipped'**
  String get equipped;

  /// No description provided for @actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actions;

  /// No description provided for @allItemTypes.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allItemTypes;

  /// No description provided for @typeFilter.
  ///
  /// In en, this message translates to:
  /// **'Type: {type}'**
  String typeFilter(String type);

  /// No description provided for @noItemsInInventory.
  ///
  /// In en, this message translates to:
  /// **'No items in inventory'**
  String get noItemsInInventory;

  /// No description provided for @searchCatalog.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchCatalog;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @nothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get nothingFound;

  /// No description provided for @createCustomItem.
  ///
  /// In en, this message translates to:
  /// **'Create custom item'**
  String get createCustomItem;

  /// No description provided for @payFromPurse.
  ///
  /// In en, this message translates to:
  /// **'Pay from purse'**
  String get payFromPurse;

  /// No description provided for @paymentAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get paymentAmount;

  /// No description provided for @purseBalance.
  ///
  /// In en, this message translates to:
  /// **'In purse: {amount}'**
  String purseBalance(String amount);

  /// No description provided for @balanceAfterPayment.
  ///
  /// In en, this message translates to:
  /// **'Left after payment: {amount}'**
  String balanceAfterPayment(String amount);

  /// No description provided for @editBeforeAdding.
  ///
  /// In en, this message translates to:
  /// **'Edit first'**
  String get editBeforeAdding;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @noFittingWeaponTooltip.
  ///
  /// In en, this message translates to:
  /// **'No weapon in the inventory uses this ammunition'**
  String get noFittingWeaponTooltip;

  /// No description provided for @noFocusesYet.
  ///
  /// In en, this message translates to:
  /// **'No focuses yet'**
  String get noFocusesYet;

  /// No description provided for @manageFocuses.
  ///
  /// In en, this message translates to:
  /// **'Manage Focuses'**
  String get manageFocuses;

  /// No description provided for @focusSourceBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get focusSourceBackground;

  /// No description provided for @focusSourceClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get focusSourceClass;

  /// No description provided for @focusSourceSpecialAbility.
  ///
  /// In en, this message translates to:
  /// **'Special ability'**
  String get focusSourceSpecialAbility;

  /// No description provided for @focusSourceCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get focusSourceCustom;

  /// No description provided for @removeGainedFocusesTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove gained focuses?'**
  String get removeGainedFocusesTitle;

  /// No description provided for @removeGainedFocusesMessage.
  ///
  /// In en, this message translates to:
  /// **'Your {attribute} focuses will be saved without:'**
  String removeGainedFocusesMessage(String attribute);

  /// No description provided for @removedGainedFocus.
  ///
  /// In en, this message translates to:
  /// **'{focus}, gained from {source}'**
  String removedGainedFocus(String focus, String source);

  /// No description provided for @manageAttributeValue.
  ///
  /// In en, this message translates to:
  /// **'Manage Value'**
  String get manageAttributeValue;

  /// No description provided for @attributeSourceRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll'**
  String get attributeSourceRoll;

  /// No description provided for @attributeSourceBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get attributeSourceBackground;

  /// No description provided for @attributeSourceBackgroundRoll.
  ///
  /// In en, this message translates to:
  /// **'Background Roll {number}'**
  String attributeSourceBackgroundRoll(int number);

  /// No description provided for @attributeSourceCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get attributeSourceCustom;

  /// No description provided for @attributeSourceNone.
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get attributeSourceNone;

  /// No description provided for @attributeAdvanceProgress.
  ///
  /// In en, this message translates to:
  /// **'Points spent: {progress} of {cost} to reach {next}'**
  String attributeAdvanceProgress(int progress, int cost, int next);

  /// No description provided for @attributeAdvancesSpent.
  ///
  /// In en, this message translates to:
  /// **'Points spent: {progress}'**
  String attributeAdvancesSpent(int progress);

  /// No description provided for @changeGainedValuesTitle.
  ///
  /// In en, this message translates to:
  /// **'Change gained values?'**
  String get changeGainedValuesTitle;

  /// No description provided for @changeGainedValuesMessage.
  ///
  /// In en, this message translates to:
  /// **'{attribute} will be saved with these changes:'**
  String changeGainedValuesMessage(String attribute);

  /// No description provided for @changedGainedValue.
  ///
  /// In en, this message translates to:
  /// **'{source}: {from} → {to}'**
  String changedGainedValue(String source, String from, String to);

  /// No description provided for @noLanguages.
  ///
  /// In en, this message translates to:
  /// **'No languages'**
  String get noLanguages;

  /// No description provided for @canSpeak.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get canSpeak;

  /// No description provided for @canRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get canRead;

  /// No description provided for @noWeaponProficiencies.
  ///
  /// In en, this message translates to:
  /// **'No weapon proficiencies'**
  String get noWeaponProficiencies;

  /// No description provided for @noTalents.
  ///
  /// In en, this message translates to:
  /// **'No talents'**
  String get noTalents;

  /// No description provided for @backToCharacters.
  ///
  /// In en, this message translates to:
  /// **'Back to characters'**
  String get backToCharacters;

  /// No description provided for @diceSkins.
  ///
  /// In en, this message translates to:
  /// **'Dice skins'**
  String get diceSkins;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @skinClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get skinClassic;

  /// No description provided for @dragonDie.
  ///
  /// In en, this message translates to:
  /// **'Dragon Die'**
  String get dragonDie;

  /// No description provided for @skinSymbolDie.
  ///
  /// In en, this message translates to:
  /// **'Symbol Die'**
  String get skinSymbolDie;

  /// No description provided for @rollAll.
  ///
  /// In en, this message translates to:
  /// **'Roll all'**
  String get rollAll;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @dieNumber.
  ///
  /// In en, this message translates to:
  /// **'Die {number}'**
  String dieNumber(int number);

  /// No description provided for @diceSumLabel.
  ///
  /// In en, this message translates to:
  /// **'Dice Sum'**
  String get diceSumLabel;

  /// No description provided for @modifier.
  ///
  /// In en, this message translates to:
  /// **'Modifier'**
  String get modifier;

  /// No description provided for @stunts.
  ///
  /// In en, this message translates to:
  /// **'Stunts'**
  String get stunts;

  /// No description provided for @stuntCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Stunt} other{{count} Stunts}}'**
  String stuntCount(int count);

  /// No description provided for @combatStunts.
  ///
  /// In en, this message translates to:
  /// **'Combat Stunts'**
  String get combatStunts;

  /// No description provided for @spellStunts.
  ///
  /// In en, this message translates to:
  /// **'Spell Stunts'**
  String get spellStunts;

  /// No description provided for @favoriteStunt.
  ///
  /// In en, this message translates to:
  /// **'Favorite stunt'**
  String get favoriteStunt;

  /// No description provided for @addFavoriteStunt.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addFavoriteStunt;

  /// No description provided for @removeFavoriteStunt.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFavoriteStunt;

  /// No description provided for @customStuntOf.
  ///
  /// In en, this message translates to:
  /// **'Only {name} has this stunt'**
  String customStuntOf(String name);

  /// No description provided for @stuntPoints.
  ///
  /// In en, this message translates to:
  /// **'Stunt points: {count}'**
  String stuntPoints(int count);

  /// No description provided for @showStunts.
  ///
  /// In en, this message translates to:
  /// **'Show stunts'**
  String get showStunts;

  /// No description provided for @closeStunts.
  ///
  /// In en, this message translates to:
  /// **'Close stunts'**
  String get closeStunts;

  /// No description provided for @dismissStunts.
  ///
  /// In en, this message translates to:
  /// **'Dismiss stunts'**
  String get dismissStunts;

  /// No description provided for @rollHistory.
  ///
  /// In en, this message translates to:
  /// **'Roll history'**
  String get rollHistory;

  /// No description provided for @showRollHistory.
  ///
  /// In en, this message translates to:
  /// **'Show the roll history'**
  String get showRollHistory;

  /// No description provided for @hideRollHistory.
  ///
  /// In en, this message translates to:
  /// **'Hide the roll history'**
  String get hideRollHistory;

  /// No description provided for @rollHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No rolls yet'**
  String get rollHistoryEmpty;

  /// No description provided for @rollHistoryAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack ({weapon})'**
  String rollHistoryAttack(String weapon);

  /// No description provided for @rollHistoryDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage ({weapon})'**
  String rollHistoryDamage(String weapon);

  /// No description provided for @rollHistoryRestMana.
  ///
  /// In en, this message translates to:
  /// **'Rest for Mana'**
  String get rollHistoryRestMana;

  /// No description provided for @rollHistorySpellcasting.
  ///
  /// In en, this message translates to:
  /// **'Cast ({spell})'**
  String rollHistorySpellcasting(String spell);

  /// No description provided for @rollHistoryHealing.
  ///
  /// In en, this message translates to:
  /// **'Healing ({spell})'**
  String rollHistoryHealing(String spell);

  /// No description provided for @rollHistoryDice.
  ///
  /// In en, this message translates to:
  /// **'Roll {count}d6'**
  String rollHistoryDice(int count);

  /// No description provided for @levelUp.
  ///
  /// In en, this message translates to:
  /// **'Level up'**
  String get levelUp;

  /// No description provided for @levelUpMaxLevelTooltip.
  ///
  /// In en, this message translates to:
  /// **'The character is at the highest level'**
  String get levelUpMaxLevelTooltip;

  /// No description provided for @levelUpInFightTooltip.
  ///
  /// In en, this message translates to:
  /// **'The level cannot be raised during a fight'**
  String get levelUpInFightTooltip;

  /// No description provided for @levelUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! {name} reaches level {level}'**
  String levelUpTitle(String name, int level);

  /// No description provided for @levelUpTitleUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! Your hero reaches level {level}'**
  String levelUpTitleUnnamed(int level);

  /// No description provided for @levelUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Make every choice of the new level to raise your hero.'**
  String get levelUpSubtitle;

  /// No description provided for @levelUpAdvanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Attribute advance'**
  String get levelUpAdvanceTitle;

  /// No description provided for @levelUpPrimaryAdvance.
  ///
  /// In en, this message translates to:
  /// **'Even level: add 1 to a primary attribute.'**
  String get levelUpPrimaryAdvance;

  /// No description provided for @levelUpSecondaryAdvance.
  ///
  /// In en, this message translates to:
  /// **'Odd level: add 1 to a secondary attribute.'**
  String get levelUpSecondaryAdvance;

  /// No description provided for @levelUpAnyAdvance.
  ///
  /// In en, this message translates to:
  /// **'Add 1 to an attribute.'**
  String get levelUpAnyAdvance;

  /// No description provided for @levelUpChooseAttribute.
  ///
  /// In en, this message translates to:
  /// **'Spend the advance point to continue.'**
  String get levelUpChooseAttribute;

  /// No description provided for @levelUpAdvancePointsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Attribute advance points to spend'**
  String get levelUpAdvancePointsTooltip;

  /// No description provided for @levelUpAdvanceProgress.
  ///
  /// In en, this message translates to:
  /// **'{attribute} {value} ({progress}/{cost} points to increase to {next})'**
  String levelUpAdvanceProgress(
    String attribute,
    int value,
    int progress,
    int cost,
    int next,
  );

  /// No description provided for @levelUpAdvanceMaxRating.
  ///
  /// In en, this message translates to:
  /// **'{attribute} {value} (cannot be raised further)'**
  String levelUpAdvanceMaxRating(String attribute, int value);

  /// No description provided for @levelUpAdvanceSpent.
  ///
  /// In en, this message translates to:
  /// **'The point goes to {attribute}.'**
  String levelUpAdvanceSpent(String attribute);

  /// No description provided for @levelUpNoAdvanceTarget.
  ///
  /// In en, this message translates to:
  /// **'No attribute of this level can be raised further.'**
  String get levelUpNoAdvanceTarget;

  /// No description provided for @levelUpSpend.
  ///
  /// In en, this message translates to:
  /// **'Spend'**
  String get levelUpSpend;

  /// No description provided for @levelUpUnspend.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get levelUpUnspend;

  /// No description provided for @levelUpAttributeChosen.
  ///
  /// In en, this message translates to:
  /// **'{attribute} grows to {value}.'**
  String levelUpAttributeChosen(String attribute, int value);

  /// No description provided for @levelUpHealthSubject.
  ///
  /// In en, this message translates to:
  /// **'health for the level'**
  String get levelUpHealthSubject;

  /// No description provided for @levelUpRollHealth.
  ///
  /// In en, this message translates to:
  /// **'Roll {dice} to gain Health.'**
  String levelUpRollHealth(String dice);

  /// No description provided for @levelUpHealthGained.
  ///
  /// In en, this message translates to:
  /// **'+{health} Health.'**
  String levelUpHealthGained(int health);

  /// No description provided for @levelUpHealthTotal.
  ///
  /// In en, this message translates to:
  /// **'Full Health: {current} + {gain} = {total}'**
  String levelUpHealthTotal(String current, String gain, String total);

  /// No description provided for @levelUpManaTotal.
  ///
  /// In en, this message translates to:
  /// **'Full Mana: {current} + {gain} = {total}'**
  String levelUpManaTotal(String current, String gain, String total);

  /// No description provided for @levelUpHealthNoRoll.
  ///
  /// In en, this message translates to:
  /// **'At levels 11-20 Health grows by Constitution only.'**
  String get levelUpHealthNoRoll;

  /// No description provided for @levelUpManaSubject.
  ///
  /// In en, this message translates to:
  /// **'mana for the level'**
  String get levelUpManaSubject;

  /// No description provided for @levelUpRollMana.
  ///
  /// In en, this message translates to:
  /// **'Roll {dice} to gain Mana.'**
  String levelUpRollMana(String dice);

  /// No description provided for @levelUpManaGained.
  ///
  /// In en, this message translates to:
  /// **'+{mana} Mana.'**
  String levelUpManaGained(int mana);

  /// No description provided for @levelUpFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get levelUpFocusTitle;

  /// No description provided for @levelUpPrimaryFocus.
  ///
  /// In en, this message translates to:
  /// **'Even level: take a focus of a primary attribute.'**
  String get levelUpPrimaryFocus;

  /// No description provided for @levelUpSecondaryFocus.
  ///
  /// In en, this message translates to:
  /// **'Odd level: take a focus of a secondary attribute.'**
  String get levelUpSecondaryFocus;

  /// No description provided for @levelUpAnyFocus.
  ///
  /// In en, this message translates to:
  /// **'Take a focus of any attribute.'**
  String get levelUpAnyFocus;

  /// No description provided for @levelUpNoFocusTarget.
  ///
  /// In en, this message translates to:
  /// **'No focus of this level is left to take.'**
  String get levelUpNoFocusTarget;

  /// No description provided for @levelUpPrimaryFocusOrImprove.
  ///
  /// In en, this message translates to:
  /// **'Even level: take or improve an existing focus of a primary attribute.'**
  String get levelUpPrimaryFocusOrImprove;

  /// No description provided for @levelUpSecondaryFocusOrImprove.
  ///
  /// In en, this message translates to:
  /// **'Odd level: take or improve an existing focus of a secondary attribute.'**
  String get levelUpSecondaryFocusOrImprove;

  /// No description provided for @levelUpAnyFocusOrImprove.
  ///
  /// In en, this message translates to:
  /// **'Take or improve an existing focus.'**
  String get levelUpAnyFocusOrImprove;

  /// No description provided for @levelUpUpgradePrimaryFocus.
  ///
  /// In en, this message translates to:
  /// **'Upgrade an existing focus of a primary attribute to +3.'**
  String get levelUpUpgradePrimaryFocus;

  /// No description provided for @levelUpUpgradeSecondaryFocus.
  ///
  /// In en, this message translates to:
  /// **'Upgrade an existing focus of a secondary attribute to +3.'**
  String get levelUpUpgradeSecondaryFocus;

  /// No description provided for @levelUpUpgradeAnyFocus.
  ///
  /// In en, this message translates to:
  /// **'Upgrade an existing focus to +3.'**
  String get levelUpUpgradeAnyFocus;

  /// No description provided for @levelUpNewFocusTab.
  ///
  /// In en, this message translates to:
  /// **'New Focus'**
  String get levelUpNewFocusTab;

  /// No description provided for @levelUpImproveFocusTab.
  ///
  /// In en, this message translates to:
  /// **'Improve Focus'**
  String get levelUpImproveFocusTab;

  /// No description provided for @levelUpFocusTaken.
  ///
  /// In en, this message translates to:
  /// **'New focus: {attribute} ({focus}) +2.'**
  String levelUpFocusTaken(String attribute, String focus);

  /// No description provided for @levelUpFocusImproved.
  ///
  /// In en, this message translates to:
  /// **'{attribute} ({focus}) improves to +3.'**
  String levelUpFocusImproved(String attribute, String focus);

  /// No description provided for @focusSourceLevel.
  ///
  /// In en, this message translates to:
  /// **'Level up'**
  String get focusSourceLevel;

  /// No description provided for @levelUpClassPowers.
  ///
  /// In en, this message translates to:
  /// **'Class powers'**
  String get levelUpClassPowers;

  /// No description provided for @levelUpChoosePower.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get levelUpChoosePower;

  /// No description provided for @levelUpChoosePowerOption.
  ///
  /// In en, this message translates to:
  /// **'Make the choice to continue.'**
  String get levelUpChoosePowerOption;

  /// No description provided for @levelUpNoPowerOptions.
  ///
  /// In en, this message translates to:
  /// **'Nothing is left to choose.'**
  String get levelUpNoPowerOptions;

  /// No description provided for @levelUpPowerOptionChosen.
  ///
  /// In en, this message translates to:
  /// **'Chosen: {option}.'**
  String levelUpPowerOptionChosen(String option);

  /// No description provided for @levelUpSpecializationPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Specializations are not supported yet, so this power gives nothing for now.'**
  String get levelUpSpecializationPlaceholder;

  /// No description provided for @weaponGroupKnown.
  ///
  /// In en, this message translates to:
  /// **'You already know this weapon group.'**
  String get weaponGroupKnown;

  /// No description provided for @levelUpDiceRollingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Wait until the dice stop rolling'**
  String get levelUpDiceRollingTooltip;

  /// No description provided for @levelUpAdvanceAlreadySpentTooltip.
  ///
  /// In en, this message translates to:
  /// **'The point already goes to {attribute}. Return it to spend it elsewhere'**
  String levelUpAdvanceAlreadySpentTooltip(String attribute);

  /// No description provided for @levelUpAdvanceMaxRatingTooltip.
  ///
  /// In en, this message translates to:
  /// **'{attribute} cannot be raised further'**
  String levelUpAdvanceMaxRatingTooltip(String attribute);

  /// No description provided for @levelUpFocusOwnedTooltip.
  ///
  /// In en, this message translates to:
  /// **'You already have this focus'**
  String get levelUpFocusOwnedTooltip;

  /// No description provided for @levelUpFocusTakenAsLevelFocusTooltip.
  ///
  /// In en, this message translates to:
  /// **'Already taken as the focus of the level'**
  String get levelUpFocusTakenAsLevelFocusTooltip;

  /// No description provided for @levelUpStillToDo.
  ///
  /// In en, this message translates to:
  /// **'Still to do: {items}.'**
  String levelUpStillToDo(String items);

  /// No description provided for @levelUpTodoAdvance.
  ///
  /// In en, this message translates to:
  /// **'spend the advance point'**
  String get levelUpTodoAdvance;

  /// No description provided for @levelUpTodoFocus.
  ///
  /// In en, this message translates to:
  /// **'choose a focus'**
  String get levelUpTodoFocus;

  /// No description provided for @levelUpTodoPower.
  ///
  /// In en, this message translates to:
  /// **'choose {power}'**
  String levelUpTodoPower(String power);

  /// No description provided for @levelUpTodoLanguages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{choose a language} other{choose {count} languages}}'**
  String levelUpTodoLanguages(int count);

  /// No description provided for @levelUpTodoHealth.
  ///
  /// In en, this message translates to:
  /// **'roll Health'**
  String get levelUpTodoHealth;

  /// No description provided for @levelUpTodoMana.
  ///
  /// In en, this message translates to:
  /// **'roll Mana'**
  String get levelUpTodoMana;

  /// No description provided for @levelUpConfirm.
  ///
  /// In en, this message translates to:
  /// **'Level up'**
  String get levelUpConfirm;

  /// No description provided for @levelUpOnceMore.
  ///
  /// In en, this message translates to:
  /// **'Level up once more'**
  String get levelUpOnceMore;

  /// No description provided for @levelUpCongratulations.
  ///
  /// In en, this message translates to:
  /// **'Congratulations!'**
  String get levelUpCongratulations;

  /// No description provided for @attributeSourceLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String attributeSourceLevel(int level);

  /// No description provided for @exportCharacter.
  ///
  /// In en, this message translates to:
  /// **'Export character'**
  String get exportCharacter;

  /// No description provided for @importCharacterButton.
  ///
  /// In en, this message translates to:
  /// **'IMPORT CHARACTER'**
  String get importCharacterButton;

  /// No description provided for @importCharacter.
  ///
  /// In en, this message translates to:
  /// **'Import character'**
  String get importCharacter;

  /// No description provided for @characterExported.
  ///
  /// In en, this message translates to:
  /// **'Character saved to a file'**
  String get characterExported;

  /// No description provided for @characterExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the file: {error}'**
  String characterExportFailed(String error);

  /// No description provided for @characterImportFailed.
  ///
  /// In en, this message translates to:
  /// **'This is not a character file or it is damaged'**
  String get characterImportFailed;

  /// No description provided for @gameTable.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get gameTable;

  /// No description provided for @joinTable.
  ///
  /// In en, this message translates to:
  /// **'Join a table'**
  String get joinTable;

  /// No description provided for @tablePublishKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Publish key'**
  String get tablePublishKeyLabel;

  /// No description provided for @tableSubscribeKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Subscribe key'**
  String get tableSubscribeKeyLabel;

  /// No description provided for @tableKeysHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the PubNub keys of your group. Presence must be on for the keyset.'**
  String get tableKeysHint;

  /// No description provided for @tablePinLabel.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get tablePinLabel;

  /// No description provided for @tablePinHint.
  ///
  /// In en, this message translates to:
  /// **'4 to 12 characters'**
  String get tablePinHint;

  /// No description provided for @showSecret.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get showSecret;

  /// No description provided for @hideSecret.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hideSecret;

  /// No description provided for @tableJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get tableJoin;

  /// No description provided for @tableLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave the table'**
  String get tableLeave;

  /// No description provided for @tablePublishKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the publish key: it starts with pub-c-.'**
  String get tablePublishKeyInvalid;

  /// No description provided for @tableSubscribeKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the subscribe key: it starts with sub-c-.'**
  String get tableSubscribeKeyInvalid;

  /// No description provided for @tableSecretKeyRejected.
  ///
  /// In en, this message translates to:
  /// **'This is a secret key (sec-c-). Never enter it in the app.'**
  String get tableSecretKeyRejected;

  /// No description provided for @tablePinInvalid.
  ///
  /// In en, this message translates to:
  /// **'The PIN is 4 to 12 letters or digits.'**
  String get tablePinInvalid;

  /// No description provided for @tableJoinFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not join the table. Check the keys, the connection and that Presence is on. {details}'**
  String tableJoinFailed(String details);

  /// No description provided for @tableJoined.
  ///
  /// In en, this message translates to:
  /// **'You are at table {pin}'**
  String tableJoined(String pin);

  /// No description provided for @tablePlayers.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get tablePlayers;

  /// No description provided for @tablePlayersUnknown.
  ///
  /// In en, this message translates to:
  /// **'PubNub does not show who is at the table. Rolls and the battle map still work. To see the players, turn on Presence for all channels in the settings of the keyset.'**
  String get tablePlayersUnknown;

  /// No description provided for @tableYou.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get tableYou;

  /// No description provided for @tableGameMaster.
  ///
  /// In en, this message translates to:
  /// **'Game master'**
  String get tableGameMaster;

  /// No description provided for @rollHistoryMagicMishap.
  ///
  /// In en, this message translates to:
  /// **'Magic mishap ({spell}): {roll}'**
  String rollHistoryMagicMishap(String spell, String roll);

  /// No description provided for @magicMishapBacklashRounds.
  ///
  /// In en, this message translates to:
  /// **'Backlash rounds'**
  String get magicMishapBacklashRounds;

  /// No description provided for @magicMishapTranceMinutes.
  ///
  /// In en, this message translates to:
  /// **'Trance minutes'**
  String get magicMishapTranceMinutes;

  /// No description provided for @magicMishapWrongTargetDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage to the wrong target'**
  String get magicMishapWrongTargetDamage;

  /// No description provided for @magicMishapWrongTargetHealing.
  ///
  /// In en, this message translates to:
  /// **'Healing of the wrong target'**
  String get magicMishapWrongTargetHealing;

  /// No description provided for @magicMishap.
  ///
  /// In en, this message translates to:
  /// **'Magic mishap'**
  String get magicMishap;

  /// No description provided for @magicMishapBadge.
  ///
  /// In en, this message translates to:
  /// **'MAGIC\nMISHAP'**
  String get magicMishapBadge;

  /// No description provided for @magicMishapBadgeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Magic mishap: the spell failed with 1 on the dragon die'**
  String get magicMishapBadgeTooltip;

  /// No description provided for @magicMishapIntro.
  ///
  /// In en, this message translates to:
  /// **'{spell} failed with 1 on the dragon die. Test Willpower (Self-Discipline) against TN {target}: on a success the mage only falls prone.'**
  String magicMishapIntro(String spell, int target);

  /// No description provided for @magicMishapTestSelfDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Willpower (Self-Discipline), TN {target}'**
  String magicMishapTestSelfDiscipline(int target);

  /// No description provided for @magicMishapTestPassed.
  ///
  /// In en, this message translates to:
  /// **'Willpower test passed: {total} against TN {target}.'**
  String magicMishapTestPassed(int total, int target);

  /// No description provided for @magicMishapFall.
  ///
  /// In en, this message translates to:
  /// **'The mage falls prone: standing up takes a move action, and opponents get +1 to attack rolls against them. Paying the cost of the spell again keeps the mage standing.'**
  String get magicMishapFall;

  /// No description provided for @magicMishapFallButton.
  ///
  /// In en, this message translates to:
  /// **'Fall'**
  String get magicMishapFallButton;

  /// No description provided for @magicMishapAvoidFall.
  ///
  /// In en, this message translates to:
  /// **'Pay {mana} Mana to stay standing'**
  String magicMishapAvoidFall(int mana);

  /// No description provided for @magicMishapNotEnoughMana.
  ///
  /// In en, this message translates to:
  /// **'Not enough Mana: {available} of {mana}'**
  String magicMishapNotEnoughMana(int mana, int available);

  /// No description provided for @magicMishapTestFailed.
  ///
  /// In en, this message translates to:
  /// **'Willpower test failed: {total} against TN {target}, dragon die {dragon}.'**
  String magicMishapTestFailed(int total, int target, int dragon);

  /// No description provided for @magicMishapDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get magicMishapDone;

  /// No description provided for @magicMishapManaDrain.
  ///
  /// In en, this message translates to:
  /// **'Mana Drain'**
  String get magicMishapManaDrain;

  /// No description provided for @magicMishapManaDrainDescription.
  ///
  /// In en, this message translates to:
  /// **'The mage loses twice the cost of the spell in Mana on top of the cost already paid - three times the cost in all.'**
  String get magicMishapManaDrainDescription;

  /// No description provided for @magicMishapManaBurn.
  ///
  /// In en, this message translates to:
  /// **'Mana Burn'**
  String get magicMishapManaBurn;

  /// No description provided for @magicMishapManaBurnDescription.
  ///
  /// In en, this message translates to:
  /// **'The mage loses Health equal to twice the cost of the spell.'**
  String get magicMishapManaBurnDescription;

  /// No description provided for @magicMishapBacklash.
  ///
  /// In en, this message translates to:
  /// **'Backlash'**
  String get magicMishapBacklash;

  /// No description provided for @magicMishapBacklashDescription.
  ///
  /// In en, this message translates to:
  /// **'The shock of the mishap leaves the mage unable to cast spells for 1d6 rounds.'**
  String get magicMishapBacklashDescription;

  /// No description provided for @magicMishapWrongTarget.
  ///
  /// In en, this message translates to:
  /// **'Wrong Target'**
  String get magicMishapWrongTarget;

  /// No description provided for @magicMishapWrongTargetDescription.
  ///
  /// In en, this message translates to:
  /// **'The spell takes effect, but on an ally instead of an enemy or the other way round, or it does the opposite of what was meant, such as healing instead of harming. The GM decides.'**
  String get magicMishapWrongTargetDescription;

  /// No description provided for @magicMishapLostInFade.
  ///
  /// In en, this message translates to:
  /// **'Lost in the Fade'**
  String get magicMishapLostInFade;

  /// No description provided for @magicMishapLostInFadeDescription.
  ///
  /// In en, this message translates to:
  /// **'The mage falls into a trance, their spirit lost deep in the Fade for 2d6 minutes. All that time the mage is helpless, and an enemy can kill them with a single blow.'**
  String get magicMishapLostInFadeDescription;

  /// No description provided for @magicMishapTorment.
  ///
  /// In en, this message translates to:
  /// **'Torment'**
  String get magicMishapTorment;

  /// No description provided for @magicMishapTormentDescription.
  ///
  /// In en, this message translates to:
  /// **'As Lost in the Fade, but every two minutes the mage tests Willpower (Faith or Self-Discipline) against TN 13. On a failure a demon possesses them: the mage becomes an abomination under the GM\'s control, and the player makes a new character.'**
  String get magicMishapTormentDescription;

  /// No description provided for @magicMishapLoseMana.
  ///
  /// In en, this message translates to:
  /// **'Lose {mana} Mana'**
  String magicMishapLoseMana(int mana);

  /// No description provided for @magicMishapLoseHealth.
  ///
  /// In en, this message translates to:
  /// **'Lose {health} Health'**
  String magicMishapLoseHealth(int health);

  /// No description provided for @magicMishapPenaltyCapped.
  ///
  /// In en, this message translates to:
  /// **'Twice the cost is {penalty}, but the mage has only {amount}.'**
  String magicMishapPenaltyCapped(int penalty, int amount);

  /// No description provided for @magicMishapRounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds without spells: {count}'**
  String magicMishapRounds(int count);

  /// No description provided for @magicMishapMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes in the trance: {count}'**
  String magicMishapMinutes(int count);

  /// No description provided for @magicMishapTormentFaith.
  ///
  /// In en, this message translates to:
  /// **'Willpower (Faith), TN {target}'**
  String magicMishapTormentFaith(int target);

  /// No description provided for @magicMishapTormentSelfDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Willpower (Self-Discipline), TN {target}'**
  String magicMishapTormentSelfDiscipline(int target);

  /// No description provided for @magicMishapLastTest.
  ///
  /// In en, this message translates to:
  /// **'Last test: {total} against TN {target} - {outcome}'**
  String magicMishapLastTest(int total, int target, String outcome);

  /// No description provided for @magicMishapTormentTests.
  ///
  /// In en, this message translates to:
  /// **'Willpower tests: {made}/{count}'**
  String magicMishapTormentTests(int made, int count);

  /// No description provided for @magicMishapPossessed.
  ///
  /// In en, this message translates to:
  /// **'A demon possesses the mage: they become an abomination under the GM\'s control.'**
  String get magicMishapPossessed;

  /// No description provided for @magicMishapDamageRolled.
  ///
  /// In en, this message translates to:
  /// **'Damage: {total}'**
  String magicMishapDamageRolled(int total);

  /// No description provided for @magicMishapHealingRolled.
  ///
  /// In en, this message translates to:
  /// **'Healing: {total}'**
  String magicMishapHealingRolled(int total);

  /// No description provided for @dmTitle.
  ///
  /// In en, this message translates to:
  /// **'NPCs'**
  String get dmTitle;

  /// No description provided for @npcAdd.
  ///
  /// In en, this message translates to:
  /// **'Add NPC'**
  String get npcAdd;

  /// No description provided for @npcUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Unnamed'**
  String get npcUnnamed;

  /// No description provided for @npcEmpty.
  ///
  /// In en, this message translates to:
  /// **'No NPCs yet. Add one to fill in its stat block.'**
  String get npcEmpty;

  /// No description provided for @npcDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get npcDescription;

  /// No description provided for @npcAbilities.
  ///
  /// In en, this message translates to:
  /// **'Abilities (Focuses)'**
  String get npcAbilities;

  /// No description provided for @npcAddFocus.
  ///
  /// In en, this message translates to:
  /// **'Add focus'**
  String get npcAddFocus;

  /// No description provided for @npcRemoveFocus.
  ///
  /// In en, this message translates to:
  /// **'Remove focus'**
  String get npcRemoveFocus;

  /// No description provided for @npcCombatRatings.
  ///
  /// In en, this message translates to:
  /// **'Combat Ratings'**
  String get npcCombatRatings;

  /// No description provided for @npcPowers.
  ///
  /// In en, this message translates to:
  /// **'Powers'**
  String get npcPowers;

  /// No description provided for @npcFavoredStunts.
  ///
  /// In en, this message translates to:
  /// **'Favored stunts'**
  String get npcFavoredStunts;

  /// No description provided for @npcFavoredStuntsNote.
  ///
  /// In en, this message translates to:
  /// **'Favored stunts, note'**
  String get npcFavoredStuntsNote;

  /// No description provided for @npcAddFavoredStunt.
  ///
  /// In en, this message translates to:
  /// **'Add favored stunt'**
  String get npcAddFavoredStunt;

  /// No description provided for @npcRemoveFavoredStunt.
  ///
  /// In en, this message translates to:
  /// **'Remove favored stunt'**
  String get npcRemoveFavoredStunt;

  /// No description provided for @npcStuntName.
  ///
  /// In en, this message translates to:
  /// **'Stunt'**
  String get npcStuntName;

  /// No description provided for @npcStuntCost.
  ///
  /// In en, this message translates to:
  /// **'Cost (SP)'**
  String get npcStuntCost;

  /// No description provided for @npcStuntPoints.
  ///
  /// In en, this message translates to:
  /// **'{cost} SP'**
  String npcStuntPoints(String cost);

  /// No description provided for @npcStuntTable.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get npcStuntTable;

  /// No description provided for @npcStuntScalable.
  ///
  /// In en, this message translates to:
  /// **'More points can be spent'**
  String get npcStuntScalable;

  /// No description provided for @npcStuntFavored.
  ///
  /// In en, this message translates to:
  /// **'Favored'**
  String get npcStuntFavored;

  /// No description provided for @npcAddCustomStunt.
  ///
  /// In en, this message translates to:
  /// **'Add custom stunt'**
  String get npcAddCustomStunt;

  /// No description provided for @npcRemoveStunt.
  ///
  /// In en, this message translates to:
  /// **'Remove stunt'**
  String get npcRemoveStunt;

  /// No description provided for @npcPowerName.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get npcPowerName;

  /// No description provided for @npcPowerDescription.
  ///
  /// In en, this message translates to:
  /// **'What it does'**
  String get npcPowerDescription;

  /// No description provided for @npcAddPower.
  ///
  /// In en, this message translates to:
  /// **'Add power'**
  String get npcAddPower;

  /// No description provided for @npcRemovePower.
  ///
  /// In en, this message translates to:
  /// **'Remove power'**
  String get npcRemovePower;

  /// No description provided for @npcTalents.
  ///
  /// In en, this message translates to:
  /// **'Talents'**
  String get npcTalents;

  /// No description provided for @npcDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete NPC'**
  String get npcDelete;

  /// No description provided for @npcDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? It cannot be brought back.'**
  String npcDeleteConfirm(String name);

  /// No description provided for @npcDeleteTokens.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Its token leaves the battle map too.} other{Its {count} tokens leave the battle map too.}}'**
  String npcDeleteTokens(int count);

  /// No description provided for @npcDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get npcDeleteAction;

  /// No description provided for @npcImport.
  ///
  /// In en, this message translates to:
  /// **'Import NPCs'**
  String get npcImport;

  /// No description provided for @npcExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get npcExport;

  /// No description provided for @npcExportOne.
  ///
  /// In en, this message translates to:
  /// **'Export this NPC'**
  String get npcExportOne;

  /// No description provided for @npcExportAll.
  ///
  /// In en, this message translates to:
  /// **'Export all NPCs'**
  String get npcExportAll;

  /// No description provided for @npcExported.
  ///
  /// In en, this message translates to:
  /// **'NPCs saved to a file'**
  String get npcExported;

  /// No description provided for @npcImportFailed.
  ///
  /// In en, this message translates to:
  /// **'This is not an NPC file or it is damaged'**
  String get npcImportFailed;

  /// No description provided for @npcHidesRollDetails.
  ///
  /// In en, this message translates to:
  /// **'Hide roll details'**
  String get npcHidesRollDetails;

  /// No description provided for @npcHidesRollDetailsOn.
  ///
  /// In en, this message translates to:
  /// **'Players see only the total of its rolls'**
  String get npcHidesRollDetailsOn;

  /// No description provided for @npcHidesRollDetailsOff.
  ///
  /// In en, this message translates to:
  /// **'Players see the dice and the bonus of its rolls'**
  String get npcHidesRollDetailsOff;

  /// No description provided for @npcRollDetailsHidden.
  ///
  /// In en, this message translates to:
  /// **'Players see only the totals'**
  String get npcRollDetailsHidden;

  /// No description provided for @npcSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get npcSave;

  /// No description provided for @npcEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get npcEdit;

  /// No description provided for @npcSheet.
  ///
  /// In en, this message translates to:
  /// **'NPC sheet'**
  String get npcSheet;

  /// No description provided for @npcTemplate.
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get npcTemplate;

  /// No description provided for @npcCopiesHint.
  ///
  /// In en, this message translates to:
  /// **'Each copy on the map has its own Health, Mana, ammunition, effects and turn. New copies start from the template.'**
  String get npcCopiesHint;

  /// No description provided for @npcClassNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get npcClassNone;

  /// No description provided for @npcAuto.
  ///
  /// In en, this message translates to:
  /// **'auto'**
  String get npcAuto;

  /// No description provided for @npcOverrideHint.
  ///
  /// In en, this message translates to:
  /// **'Leave Defense, Speed and Armor rating empty to work them out from the attributes and the equipment, as for a hero.'**
  String get npcOverrideHint;

  /// No description provided for @npcEquipmentHint.
  ///
  /// In en, this message translates to:
  /// **'Weapons, armor, shields and items are added on the sheet after Save, in Equipment: from the catalog, or as custom items only this NPC has.'**
  String get npcEquipmentHint;

  /// No description provided for @npcAddTalent.
  ///
  /// In en, this message translates to:
  /// **'Add talent'**
  String get npcAddTalent;

  /// No description provided for @npcRemoveTalent.
  ///
  /// In en, this message translates to:
  /// **'Remove talent'**
  String get npcRemoveTalent;

  /// No description provided for @npcAddCatalogSpell.
  ///
  /// In en, this message translates to:
  /// **'Add a spell from the catalog'**
  String get npcAddCatalogSpell;

  /// No description provided for @npcRemoveSpell.
  ///
  /// In en, this message translates to:
  /// **'Remove spell'**
  String get npcRemoveSpell;

  /// No description provided for @npcCustomSpells.
  ///
  /// In en, this message translates to:
  /// **'Custom spells'**
  String get npcCustomSpells;

  /// No description provided for @npcAddCustomSpell.
  ///
  /// In en, this message translates to:
  /// **'Add custom spell'**
  String get npcAddCustomSpell;

  /// No description provided for @npcSpellName.
  ///
  /// In en, this message translates to:
  /// **'Spell'**
  String get npcSpellName;

  /// No description provided for @npcSpellSchool.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get npcSpellSchool;

  /// No description provided for @npcSpellType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get npcSpellType;

  /// No description provided for @npcSpellEffect.
  ///
  /// In en, this message translates to:
  /// **'Effect'**
  String get npcSpellEffect;

  /// No description provided for @npcSpellEffectNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get npcSpellEffectNone;

  /// No description provided for @npcSpellEffectDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get npcSpellEffectDamage;

  /// No description provided for @npcSpellEffectHealing.
  ///
  /// In en, this message translates to:
  /// **'Healing'**
  String get npcSpellEffectHealing;

  /// No description provided for @npcSpellDice.
  ///
  /// In en, this message translates to:
  /// **'Dice (d6)'**
  String get npcSpellDice;

  /// No description provided for @npcSpellBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get npcSpellBonus;

  /// No description provided for @npcSpellAddsMagic.
  ///
  /// In en, this message translates to:
  /// **'+ Magic'**
  String get npcSpellAddsMagic;

  /// No description provided for @npcSpellPenetrating.
  ///
  /// In en, this message translates to:
  /// **'Penetrating'**
  String get npcSpellPenetrating;

  /// No description provided for @rollHistoryDetailsGmOnly.
  ///
  /// In en, this message translates to:
  /// **'details only GM sees'**
  String get rollHistoryDetailsGmOnly;

  /// No description provided for @mainHand.
  ///
  /// In en, this message translates to:
  /// **'Main hand'**
  String get mainHand;

  /// No description provided for @offHand.
  ///
  /// In en, this message translates to:
  /// **'Off hand'**
  String get offHand;

  /// No description provided for @mainHandShort.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get mainHandShort;

  /// No description provided for @offHandShort.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get offHandShort;

  /// No description provided for @takeInMainHand.
  ///
  /// In en, this message translates to:
  /// **'Take in the main hand'**
  String get takeInMainHand;

  /// No description provided for @takeInOffHand.
  ///
  /// In en, this message translates to:
  /// **'Take in the off hand'**
  String get takeInOffHand;

  /// No description provided for @freeOffHand.
  ///
  /// In en, this message translates to:
  /// **'Free the off hand'**
  String get freeOffHand;

  /// No description provided for @offHandNoTalent.
  ///
  /// In en, this message translates to:
  /// **'Needs Dual Weapon Style'**
  String get offHandNoTalent;

  /// No description provided for @inventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventory;

  /// No description provided for @inventorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Drag an item onto the hero to equip it, and back to take it off'**
  String get inventorySubtitle;

  /// No description provided for @rangedSlot.
  ///
  /// In en, this message translates to:
  /// **'Bow or crossbow'**
  String get rangedSlot;

  /// No description provided for @emptySlot.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get emptySlot;

  /// No description provided for @bothHands.
  ///
  /// In en, this message translates to:
  /// **'Both hands'**
  String get bothHands;

  /// No description provided for @takeInHands.
  ///
  /// In en, this message translates to:
  /// **'Take in the hands'**
  String get takeInHands;

  /// No description provided for @shieldStats.
  ///
  /// In en, this message translates to:
  /// **'Defence {bonus}'**
  String shieldStats(String bonus);

  /// No description provided for @armorRatingStat.
  ///
  /// In en, this message translates to:
  /// **'AR {rating}'**
  String armorRatingStat(int rating);

  /// No description provided for @armorPenaltyStat.
  ///
  /// In en, this message translates to:
  /// **'Penalty {penalty}'**
  String armorPenaltyStat(int penalty);

  /// No description provided for @oneLess.
  ///
  /// In en, this message translates to:
  /// **'One less'**
  String get oneLess;

  /// No description provided for @oneMore.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get oneMore;

  /// No description provided for @switchWeaponSet.
  ///
  /// In en, this message translates to:
  /// **'Switch the weapon in hands'**
  String get switchWeaponSet;

  /// No description provided for @ammunitionMisfit.
  ///
  /// In en, this message translates to:
  /// **'Does not fit the weapon'**
  String get ammunitionMisfit;

  /// No description provided for @weaponNotMounted.
  ///
  /// In en, this message translates to:
  /// **'Not while mounted'**
  String get weaponNotMounted;

  /// No description provided for @weaponOnlyMounted.
  ///
  /// In en, this message translates to:
  /// **'Only while mounted'**
  String get weaponOnlyMounted;

  /// No description provided for @offHandNoMainWeapon.
  ///
  /// In en, this message translates to:
  /// **'Take a melee weapon in the main hand first'**
  String get offHandNoMainWeapon;

  /// No description provided for @offHandInMainHand.
  ///
  /// In en, this message translates to:
  /// **'This weapon is in the main hand'**
  String get offHandInMainHand;

  /// No description provided for @offHandTwoHanded.
  ///
  /// In en, this message translates to:
  /// **'A two-handed weapon cannot go in the off hand'**
  String get offHandTwoHanded;

  /// No description provided for @offHandMainTwoHanded.
  ///
  /// In en, this message translates to:
  /// **'The main hand weapon needs both hands'**
  String get offHandMainTwoHanded;

  /// No description provided for @offHandNotEnoughStrength.
  ///
  /// In en, this message translates to:
  /// **'Needs Strength {strength} in the off hand'**
  String offHandNotEnoughStrength(int strength);

  /// No description provided for @talentLevelNotImplemented.
  ///
  /// In en, this message translates to:
  /// **'the app does not apply this rank yet, or only in part'**
  String get talentLevelNotImplemented;

  /// No description provided for @talentRequirements.
  ///
  /// In en, this message translates to:
  /// **'Requirements:'**
  String get talentRequirements;

  /// No description provided for @availableTalents.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get availableTalents;

  /// No description provided for @unavailableTalents.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get unavailableTalents;

  /// No description provided for @requirementOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get requirementOr;

  /// No description provided for @noTalentMeetsRequirements.
  ///
  /// In en, this message translates to:
  /// **'The character does not meet the requirements of any of these talents. You can continue without one.'**
  String get noTalentMeetsRequirements;

  /// No description provided for @stuntSourceClassPower.
  ///
  /// In en, this message translates to:
  /// **'{className}, level {level}'**
  String stuntSourceClassPower(String className, int level);

  /// No description provided for @actionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What can be done on a turn'**
  String get actionsSubtitle;

  /// No description provided for @majorActions.
  ///
  /// In en, this message translates to:
  /// **'Major actions'**
  String get majorActions;

  /// No description provided for @minorActions.
  ///
  /// In en, this message translates to:
  /// **'Minor actions'**
  String get minorActions;

  /// No description provided for @freeActions.
  ///
  /// In en, this message translates to:
  /// **'Free actions'**
  String get freeActions;

  /// No description provided for @noFreeActions.
  ///
  /// In en, this message translates to:
  /// **'No free actions'**
  String get noFreeActions;

  /// No description provided for @actionRollTest.
  ///
  /// In en, this message translates to:
  /// **'Roll test'**
  String get actionRollTest;

  /// No description provided for @backstabTestTooltip.
  ///
  /// In en, this message translates to:
  /// **'Roll Dexterity (Stealth) against the target\'s Perception (Seeing). If you win, you can backstab'**
  String get backstabTestTooltip;

  /// No description provided for @rollDamageYourself.
  ///
  /// In en, this message translates to:
  /// **'Roll {damage} yourself'**
  String rollDamageYourself(String damage);

  /// No description provided for @actionBlockDying.
  ///
  /// In en, this message translates to:
  /// **'Health is 0'**
  String get actionBlockDying;

  /// No description provided for @actionBlockNoAmmunition.
  ///
  /// In en, this message translates to:
  /// **'No ammunition'**
  String get actionBlockNoAmmunition;

  /// No description provided for @actionBlockNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'Not loaded'**
  String get actionBlockNotLoaded;

  /// No description provided for @actionBlockAlreadyLoaded.
  ///
  /// In en, this message translates to:
  /// **'Already loaded'**
  String get actionBlockAlreadyLoaded;

  /// No description provided for @actionBlockNotEnoughMana.
  ///
  /// In en, this message translates to:
  /// **'Not enough Mana'**
  String get actionBlockNotEnoughMana;

  /// No description provided for @actionBlockWeaponMounted.
  ///
  /// In en, this message translates to:
  /// **'Cannot be used while mounted'**
  String get actionBlockWeaponMounted;

  /// No description provided for @actionBlockWeaponOnFoot.
  ///
  /// In en, this message translates to:
  /// **'Can be used only while mounted'**
  String get actionBlockWeaponOnFoot;

  /// No description provided for @actionBlockWrongWeapons.
  ///
  /// In en, this message translates to:
  /// **'Needs other weapons in hand'**
  String get actionBlockWrongWeapons;

  /// No description provided for @actionBlockProne.
  ///
  /// In en, this message translates to:
  /// **'Stand up first'**
  String get actionBlockProne;

  /// No description provided for @actionBlockMounted.
  ///
  /// In en, this message translates to:
  /// **'Dismount first'**
  String get actionBlockMounted;

  /// No description provided for @singleWeaponStyleWeapons.
  ///
  /// In en, this message translates to:
  /// **'One-handed weapon, the other hand free'**
  String get singleWeaponStyleWeapons;

  /// No description provided for @dualWeaponStyleWeapons.
  ///
  /// In en, this message translates to:
  /// **'A weapon in each hand'**
  String get dualWeaponStyleWeapons;

  /// No description provided for @polearmStyleWeapons.
  ///
  /// In en, this message translates to:
  /// **'Polearm or pike'**
  String get polearmStyleWeapons;

  /// No description provided for @actionBlockWeaponNotDrawn.
  ///
  /// In en, this message translates to:
  /// **'Draw it first'**
  String get actionBlockWeaponNotDrawn;

  /// No description provided for @weaponInHands.
  ///
  /// In en, this message translates to:
  /// **'In hands: {name}'**
  String weaponInHands(String name);

  /// No description provided for @switchToWeapon.
  ///
  /// In en, this message translates to:
  /// **'Switch to: {name}'**
  String switchToWeapon(String name);

  /// No description provided for @actionDistance.
  ///
  /// In en, this message translates to:
  /// **'{meters} yd'**
  String actionDistance(int meters);

  /// No description provided for @actionPush.
  ///
  /// In en, this message translates to:
  /// **'push {meters} yd'**
  String actionPush(int meters);

  /// No description provided for @actionRange.
  ///
  /// In en, this message translates to:
  /// **'{shortRange}/{longRange} yd'**
  String actionRange(int shortRange, int longRange);

  /// No description provided for @actionManaCost.
  ///
  /// In en, this message translates to:
  /// **'{cost} Mana'**
  String actionManaCost(int cost);

  /// No description provided for @actionUsed.
  ///
  /// In en, this message translates to:
  /// **'used this turn'**
  String get actionUsed;

  /// No description provided for @performAction.
  ///
  /// In en, this message translates to:
  /// **'Take the action'**
  String get performAction;

  /// No description provided for @rollInitiative.
  ///
  /// In en, this message translates to:
  /// **'Roll initiative'**
  String get rollInitiative;

  /// No description provided for @rollInitiativeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Starts the encounter'**
  String get rollInitiativeTooltip;

  /// No description provided for @reroll.
  ///
  /// In en, this message translates to:
  /// **'Reroll'**
  String get reroll;

  /// No description provided for @rerollTooltip.
  ///
  /// In en, this message translates to:
  /// **'You can reroll. The second result stands'**
  String get rerollTooltip;

  /// No description provided for @rerollFailedTooltip.
  ///
  /// In en, this message translates to:
  /// **'If the test failed, you can reroll it. The second result stands'**
  String get rerollFailedTooltip;

  /// No description provided for @rerollOnlyForFocus.
  ///
  /// In en, this message translates to:
  /// **'only for {focus}'**
  String rerollOnlyForFocus(String focus);

  /// No description provided for @rerollOnlyForGroup.
  ///
  /// In en, this message translates to:
  /// **'only when convincing a group'**
  String get rerollOnlyForGroup;

  /// No description provided for @dismissReroll.
  ///
  /// In en, this message translates to:
  /// **'Dismiss reroll'**
  String get dismissReroll;

  /// No description provided for @dismissOutcome.
  ///
  /// In en, this message translates to:
  /// **'Dismiss outcome'**
  String get dismissOutcome;

  /// No description provided for @dismissMagicMishapBadge.
  ///
  /// In en, this message translates to:
  /// **'Dismiss mishap badge'**
  String get dismissMagicMishapBadge;

  /// No description provided for @dismissTalentReminder.
  ///
  /// In en, this message translates to:
  /// **'Dismiss reminder'**
  String get dismissTalentReminder;

  /// No description provided for @talentReminderLore.
  ///
  /// In en, this message translates to:
  /// **'If the test succeeded, the Game Master must tell you one more thing about the subject'**
  String get talentReminderLore;

  /// No description provided for @talentReminderContacts.
  ///
  /// In en, this message translates to:
  /// **'If you tried to strike up an acquaintance and the test succeeded, the NPC becomes your acquaintance. It does not work on those who already dislike you'**
  String get talentReminderContacts;

  /// No description provided for @rollHistoryInitiative.
  ///
  /// In en, this message translates to:
  /// **'Initiative'**
  String get rollHistoryInitiative;

  /// No description provided for @rollHistoryReroll.
  ///
  /// In en, this message translates to:
  /// **'reroll'**
  String get rollHistoryReroll;

  /// No description provided for @rollHistoryRerollTalent.
  ///
  /// In en, this message translates to:
  /// **'reroll: {talent}'**
  String rollHistoryRerollTalent(String talent);

  /// No description provided for @endTurn.
  ///
  /// In en, this message translates to:
  /// **'End turn'**
  String get endTurn;

  /// No description provided for @rewindTurn.
  ///
  /// In en, this message translates to:
  /// **'Take the turn back'**
  String get rewindTurn;

  /// No description provided for @endTurnQuestion.
  ///
  /// In en, this message translates to:
  /// **'The major action is not used yet, or somebody still has to answer or roll. What is still awaited comes to nothing. End the turn all the same?'**
  String get endTurnQuestion;

  /// No description provided for @endTurnFailed.
  ///
  /// In en, this message translates to:
  /// **'The turn was not ended. Try again'**
  String get endTurnFailed;

  /// No description provided for @initiativeEndFailed.
  ///
  /// In en, this message translates to:
  /// **'The fight was not ended. Try again'**
  String get initiativeEndFailed;

  /// No description provided for @turnStartUnknown.
  ///
  /// In en, this message translates to:
  /// **'This device did not see the start of the turn. The button works again from the next one'**
  String get turnStartUnknown;

  /// No description provided for @turnChangeAwaited.
  ///
  /// In en, this message translates to:
  /// **'Wait until the last action is done'**
  String get turnChangeAwaited;

  /// No description provided for @turnOfNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody\'s turn'**
  String get turnOfNobody;

  /// No description provided for @rewindTurnFailed.
  ///
  /// In en, this message translates to:
  /// **'The turn was not taken back. Try again'**
  String get rewindTurnFailed;

  /// No description provided for @rewindTurnTooltip.
  ///
  /// In en, this message translates to:
  /// **'Everything goes back to how it was at the start of this turn'**
  String get rewindTurnTooltip;

  /// No description provided for @rewindTurnQuestion.
  ///
  /// In en, this message translates to:
  /// **'Take the whole turn back? Health, Mana, ammunition, effects, spells, actions, the battle map and the initiative order go back to the start of the turn, for everyone. What the others did in this turn goes too.'**
  String get rewindTurnQuestion;

  /// No description provided for @endTurnTooltip.
  ///
  /// In en, this message translates to:
  /// **'The next one in the initiative order acts'**
  String get endTurnTooltip;

  /// No description provided for @turnAwaitsBeginning.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the fight to begin'**
  String get turnAwaitsBeginning;

  /// No description provided for @turnOfOther.
  ///
  /// In en, this message translates to:
  /// **'Turn: {name}'**
  String turnOfOther(String name);

  /// No description provided for @initiativeRound.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String initiativeRound(int round);

  /// No description provided for @initiativeGathering.
  ///
  /// In en, this message translates to:
  /// **'Rolling initiative'**
  String get initiativeGathering;

  /// No description provided for @initiativeYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get initiativeYourTurn;

  /// No description provided for @initiativeNoRoll.
  ///
  /// In en, this message translates to:
  /// **'no roll'**
  String get initiativeNoRoll;

  /// No description provided for @initiativeBeginWhenReady.
  ///
  /// In en, this message translates to:
  /// **'Begin the fight when ready'**
  String get initiativeBeginWhenReady;

  /// No description provided for @initiativeBegin.
  ///
  /// In en, this message translates to:
  /// **'Begin the fight'**
  String get initiativeBegin;

  /// No description provided for @initiativeNext.
  ///
  /// In en, this message translates to:
  /// **'Next turn'**
  String get initiativeNext;

  /// No description provided for @initiativeBack.
  ///
  /// In en, this message translates to:
  /// **'Back to the previous turn (actions and effects are not restored)'**
  String get initiativeBack;

  /// No description provided for @initiativeEnd.
  ///
  /// In en, this message translates to:
  /// **'End the fight'**
  String get initiativeEnd;

  /// No description provided for @initiativeEndQuestion.
  ///
  /// In en, this message translates to:
  /// **'End the fight for everyone? The initiative order is lost, and whatever waits for an answer comes to nothing.'**
  String get initiativeEndQuestion;

  /// No description provided for @initiativeRoll.
  ///
  /// In en, this message translates to:
  /// **'{name}: {roll} = {total}'**
  String initiativeRoll(String name, String roll, int total);

  /// No description provided for @initiativeTotal.
  ///
  /// In en, this message translates to:
  /// **'{name}: {total}'**
  String initiativeTotal(String name, int total);

  /// No description provided for @initiativeCorrected.
  ///
  /// In en, this message translates to:
  /// **'{name}: {total} (set by the GM)'**
  String initiativeCorrected(String name, int total);

  /// No description provided for @initiativeTie.
  ///
  /// In en, this message translates to:
  /// **'Tie'**
  String get initiativeTie;

  /// No description provided for @initiativeTieTooltip.
  ///
  /// In en, this message translates to:
  /// **'A tie the rules do not settle: drag one of them or keep this order'**
  String get initiativeTieTooltip;

  /// No description provided for @initiativeEdit.
  ///
  /// In en, this message translates to:
  /// **'Change the place: {name}'**
  String initiativeEdit(String name);

  /// No description provided for @initiativeSetTotal.
  ///
  /// In en, this message translates to:
  /// **'Set the total'**
  String get initiativeSetTotal;

  /// No description provided for @initiativeSettleTie.
  ///
  /// In en, this message translates to:
  /// **'Keep this order'**
  String get initiativeSettleTie;

  /// No description provided for @initiativeSeize.
  ///
  /// In en, this message translates to:
  /// **'Seize the initiative'**
  String get initiativeSeize;

  /// No description provided for @stuntSeized.
  ///
  /// In en, this message translates to:
  /// **'First'**
  String get stuntSeized;

  /// No description provided for @stuntSeizeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Puts the token first in the initiative order'**
  String get stuntSeizeTooltip;

  /// No description provided for @newTurn.
  ///
  /// In en, this message translates to:
  /// **'New turn'**
  String get newTurn;

  /// No description provided for @newTurnTooltip.
  ///
  /// In en, this message translates to:
  /// **'Your turn starts: actions are available again, effects until your next turn or the end of the round are over'**
  String get newTurnTooltip;

  /// No description provided for @endRound.
  ///
  /// In en, this message translates to:
  /// **'End of round'**
  String get endRound;

  /// No description provided for @endEncounter.
  ///
  /// In en, this message translates to:
  /// **'End of encounter'**
  String get endEncounter;

  /// No description provided for @endEncounterTooltip.
  ///
  /// In en, this message translates to:
  /// **'All effects are over, except spells of minutes and hours, and every weapon is loaded again'**
  String get endEncounterTooltip;

  /// No description provided for @removeEffect.
  ///
  /// In en, this message translates to:
  /// **'Remove the effect'**
  String get removeEffect;

  /// No description provided for @effectNextAction.
  ///
  /// In en, this message translates to:
  /// **'until the next action'**
  String get effectNextAction;

  /// No description provided for @effectRound.
  ///
  /// In en, this message translates to:
  /// **'until the end of the round'**
  String get effectRound;

  /// No description provided for @effectNextTest.
  ///
  /// In en, this message translates to:
  /// **'until the next test'**
  String get effectNextTest;

  /// No description provided for @effectPierceArmor.
  ///
  /// In en, this message translates to:
  /// **'Pierce Armor: {count} SP cheaper'**
  String effectPierceArmor(int count);

  /// No description provided for @stayAwareApplyTooltip.
  ///
  /// In en, this message translates to:
  /// **'First pass the Perception test against 11. Apply it when the GM gives you +1 on the next test.'**
  String get stayAwareApplyTooltip;

  /// No description provided for @effectNextTurn.
  ///
  /// In en, this message translates to:
  /// **'until your next turn'**
  String get effectNextTurn;

  /// No description provided for @effectEncounter.
  ///
  /// In en, this message translates to:
  /// **'until the end of the encounter'**
  String get effectEncounter;

  /// No description provided for @chooseAttackBonus.
  ///
  /// In en, this message translates to:
  /// **'+1 to melee attacks'**
  String get chooseAttackBonus;

  /// No description provided for @chooseMeleeDefenceBonus.
  ///
  /// In en, this message translates to:
  /// **'+1 Defence against melee attacks'**
  String get chooseMeleeDefenceBonus;

  /// No description provided for @meleeDefence.
  ///
  /// In en, this message translates to:
  /// **'Defence in melee'**
  String get meleeDefence;

  /// No description provided for @effectDefence.
  ///
  /// In en, this message translates to:
  /// **'{bonus} Defence'**
  String effectDefence(String bonus);

  /// No description provided for @effectMeleeDefence.
  ///
  /// In en, this message translates to:
  /// **'{bonus} Defence in melee'**
  String effectMeleeDefence(String bonus);

  /// No description provided for @effectRangedDefence.
  ///
  /// In en, this message translates to:
  /// **'{bonus} Defence against ranged attacks'**
  String effectRangedDefence(String bonus);

  /// No description provided for @effectMeleeAttack.
  ///
  /// In en, this message translates to:
  /// **'{bonus} to melee attacks'**
  String effectMeleeAttack(String bonus);

  /// No description provided for @effectRangedAttack.
  ///
  /// In en, this message translates to:
  /// **'{bonus} to ranged attacks'**
  String effectRangedAttack(String bonus);

  /// No description provided for @effectSpellcasting.
  ///
  /// In en, this message translates to:
  /// **'{bonus} to spellcasting'**
  String effectSpellcasting(String bonus);

  /// No description provided for @effectWillpowerTests.
  ///
  /// In en, this message translates to:
  /// **'{bonus} to Willpower tests'**
  String effectWillpowerTests(String bonus);

  /// No description provided for @effectAttack.
  ///
  /// In en, this message translates to:
  /// **'{bonus} to attacks'**
  String effectAttack(String bonus);

  /// No description provided for @effectTests.
  ///
  /// In en, this message translates to:
  /// **'{bonus} to tests'**
  String effectTests(String bonus);

  /// No description provided for @expertStrikeOff.
  ///
  /// In en, this message translates to:
  /// **'no trade'**
  String get expertStrikeOff;

  /// No description provided for @expertStrikeMoreAttack.
  ///
  /// In en, this message translates to:
  /// **'More to the attack, less to damage'**
  String get expertStrikeMoreAttack;

  /// No description provided for @expertStrikeMoreDamage.
  ///
  /// In en, this message translates to:
  /// **'More to damage, less to the attack'**
  String get expertStrikeMoreDamage;

  /// No description provided for @expertStrikeShort.
  ///
  /// In en, this message translates to:
  /// **'ES'**
  String get expertStrikeShort;

  /// No description provided for @expertStrikeValue.
  ///
  /// In en, this message translates to:
  /// **'attack {attack}, damage {damage}'**
  String expertStrikeValue(String attack, String damage);

  /// No description provided for @effectArmor.
  ///
  /// In en, this message translates to:
  /// **'{bonus} Armor'**
  String effectArmor(String bonus);

  /// No description provided for @effectStuntPoints.
  ///
  /// In en, this message translates to:
  /// **'{bonus} stunt points'**
  String effectStuntPoints(String bonus);

  /// No description provided for @stuntApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get stuntApply;

  /// No description provided for @stuntInEffect.
  ///
  /// In en, this message translates to:
  /// **'In effect'**
  String get stuntInEffect;

  /// No description provided for @effectSpeed.
  ///
  /// In en, this message translates to:
  /// **'{bonus} Speed'**
  String effectSpeed(String bonus);

  /// No description provided for @effectMeleeDamage.
  ///
  /// In en, this message translates to:
  /// **'{bonus} melee damage'**
  String effectMeleeDamage(String bonus);

  /// No description provided for @effectPrimalDamage.
  ///
  /// In en, this message translates to:
  /// **'{bonus} damage of primal spells'**
  String effectPrimalDamage(String bonus);

  /// No description provided for @effectSpellpower.
  ///
  /// In en, this message translates to:
  /// **'{bonus} spellpower'**
  String effectSpellpower(String bonus);

  /// No description provided for @effectCastingCost.
  ///
  /// In en, this message translates to:
  /// **'spells cost {bonus} Mana'**
  String effectCastingCost(String bonus);

  /// No description provided for @effectShieldDefence.
  ///
  /// In en, this message translates to:
  /// **'Defence {value}'**
  String effectShieldDefence(int value);

  /// No description provided for @effectUntilRemoved.
  ///
  /// In en, this message translates to:
  /// **'until you end it'**
  String get effectUntilRemoved;

  /// No description provided for @spellNeedsUpkeep.
  ///
  /// In en, this message translates to:
  /// **'time to pay'**
  String get spellNeedsUpkeep;

  /// No description provided for @spellRoundsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 round left} other{{count} rounds left}}'**
  String spellRoundsLeft(int count);

  /// No description provided for @spellExtend.
  ///
  /// In en, this message translates to:
  /// **'Extend: {mana} Mana'**
  String spellExtend(int mana);

  /// No description provided for @spellOnSelf.
  ///
  /// In en, this message translates to:
  /// **'on yourself'**
  String get spellOnSelf;

  /// No description provided for @spellOnOther.
  ///
  /// In en, this message translates to:
  /// **'on someone else'**
  String get spellOnOther;

  /// No description provided for @effectAttribute.
  ///
  /// In en, this message translates to:
  /// **'{bonus} {attribute, select, COMMUNICATION{Communication} CONSTITUTION{Constitution} CUNNING{Cunning} DEXTERITY{Dexterity} MAGIC{Magic} PERCEPTION{Perception} STRENGTH{Strength} WILLPOWER{Willpower} other{{attribute}}}'**
  String effectAttribute(String bonus, String attribute);

  /// No description provided for @effectTestsAgainstSpellpower.
  ///
  /// In en, this message translates to:
  /// **'{bonus} to tests against spellpower'**
  String effectTestsAgainstSpellpower(String bonus);

  /// No description provided for @effectPenetratingMeleeDamage.
  ///
  /// In en, this message translates to:
  /// **'{bonus} penetrating melee damage'**
  String effectPenetratingMeleeDamage(String bonus);

  /// No description provided for @effectLightningAttack.
  ///
  /// In en, this message translates to:
  /// **'Lightning Attack for {cost} SP'**
  String effectLightningAttack(int cost);

  /// No description provided for @effectNoMajorAction.
  ///
  /// In en, this message translates to:
  /// **'no major action'**
  String get effectNoMajorAction;

  /// No description provided for @effectNoMoveOrAttack.
  ///
  /// In en, this message translates to:
  /// **'no moving or attacking'**
  String get effectNoMoveOrAttack;

  /// No description provided for @effectNoActions.
  ///
  /// In en, this message translates to:
  /// **'no actions'**
  String get effectNoActions;

  /// No description provided for @effectImmuneToDamage.
  ///
  /// In en, this message translates to:
  /// **'takes no damage'**
  String get effectImmuneToDamage;

  /// No description provided for @effectOverruled.
  ///
  /// In en, this message translates to:
  /// **'the same spell is in effect already'**
  String get effectOverruled;

  /// No description provided for @effectAwaitsUpkeep.
  ///
  /// In en, this message translates to:
  /// **'waits for its upkeep'**
  String get effectAwaitsUpkeep;

  /// No description provided for @zoneEventEntered.
  ///
  /// In en, this message translates to:
  /// **'{name} has entered'**
  String zoneEventEntered(String name);

  /// No description provided for @zoneEventTurnStarted.
  ///
  /// In en, this message translates to:
  /// **'{name} starts the turn inside'**
  String zoneEventTurnStarted(String name);

  /// No description provided for @zoneEventMoved.
  ///
  /// In en, this message translates to:
  /// **'{name} has moved inside'**
  String zoneEventMoved(String name);

  /// No description provided for @zoneEventIgnited.
  ///
  /// In en, this message translates to:
  /// **'On fire: {name}'**
  String zoneEventIgnited(String name);

  /// No description provided for @zoneEventBumped.
  ///
  /// In en, this message translates to:
  /// **'{name} was pushed into an obstacle. You decide the damage'**
  String zoneEventBumped(String name);

  /// No description provided for @zoneTestRollFirst.
  ///
  /// In en, this message translates to:
  /// **'Roll the test against the spell first: {spell}'**
  String zoneTestRollFirst(String spell);

  /// No description provided for @zoneEventDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get zoneEventDismiss;

  /// No description provided for @zoneAwaitsUpkeep.
  ///
  /// In en, this message translates to:
  /// **'awaits Mana'**
  String get zoneAwaitsUpkeep;

  /// No description provided for @zoneRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove the zone: {name}'**
  String zoneRemove(String name);

  /// No description provided for @zoneIgnite.
  ///
  /// In en, this message translates to:
  /// **'Set on fire'**
  String get zoneIgnite;

  /// No description provided for @zoneIgniteTooltip.
  ///
  /// In en, this message translates to:
  /// **'1d6 penetrating damage to all inside, then each turn until it burns down'**
  String get zoneIgniteTooltip;

  /// No description provided for @battleMapClosedBeforeFight.
  ///
  /// In en, this message translates to:
  /// **'You cannot stand here before the fight begins'**
  String get battleMapClosedBeforeFight;

  /// No description provided for @zonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Zones'**
  String get zonesTitle;

  /// No description provided for @spellZonesPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'What happens in the zones'**
  String get spellZonesPanelTitle;

  /// No description provided for @spellTurnTitle.
  ///
  /// In en, this message translates to:
  /// **'Start of the turn: {name}'**
  String spellTurnTitle(String name);

  /// No description provided for @spellTurnTest.
  ///
  /// In en, this message translates to:
  /// **'Test against spellpower {power}'**
  String spellTurnTest(int power);

  /// No description provided for @spellTurnDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage {dice}'**
  String spellTurnDamage(String dice);

  /// No description provided for @spellTurnHealing.
  ///
  /// In en, this message translates to:
  /// **'Healing {dice}'**
  String spellTurnHealing(String dice);

  /// No description provided for @spellTurnAfterTest.
  ///
  /// In en, this message translates to:
  /// **'If {name} fails the test'**
  String spellTurnAfterTest(String name);

  /// No description provided for @spellTurnWaitingForRoll.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the roll of {name}'**
  String spellTurnWaitingForRoll(String name);

  /// No description provided for @spellEscapeTest.
  ///
  /// In en, this message translates to:
  /// **'Break free: {test}'**
  String spellEscapeTest(String test);

  /// No description provided for @spellEscapeWithoutTest.
  ///
  /// In en, this message translates to:
  /// **'Climb out'**
  String get spellEscapeWithoutTest;

  /// No description provided for @spellEscapeFreeTooltip.
  ///
  /// In en, this message translates to:
  /// **'A test to end the spell on you. A free action, once a turn'**
  String get spellEscapeFreeTooltip;

  /// No description provided for @spellEscapeMinorTooltip.
  ///
  /// In en, this message translates to:
  /// **'A test to end the spell on you. A minor action'**
  String get spellEscapeMinorTooltip;

  /// No description provided for @spellEscapeOnlyTooltip.
  ///
  /// In en, this message translates to:
  /// **'A test to end the spell on you, once a turn. It takes no action, but if you fail, you lose all the actions of this turn'**
  String get spellEscapeOnlyTooltip;

  /// No description provided for @spellEscapeWithoutTestTooltip.
  ///
  /// In en, this message translates to:
  /// **'Get out without a test. A minor action'**
  String get spellEscapeWithoutTestTooltip;

  /// No description provided for @spellEscapeOtherTurn.
  ///
  /// In en, this message translates to:
  /// **'Only on your own turn'**
  String get spellEscapeOtherTurn;

  /// No description provided for @spellEscapeTried.
  ///
  /// In en, this message translates to:
  /// **'You have already tried this turn'**
  String get spellEscapeTried;

  /// No description provided for @healingRefused.
  ///
  /// In en, this message translates to:
  /// **'A spell keeps {name} from regaining Health'**
  String healingRefused(String name);

  /// No description provided for @healingForbiddenTooltip.
  ///
  /// In en, this message translates to:
  /// **'A spell keeps you from regaining Health'**
  String get healingForbiddenTooltip;

  /// No description provided for @healthNoteForbidden.
  ///
  /// In en, this message translates to:
  /// **'no change, a spell forbids healing'**
  String get healthNoteForbidden;

  /// No description provided for @effectSetSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed {value}'**
  String effectSetSpeed(int value);

  /// No description provided for @effectSpeedCut.
  ///
  /// In en, this message translates to:
  /// **'-{percent}% Speed'**
  String effectSpeedCut(int percent);

  /// No description provided for @effectNoDexterityInDefence.
  ///
  /// In en, this message translates to:
  /// **'no Dexterity in Defence'**
  String get effectNoDexterityInDefence;

  /// No description provided for @effectNoDexterityInSpeed.
  ///
  /// In en, this message translates to:
  /// **'no Dexterity in Speed'**
  String get effectNoDexterityInSpeed;

  /// No description provided for @effectNoHealing.
  ///
  /// In en, this message translates to:
  /// **'cannot regain Health'**
  String get effectNoHealing;

  /// No description provided for @effectNoStuntPoints.
  ///
  /// In en, this message translates to:
  /// **'no stunt points'**
  String get effectNoStuntPoints;

  /// No description provided for @effectAttackAgainst.
  ///
  /// In en, this message translates to:
  /// **'attackers: {bonus} to attacks'**
  String effectAttackAgainst(String bonus);

  /// No description provided for @effectDamageAgainst.
  ///
  /// In en, this message translates to:
  /// **'attackers: {bonus} damage'**
  String effectDamageAgainst(String bonus);

  /// No description provided for @effectStuntPointsAgainst.
  ///
  /// In en, this message translates to:
  /// **'attackers: {bonus} stunt points on a hit'**
  String effectStuntPointsAgainst(String bonus);

  /// No description provided for @effectNoRun.
  ///
  /// In en, this message translates to:
  /// **'cannot run'**
  String get effectNoRun;

  /// No description provided for @effectNoMove.
  ///
  /// In en, this message translates to:
  /// **'cannot move'**
  String get effectNoMove;

  /// No description provided for @effectCastBy.
  ///
  /// In en, this message translates to:
  /// **'from {name}'**
  String effectCastBy(String name);

  /// No description provided for @actionForbiddenBySpell.
  ///
  /// In en, this message translates to:
  /// **'Not allowed by a spell: {spell}'**
  String actionForbiddenBySpell(String spell);

  /// No description provided for @battleMapEndEffect.
  ///
  /// In en, this message translates to:
  /// **'End the effect: {spell}'**
  String battleMapEndEffect(String spell);

  /// No description provided for @spellTargetTooltip.
  ///
  /// In en, this message translates to:
  /// **'Change who the spell is on'**
  String get spellTargetTooltip;

  /// No description provided for @extraManaTooltip.
  ///
  /// In en, this message translates to:
  /// **'Armor and spells in effect add {mana} Mana to every spell'**
  String extraManaTooltip(int mana);

  /// No description provided for @actionBeforeMajor.
  ///
  /// In en, this message translates to:
  /// **'only before the major action'**
  String get actionBeforeMajor;

  /// The target of the action on the battle map is farther than the action reaches. The same number is yards in English and metres in Ukrainian.
  ///
  /// In en, this message translates to:
  /// **'{name} is out of reach: {meters} yd'**
  String actionTargetTooFar(String name, int meters);

  /// The target of the action on the battle map is too close for it, such as a foe already next to a charging hero.
  ///
  /// In en, this message translates to:
  /// **'{name} is too close'**
  String actionTargetTooClose(String name);

  /// No description provided for @healingAlly.
  ///
  /// In en, this message translates to:
  /// **'The ally regains {health} Health'**
  String healingAlly(int health);

  /// No description provided for @healingDetails.
  ///
  /// In en, this message translates to:
  /// **'(dragon die {die} + Cunning {cunning})'**
  String healingDetails(String die, int cunning);

  /// No description provided for @majorActionCount.
  ///
  /// In en, this message translates to:
  /// **'{left}/1 major'**
  String majorActionCount(int left);

  /// No description provided for @minorActionCount.
  ///
  /// In en, this message translates to:
  /// **'{left}/1 minor'**
  String minorActionCount(int left);

  /// No description provided for @twoMinorActionCount.
  ///
  /// In en, this message translates to:
  /// **'{left}/2 minor'**
  String twoMinorActionCount(int left);

  /// The same number is yards in English and metres in Ukrainian.
  ///
  /// In en, this message translates to:
  /// **'{left}/{total} yd'**
  String metersLeftCount(int left, int total);

  /// No description provided for @oneMajorAction.
  ///
  /// In en, this message translates to:
  /// **'1 Major Action'**
  String get oneMajorAction;

  /// No description provided for @oneMinorAction.
  ///
  /// In en, this message translates to:
  /// **'1 Minor\nAction'**
  String get oneMinorAction;

  /// No description provided for @actionCounterTooltip.
  ///
  /// In en, this message translates to:
  /// **'What is left of the turn'**
  String get actionCounterTooltip;

  /// No description provided for @actionCountOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get actionCountOr;

  /// No description provided for @combatSourceBase.
  ///
  /// In en, this message translates to:
  /// **'Base value'**
  String get combatSourceBase;

  /// No description provided for @combatSourceStatBlock.
  ///
  /// In en, this message translates to:
  /// **'Stat block'**
  String get combatSourceStatBlock;

  /// No description provided for @combatSourceMounted.
  ///
  /// In en, this message translates to:
  /// **'Mounted (Riding)'**
  String get combatSourceMounted;

  /// No description provided for @combatSourceUntrainedArmor.
  ///
  /// In en, this message translates to:
  /// **'No training for the armor'**
  String get combatSourceUntrainedArmor;

  /// No description provided for @combatSourceHalfSpeed.
  ///
  /// In en, this message translates to:
  /// **'Half of Speed'**
  String get combatSourceHalfSpeed;

  /// No description provided for @combatSourceDoubleSpeed.
  ///
  /// In en, this message translates to:
  /// **'Double Speed'**
  String get combatSourceDoubleSpeed;

  /// No description provided for @combatSourceLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get combatSourceLost;

  /// No description provided for @combatSourceSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get combatSourceSpent;

  /// No description provided for @combatSourceLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}: {attribute} {value}'**
  String combatSourceLevel(int level, String attribute, int value);

  /// No description provided for @combatSourceLevelRoll.
  ///
  /// In en, this message translates to:
  /// **'Level {level}: {attribute} {value}, roll {roll}'**
  String combatSourceLevelRoll(
    int level,
    String attribute,
    int value,
    int roll,
  );

  /// No description provided for @changeCombatValueTitle.
  ///
  /// In en, this message translates to:
  /// **'Change this value?'**
  String get changeCombatValueTitle;

  /// No description provided for @changeCombatValueMessage.
  ///
  /// In en, this message translates to:
  /// **'The new value may not match the rules of the game. The difference is kept in the \"{source}\" row, where it can be removed.'**
  String changeCombatValueMessage(String source);

  /// No description provided for @majorActionUsedNote.
  ///
  /// In en, this message translates to:
  /// **'The major action of this turn is already taken'**
  String get majorActionUsedNote;

  /// No description provided for @minorActionUsedNote.
  ///
  /// In en, this message translates to:
  /// **'The minor action of this turn is already taken'**
  String get minorActionUsedNote;

  /// No description provided for @twoMinorActionsUsedNote.
  ///
  /// In en, this message translates to:
  /// **'This turn is already spent on two minor actions'**
  String get twoMinorActionsUsedNote;

  /// No description provided for @actionTooLateNote.
  ///
  /// In en, this message translates to:
  /// **'Only before the major action, which is already taken this turn'**
  String get actionTooLateNote;

  /// No description provided for @damageNeedsAttack.
  ///
  /// In en, this message translates to:
  /// **'Roll the attack first: damage is dealt only on a hit'**
  String get damageNeedsAttack;

  /// No description provided for @damageAwaitsAnswer.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the GM to tell whether the attack hit'**
  String get damageAwaitsAnswer;

  /// No description provided for @damageAwaitsHero.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the device of the player ({name}) to tell whether the attack hit'**
  String damageAwaitsHero(String name);

  /// No description provided for @attackAwaitsGm.
  ///
  /// In en, this message translates to:
  /// **'Attack: waiting for the GM ({name})'**
  String attackAwaitsGm(String name);

  /// No description provided for @attackAwaitsPlayer.
  ///
  /// In en, this message translates to:
  /// **'Attack: waiting for the player ({name})'**
  String attackAwaitsPlayer(String name);

  /// No description provided for @castAwaitsTests.
  ///
  /// In en, this message translates to:
  /// **'{spell}: waiting for the test ({names})'**
  String castAwaitsTests(String spell, String names);

  /// No description provided for @rollHistoryCancelled.
  ///
  /// In en, this message translates to:
  /// **'cancelled'**
  String get rollHistoryCancelled;

  /// No description provided for @rollHistoryRewound.
  ///
  /// In en, this message translates to:
  /// **'taken back'**
  String get rollHistoryRewound;

  /// No description provided for @damageAttackMissed.
  ///
  /// In en, this message translates to:
  /// **'The attack missed: damage is dealt only on a hit'**
  String get damageAttackMissed;

  /// No description provided for @damageAlreadyRolled.
  ///
  /// In en, this message translates to:
  /// **'The damage of this attack is already rolled: make another attack first'**
  String get damageAlreadyRolled;

  /// No description provided for @effectAlreadyRolled.
  ///
  /// In en, this message translates to:
  /// **'The effect of this cast is already rolled: cast the spell again first'**
  String get effectAlreadyRolled;

  /// No description provided for @effectAlreadyActive.
  ///
  /// In en, this message translates to:
  /// **'Already in effect {duration}'**
  String effectAlreadyActive(String duration);

  /// No description provided for @testsShort.
  ///
  /// In en, this message translates to:
  /// **'Tests'**
  String get testsShort;

  /// No description provided for @effectNeedsCast.
  ///
  /// In en, this message translates to:
  /// **'Cast the spell first'**
  String get effectNeedsCast;

  /// No description provided for @effectCastFailed.
  ///
  /// In en, this message translates to:
  /// **'The spell was not cast: the last casting roll failed'**
  String get effectCastFailed;

  /// No description provided for @actionStillWorks.
  ///
  /// In en, this message translates to:
  /// **'The button still works if the GM allows it'**
  String get actionStillWorks;

  /// No description provided for @actionTestShort.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get actionTestShort;

  /// No description provided for @performActionShort.
  ///
  /// In en, this message translates to:
  /// **'Take'**
  String get performActionShort;

  /// No description provided for @healingShort.
  ///
  /// In en, this message translates to:
  /// **'Healing'**
  String get healingShort;

  /// No description provided for @endRoundTooltip.
  ///
  /// In en, this message translates to:
  /// **'The round is over: effects until the end of the round are over too'**
  String get endRoundTooltip;

  /// No description provided for @spellExtendTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pay the Mana to keep the spell for one more round'**
  String get spellExtendTooltip;

  /// No description provided for @expertStrikeLimit.
  ///
  /// In en, this message translates to:
  /// **'This is the most that can be traded'**
  String get expertStrikeLimit;

  /// No description provided for @battleMap.
  ///
  /// In en, this message translates to:
  /// **'Battle map'**
  String get battleMap;

  /// No description provided for @battleMapEnter.
  ///
  /// In en, this message translates to:
  /// **'Join the map'**
  String get battleMapEnter;

  /// No description provided for @battleMapLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave the map'**
  String get battleMapLeave;

  /// No description provided for @battleMapClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the map?'**
  String get battleMapClearTitle;

  /// No description provided for @battleMapClearQuestion.
  ///
  /// In en, this message translates to:
  /// **'All tokens and spell effects will be gone. You cannot bring them back.'**
  String get battleMapClearQuestion;

  /// No description provided for @battleMapClearFight.
  ///
  /// In en, this message translates to:
  /// **'The fight will end too.'**
  String get battleMapClearFight;

  /// No description provided for @battleMapClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get battleMapClearConfirm;

  /// No description provided for @battleMapClear.
  ///
  /// In en, this message translates to:
  /// **'Clear the map'**
  String get battleMapClear;

  /// No description provided for @battleMapEnemies.
  ///
  /// In en, this message translates to:
  /// **'Enemies'**
  String get battleMapEnemies;

  /// No description provided for @battleMapAllies.
  ///
  /// In en, this message translates to:
  /// **'Allies of the players'**
  String get battleMapAllies;

  /// No description provided for @battleMapEmptySide.
  ///
  /// In en, this message translates to:
  /// **'Drag a token here'**
  String get battleMapEmptySide;

  /// No description provided for @battleMapHideList.
  ///
  /// In en, this message translates to:
  /// **'Hide the list of NPCs and characters'**
  String get battleMapHideList;

  /// No description provided for @battleMapShowList.
  ///
  /// In en, this message translates to:
  /// **'Show the list of NPCs and characters'**
  String get battleMapShowList;

  /// No description provided for @battleMapTokenHealth.
  ///
  /// In en, this message translates to:
  /// **'{name} - Health {health}/{maxHealth}'**
  String battleMapTokenHealth(String name, int health, int maxHealth);

  /// No description provided for @battleMapAddNpc.
  ///
  /// In en, this message translates to:
  /// **'Add to the map: {name}'**
  String battleMapAddNpc(String name);

  /// No description provided for @battleMapRemoveToken.
  ///
  /// In en, this message translates to:
  /// **'Remove from the map: {name}'**
  String battleMapRemoveToken(String name);

  /// No description provided for @battleMapNoNpcs.
  ///
  /// In en, this message translates to:
  /// **'No NPCs yet. Add them on the NPCs screen.'**
  String get battleMapNoNpcs;

  /// The same number is yards in English and metres in Ukrainian.
  ///
  /// In en, this message translates to:
  /// **'{distance} yd'**
  String battleMapDistance(int distance);

  /// No description provided for @moveCostRunGoesOn.
  ///
  /// In en, this message translates to:
  /// **'the run goes on'**
  String get moveCostRunGoesOn;

  /// No description provided for @moveCostMoveGoesOn.
  ///
  /// In en, this message translates to:
  /// **'the move goes on'**
  String get moveCostMoveGoesOn;

  /// No description provided for @moveCostMinor.
  ///
  /// In en, this message translates to:
  /// **'minor action'**
  String get moveCostMinor;

  /// No description provided for @moveCostRunInstead.
  ///
  /// In en, this message translates to:
  /// **'major action instead of the minor'**
  String get moveCostRunInstead;

  /// No description provided for @moveCostMajor.
  ///
  /// In en, this message translates to:
  /// **'major action'**
  String get moveCostMajor;

  /// No description provided for @moveCostMajorAndMinor.
  ///
  /// In en, this message translates to:
  /// **'major and minor actions'**
  String get moveCostMajorAndMinor;

  /// No description provided for @moveCostOver.
  ///
  /// In en, this message translates to:
  /// **'over major and minor actions'**
  String get moveCostOver;

  /// No description provided for @rollHistoryMana.
  ///
  /// In en, this message translates to:
  /// **'Mana ({spell})'**
  String rollHistoryMana(String spell);

  /// No description provided for @spellTurnMana.
  ///
  /// In en, this message translates to:
  /// **'Mana {dice}'**
  String spellTurnMana(String dice);

  /// No description provided for @manaNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Mana'**
  String get manaNoteLabel;

  /// No description provided for @spellNoteShielded.
  ///
  /// In en, this message translates to:
  /// **'spell shield, the spell does not work'**
  String get spellNoteShielded;

  /// No description provided for @spellNoteWithoutMana.
  ///
  /// In en, this message translates to:
  /// **'no mana, the spell does not work'**
  String get spellNoteWithoutMana;

  /// No description provided for @spellNoteStopped.
  ///
  /// In en, this message translates to:
  /// **'stopped the spell'**
  String get spellNoteStopped;

  /// No description provided for @spellNoteDispelled.
  ///
  /// In en, this message translates to:
  /// **'{spell} is dispelled'**
  String spellNoteDispelled(String spell);

  /// No description provided for @castAwaitsStop.
  ///
  /// In en, this message translates to:
  /// **'{spell}: waiting whether it is stopped ({names})'**
  String castAwaitsStop(String spell, String names);

  /// No description provided for @castQuestion.
  ///
  /// In en, this message translates to:
  /// **'{caster} spends {cost} MP'**
  String castQuestion(String caster, int cost);

  /// No description provided for @castQuestionStop.
  ///
  /// In en, this message translates to:
  /// **'Stop for {cost} MP'**
  String castQuestionStop(int cost);

  /// No description provided for @castQuestionLet.
  ///
  /// In en, this message translates to:
  /// **'Let it be'**
  String get castQuestionLet;

  /// No description provided for @dispelOn.
  ///
  /// In en, this message translates to:
  /// **'{spell} on {name}, test vs {number}'**
  String dispelOn(String spell, String name, int number);

  /// No description provided for @dispelZone.
  ///
  /// In en, this message translates to:
  /// **'{spell}, the zone, test vs {number}'**
  String dispelZone(String spell, int number);

  /// No description provided for @dispelSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get dispelSkip;

  /// No description provided for @bloomDismiss.
  ///
  /// In en, this message translates to:
  /// **'For {points} SP'**
  String bloomDismiss(int points);

  /// No description provided for @bloomDismissTooltip.
  ///
  /// In en, this message translates to:
  /// **'Dismiss the spell for stunt points: only for spell stunts, until the end of the turn'**
  String get bloomDismissTooltip;

  /// No description provided for @bloomPoints.
  ///
  /// In en, this message translates to:
  /// **'{points} SP for spell stunts until the end of the turn'**
  String bloomPoints(int points);

  /// No description provided for @bloomStunts.
  ///
  /// In en, this message translates to:
  /// **'Spell stunts'**
  String get bloomStunts;

  /// No description provided for @zoneEventCaught.
  ///
  /// In en, this message translates to:
  /// **'In the area: {names}'**
  String zoneEventCaught(String names);

  /// No description provided for @magicalEffectAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a magical effect'**
  String get magicalEffectAdd;

  /// No description provided for @magicalEffectName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get magicalEffectName;

  /// No description provided for @magicalEffectResistance.
  ///
  /// In en, this message translates to:
  /// **'Resistance'**
  String get magicalEffectResistance;

  /// No description provided for @magicalEffectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get magicalEffectConfirm;

  /// No description provided for @effectNoCasting.
  ///
  /// In en, this message translates to:
  /// **'cannot cast spells'**
  String get effectNoCasting;

  /// No description provided for @spellHealthPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'Spells and Health'**
  String get spellHealthPanelTitle;

  /// No description provided for @spellDyingTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} has fallen to 0 Health'**
  String spellDyingTitle(String name);

  /// No description provided for @spellDeathTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} dies'**
  String spellDeathTitle(String name);

  /// No description provided for @spellDeathBlast.
  ///
  /// In en, this message translates to:
  /// **'Explodes for {dice} damage: {names}'**
  String spellDeathBlast(String dice, String names);

  /// No description provided for @spellDeathBlastNobody.
  ///
  /// In en, this message translates to:
  /// **'Explodes, but there is nobody within {meters} yards'**
  String spellDeathBlastNobody(int meters);

  /// No description provided for @spellDeathMove.
  ///
  /// In en, this message translates to:
  /// **'Goes on to another enemy within {meters} yards. {caster} picks them'**
  String spellDeathMove(int meters, String caster);

  /// No description provided for @spellDeathSpirit.
  ///
  /// In en, this message translates to:
  /// **'A spirit rises and fights for {caster}, rounds: {rounds}'**
  String spellDeathSpirit(String caster, int rounds);

  /// No description provided for @spellDeathHealth.
  ///
  /// In en, this message translates to:
  /// **'{name} gains Health for the Constitution of the dead'**
  String spellDeathHealth(String name);

  /// No description provided for @spellDeathMana.
  ///
  /// In en, this message translates to:
  /// **'{name} gains Mana for the Magic of the dead'**
  String spellDeathMana(String name);

  /// No description provided for @spellDeathWard.
  ///
  /// In en, this message translates to:
  /// **'{spell} may still heal them: wait for its roll first'**
  String spellDeathWard(String spell);

  /// No description provided for @spellDeathConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get spellDeathConfirm;

  /// No description provided for @spellDeathDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get spellDeathDecline;

  /// No description provided for @spellSpiritName.
  ///
  /// In en, this message translates to:
  /// **'{name} (spirit)'**
  String spellSpiritName(String name);

  /// No description provided for @spellSparedHit.
  ///
  /// In en, this message translates to:
  /// **'An ordinary weapon does not hurt a spirit. Damage of the hit: {damage}'**
  String spellSparedHit(int damage);

  /// No description provided for @spellSparedHitCount.
  ///
  /// In en, this message translates to:
  /// **'Count the damage'**
  String get spellSparedHitCount;

  /// No description provided for @spellBlastFrom.
  ///
  /// In en, this message translates to:
  /// **'{name} explodes. Hit: {targets}'**
  String spellBlastFrom(String name, String targets);

  /// No description provided for @spellMoveFrom.
  ///
  /// In en, this message translates to:
  /// **'{name} is dead. Whom does the spell go on to?'**
  String spellMoveFrom(String name);

  /// No description provided for @spellMoveNobody.
  ///
  /// In en, this message translates to:
  /// **'There is no enemy near'**
  String get spellMoveNobody;

  /// No description provided for @spellMoveWaiting.
  ///
  /// In en, this message translates to:
  /// **'{name} picks a new target'**
  String spellMoveWaiting(String name);

  /// No description provided for @spellReactionDrop.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get spellReactionDrop;

  /// No description provided for @spellWardFired.
  ///
  /// In en, this message translates to:
  /// **'{name} has little Health left'**
  String spellWardFired(String name);

  /// No description provided for @spellHoldFrom.
  ///
  /// In en, this message translates to:
  /// **'{name} was caught by the explosion'**
  String spellHoldFrom(String name);

  /// No description provided for @battleMapMarkDead.
  ///
  /// In en, this message translates to:
  /// **'{name} is dead'**
  String battleMapMarkDead(String name);

  /// No description provided for @effectDamage.
  ///
  /// In en, this message translates to:
  /// **'{bonus} damage'**
  String effectDamage(String bonus);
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
