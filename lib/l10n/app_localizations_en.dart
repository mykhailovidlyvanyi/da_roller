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
  String get continueCharacterCreation => 'Continue character creation';

  @override
  String get createNewCharacter => 'CREATE NEW CHARACTER';

  @override
  String get createCharacter => 'Create Character';

  @override
  String get back => 'BACK';

  @override
  String get next => 'NEXT';

  @override
  String get saveAsDraft => 'SAVE AS DRAFT';

  @override
  String get draftSaved => 'SAVED';

  @override
  String get saveDraftDialogTitle => 'Save draft?';

  @override
  String get saveDraftDialogMessage =>
      'The character is not saved. Save it as a draft to continue creation later from this step?';

  @override
  String get dontSaveDraft => 'DON\'T SAVE';

  @override
  String get saveDraft => 'SAVE DRAFT';

  @override
  String unableToRollDice(String error) {
    return 'Unable to roll dice: $error';
  }

  @override
  String get noBackgroundBonusForRoll => 'No Background bonus for this roll.';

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
  String get selectHomeCountyToContinue => 'Select a Home County to continue.';

  @override
  String get homeCountySelected => 'Home County selected.';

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
  String chooseFocusOfCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Choose 1 of $count Focuses to continue.',
      one: 'Choose the Focus to continue.',
    );
    return '$_temp0';
  }

  @override
  String get focusSelected => 'Focus selected.';

  @override
  String get caste => 'Caste';

  @override
  String get race => 'Race';

  @override
  String get resistances => 'Resistances';

  @override
  String resistanceTo(String name) {
    return 'Resistance: $name';
  }

  @override
  String get resistanceHint =>
      'Tap before such a test: it counts only for your next attribute or focus test';

  @override
  String get greyWarden => 'Grey Warden';

  @override
  String get tranquil => 'Tranquil';

  @override
  String chooseCasteOfCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Choose 1 of $count castes to continue.',
      one: 'Choose the caste to continue.',
    );
    return '$_temp0';
  }

  @override
  String get casteSelected => 'Caste selected.';

  @override
  String get randomBackgroundBonuses => 'Random Background Bonuses';

  @override
  String get randomBonusesHint =>
      'Roll 2d6 twice to receive two different bonuses from your Race and Background combination.';

  @override
  String get notRolledYet => 'Not rolled yet';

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
  String chooseWeaponGroupsToContinue(int count, int selected) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'weapon groups',
      one: 'weapon group',
    );
    return 'Choose $count additional $_temp0 to continue ($selected/$count selected).';
  }

  @override
  String weaponGroupsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Weapon groups selected.',
      one: 'Weapon group selected.',
    );
    return '$_temp0';
  }

  @override
  String choosePowerOptionsToContinue(int count, int selected) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count options',
      one: '1 option',
    );
    return 'Choose $_temp0 to continue ($selected/$count selected).';
  }

  @override
  String powerOptionsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Options selected.',
      one: 'Option selected.',
    );
    return '$_temp0';
  }

  @override
  String talentLanguagesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'New languages',
      one: 'New language',
    );
    return '$_temp0';
  }

  @override
  String chooseLanguagesToContinue(int count, int selected) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count languages',
      one: '1 language',
    );
    return 'Choose $_temp0 to continue ($selected/$count selected).';
  }

  @override
  String languagesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Languages selected.',
      one: 'Language selected.',
    );
    return '$_temp0';
  }

  @override
  String get languageKnown => 'You already know this language.';

  @override
  String talentFocusesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Focuses to reroll failed tests with',
      one: 'Focus to reroll failed tests with',
    );
    return '$_temp0';
  }

  @override
  String chooseTalentFocusesToContinue(int count, int selected) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count focuses',
      one: '1 focus',
    );
    return 'Choose $_temp0 to continue ($selected/$count selected).';
  }

  @override
  String talentFocusesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Focuses selected.',
      one: 'Focus selected.',
    );
    return '$_temp0';
  }

  @override
  String get talentFocusTaken => 'This focus is already chosen for the talent.';

  @override
  String talentFocusesChosen(String talent, String focuses) {
    return '$talent - rerolls failed tests: $focuses';
  }

  @override
  String talentFocusesMissing(int count, String talent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'choose $count focuses',
      one: 'choose a focus',
    );
    return '$talent: $_temp0';
  }

  @override
  String get grimoire => 'Grimoire';

  @override
  String chooseSpellsToContinue(int count, int selected) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spells',
      one: '1 spell',
    );
    return 'Add $_temp0 to the grimoire to continue ($selected/$count added).';
  }

  @override
  String get grimoireComplete => 'The grimoire is complete.';

  @override
  String get grimoireEmpty =>
      'No spells yet. Choose a spell from the list and add it to the grimoire.';

  @override
  String get noSpellsAvailable => 'No spells available.';

  @override
  String get chooseSpell => 'Choose a spell';

  @override
  String get chooseSpellMessage =>
      'Select a spell from the list to see its description and add it to the grimoire.';

  @override
  String get addToGrimoire => 'Add to Grimoire';

  @override
  String get removeFromGrimoire => 'Remove from Grimoire';

  @override
  String get grimoireFullHint =>
      'The grimoire is full. Remove a spell to add another one.';

  @override
  String get spellManaCost => 'Mana cost';

  @override
  String get spellCastingTime => 'Casting time';

  @override
  String get spellTargetNumber => 'Target number';

  @override
  String get spellTest => 'Test';

  @override
  String get spellPrerequisites => 'Requirements';

  @override
  String get spellInGrimoire => 'Already in the grimoire';

  @override
  String spellRequires(String requirements) {
    return 'Requires: $requirements';
  }

  @override
  String get levelUpChooseSpell => 'Choose a spell';

  @override
  String get spells => 'Spells';

  @override
  String get spellTargetNumberShort => 'TN';

  @override
  String get spellResist => 'Resist';

  @override
  String get spellPower => 'Power';

  @override
  String get spellEffect => 'Effect';

  @override
  String spellResistAgainst(String test, int power) {
    return '$test vs $power';
  }

  @override
  String spellOpposedAgainst(String test, String casterTest) {
    return '$test vs $casterTest';
  }

  @override
  String get targetTestAwaited => 'The target has not made its test yet';

  @override
  String get targetTestPassed =>
      'The target passed its test: this spell deals no damage to them';

  @override
  String targetTestRollFirst(String name) {
    return 'Roll the highlighted test against $name first';
  }

  @override
  String targetTestRequest(String name, String spell) {
    return '$name: $spell - roll the highlighted test';
  }

  @override
  String targetTestWaitingFor(String name) {
    return 'Waiting for the test of $name';
  }

  @override
  String targetTestMayReroll(String name) {
    return '$name may still roll the test again';
  }

  @override
  String get testMayReroll =>
      'The test has failed, but it may still be rolled again';

  @override
  String targetTestWon(String name) {
    return '$name wins the opposed test';
  }

  @override
  String get targetTestTie => 'A tie: both roll again';

  @override
  String get npcTests => 'NPC tests';

  @override
  String npcTestAgainst(String name, String spell) {
    return '$name: $spell';
  }

  @override
  String spellSecondaryTargets(int count) {
    return 'Targets ($count)';
  }

  @override
  String spellPickSecondaryTooltip(int count, int meters) {
    return 'Pick up to $count more targets within $meters m of the first one on the map';
  }

  @override
  String get spellPickSecondaryDone => 'Done picking the targets';

  @override
  String get areaPickButton => 'Pick a place';

  @override
  String get areaPickTargetsButton => 'Pick targets';

  @override
  String areaPickTooltip(int cost) {
    return 'Pick on the map whom the spell works on. The Mana is spent only when you cast it ($cost Mana)';
  }

  @override
  String get areaPickPlace => 'Tap a hexagon to place the area';

  @override
  String get areaPickTargetPlace => 'Tap a token to place the area around it';

  @override
  String get areaPickDirection => 'Tap a hexagon to pick the direction';

  @override
  String get areaPickMove => 'Tap another hexagon to move the area';

  @override
  String get areaPickChangeTargets =>
      'Tap a token in the area to add it or take it out';

  @override
  String get areaPickChangeSecondary =>
      'Tap a token in the area to add it or take it out. Tap the main target to start over';

  @override
  String areaPickTargets(int count) {
    return 'Tap the tokens to pick up to $count targets';
  }

  @override
  String castTestResults(String spell, String failed, String passed) {
    return '$spell: test failed - $failed; passed - $passed';
  }

  @override
  String spellpowerValue(int power) {
    return 'Spellpower $power';
  }

  @override
  String spellNoResist(int power) {
    return 'No test. Spellpower $power';
  }

  @override
  String get spellCast => 'Cast';

  @override
  String get spellCasting => 'Casting';

  @override
  String get spellpower => 'Spellpower';

  @override
  String spellCastTooltip(int cost) {
    return 'Cast: spend $cost Mana and roll 3d6 + Magic + focus';
  }

  @override
  String get spellRollHealing => 'Roll healing';

  @override
  String get spellCastOnSelf => 'On yourself';

  @override
  String spellCastOnSelfTooltip(int cost) {
    return 'Cast the spell on yourself ($cost Mana)';
  }

  @override
  String get spellCastTarget => 'Target';

  @override
  String spellCastTargetGone(String name) {
    return '$name is out of reach now';
  }

  @override
  String get spellCastOutOfFight =>
      'The casting takes longer than a turn: only out of a fight';

  @override
  String get spellCastFromGrimoire => 'Cast from the grimoire';

  @override
  String revivalRefused(String name) {
    return '$name is not dying: their Health has not changed';
  }

  @override
  String spellStrengthen(int cost) {
    return 'Strengthen: +$cost Mana';
  }

  @override
  String spellWeaken(int cost) {
    return 'Weaken: -$cost Mana';
  }

  @override
  String get spellStrongest => 'This is the strongest version';

  @override
  String get spellWeakest => 'This is the weakest version';

  @override
  String get spellNotEnoughManaToStrengthen =>
      'Not enough Mana to strengthen the spell';

  @override
  String spellPowerStep(int step) {
    return 'Power $step';
  }

  @override
  String get spellPenetratingShort => 'pen.';

  @override
  String get spellPenetratingTooltip => 'Penetrating damage ignores armor';

  @override
  String get spellBonus => 'Bonus';

  @override
  String spellRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds',
      one: '1 round',
    );
    return '$_temp0';
  }

  @override
  String spellMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String spellHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String spellTargets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count targets',
      one: '1 target',
    );
    return '$_temp0';
  }

  @override
  String get openGrimoireTooltip =>
      'Open the grimoire with the full descriptions';

  @override
  String get close => 'Close';

  @override
  String diceTargetNumber(int target) {
    return 'TN $target';
  }

  @override
  String get diceHitTooltip => 'The total reached the Defence of the target';

  @override
  String get diceMissTooltip =>
      'The total fell short of the Defence of the target';

  @override
  String get healthNoteLabel => 'Health';

  @override
  String get healthNoteFull => 'maximum';

  @override
  String get healthNoteNotDying => 'no change, not dying';

  @override
  String get diceSuccess => 'Success';

  @override
  String get diceFailure => 'Failure';

  @override
  String diceSuccessTooltip(int target) {
    return 'The total reached the target number $target';
  }

  @override
  String diceFailureTooltip(int target) {
    return 'The total fell short of the target number $target';
  }

  @override
  String get startingHealthSubject => 'starting health';

  @override
  String rollStartingHealthToContinue(String dice) {
    return 'Roll $dice to determine your starting Health and continue.';
  }

  @override
  String startingHealthRolled(int health) {
    return 'Starting Health: $health.';
  }

  @override
  String get startingManaSubject => 'starting mana';

  @override
  String rollStartingManaToContinue(String dice) {
    return 'Roll $dice to determine your starting Mana and continue.';
  }

  @override
  String startingManaRolled(int mana) {
    return 'Starting Mana: $mana.';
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
  String quantity(int count) {
    return 'Quantity: $count';
  }

  @override
  String get chooseYourWeapons => 'Choose Your Weapons';

  @override
  String get chooseWeaponsHint =>
      'Choose free weapons from the groups you are proficient in. You can choose the same weapon more than once.';

  @override
  String freeWeaponsChosen(int chosen, int total) {
    return 'Chosen: $chosen of $total';
  }

  @override
  String get mageStaffHint =>
      'The Staff is given automatically and does not count.';

  @override
  String get noWeaponsForClass =>
      'No weapons available for your proficiencies.';

  @override
  String minimumStrength(int value) {
    return 'Minimum Strength: $value';
  }

  @override
  String get addFree => 'Choose';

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
  String get buy => 'Buy';

  @override
  String ammunitionPackName(String name) {
    return '$name (pack of 20)';
  }

  @override
  String buyOneMorePackTooltip(String name) {
    return 'Buy one more pack of 20 $name';
  }

  @override
  String sellOnePackTooltip(String name) {
    return 'Sell one pack of 20 $name';
  }

  @override
  String get chooseFreeWeaponTooltip => 'Choose free weapon';

  @override
  String addFreeWeaponTooltip(String name) {
    return 'Add one more free $name as a class weapon';
  }

  @override
  String removeFreeWeaponTooltip(String name) {
    return 'Remove free $name';
  }

  @override
  String get freeWeaponLimitReachedTooltip => 'Free class weapon limit reached';

  @override
  String get freeWeaponCannotBeRemovedTooltip =>
      'This free class weapon cannot be removed';

  @override
  String get notEnoughStrengthTooltip => 'Not enough Strength for this weapon';

  @override
  String buyItemTooltip(String name) {
    return 'Buy $name';
  }

  @override
  String buyOneMoreTooltip(String name) {
    return 'Buy one more $name';
  }

  @override
  String sellOneTooltip(String name) {
    return 'Sell one $name';
  }

  @override
  String get notEnoughFundsTooltip => 'Not enough funds';

  @override
  String get rollStartingMoneyFirstTooltip => 'Roll starting money first';

  @override
  String get cannotSellClassItemTooltip =>
      'This item cannot be sold due to class rules';

  @override
  String get startingItemCannotBeSoldTooltip =>
      'Starting equipment cannot be sold';

  @override
  String get shields => 'Shields';

  @override
  String defenseBonus(int bonus) {
    return '+$bonus Defense';
  }

  @override
  String get ammunition => 'Ammunition';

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

  @override
  String get weaponProficiencies => 'Weapon Proficiencies';

  @override
  String get abilitiesAndTalents => 'Abilities & Talents';

  @override
  String get equipment => 'Equipment';

  @override
  String get money => 'Money';

  @override
  String get notes => 'Notes';

  @override
  String get characterNotesHint =>
      'What to remember: events, names, debts, promises';

  @override
  String get characterAbilities => 'Character abilities';

  @override
  String get hero => 'Hero';

  @override
  String get biography => 'Biography';

  @override
  String get editName => 'Edit name';

  @override
  String get finishEditingName => 'Finish editing the name';

  @override
  String get collapse => 'Collapse';

  @override
  String get expand => 'Expand';

  @override
  String get focusLetter => 'f';

  @override
  String get rollFocusTooltip => 'Roll a focus test';

  @override
  String get loadingUpper => 'LOADING...';

  @override
  String get addPhoto => 'ADD PHOTO';

  @override
  String get name => 'Name';

  @override
  String get background => 'Background';

  @override
  String get characterClass => 'Class';

  @override
  String get experience => 'Experience';

  @override
  String get level => 'Level';

  @override
  String get characterAppearanceHint => 'Describe character appearance';

  @override
  String get combat => 'Combat';

  @override
  String get combatStatistics => 'Combat statistics';

  @override
  String get defense => 'Defense';

  @override
  String get defence => 'Defence';

  @override
  String get shieldBonus => 'Shield bonus';

  @override
  String get shieldActive => 'Shield active';

  @override
  String get armor => 'Armor';

  @override
  String get shield => 'Shield';

  @override
  String get armorPenalty => 'Armor penalty';

  @override
  String get armorType => 'Armor type';

  @override
  String armorOfType(String type) {
    return 'Armor ($type)';
  }

  @override
  String get leatherArmor => 'Leather';

  @override
  String get mailArmor => 'Mail';

  @override
  String get plateArmor => 'Plate';

  @override
  String get movement => 'Movement';

  @override
  String get speed => 'Speed';

  @override
  String get charge => 'Charge';

  @override
  String get run => 'Run';

  @override
  String get mounted => 'Mounted';

  @override
  String get prone => 'Prone';

  @override
  String get maxHealth => 'Max health';

  @override
  String get currentHealth => 'Current health';

  @override
  String get bonusHealth => 'Bonus health';

  @override
  String get bonusHealthTooltip =>
      'Lost before current Health. Never below 0 and not restored by rest or healing';

  @override
  String get dyingRounds => 'Rounds until death';

  @override
  String dyingRound(int round) {
    return 'Round $round';
  }

  @override
  String get dyingRoundsHint =>
      'Health is 0: the character can only speak. Heal them before the rounds run out';

  @override
  String get dyingRoundsOver => 'No rounds left without healing';

  @override
  String get maxMana => 'Max mana';

  @override
  String get currentMana => 'Current mana';

  @override
  String get clearBonusHealth => 'Clear bonus health';

  @override
  String get clearBonusMana => 'Clear bonus mana';

  @override
  String get bonusBlockedTooltip =>
      'Health is 0: the character is dying and needs healing before getting a bonus';

  @override
  String get bonusMana => 'Bonus mana';

  @override
  String get bonusManaTooltip =>
      'Spent before current Mana. Never below 0 and not restored by rest or meditation';

  @override
  String get damage => 'Damage';

  @override
  String get damageTaken => 'Damage taken';

  @override
  String get includeArmor => 'Include armor';

  @override
  String get penetratingDamage => 'Penetrating damage';

  @override
  String get healingReceived => 'Healing received';

  @override
  String breather(int minutes) {
    return 'Breather $minutes min';
  }

  @override
  String sleep(int hours) {
    return 'Sleep $hours h';
  }

  @override
  String get restManaHour => 'Rest 1 h';

  @override
  String breatherTooltip(
    int base,
    int constitution,
    int level,
    int total,
    int gain,
  ) {
    return 'Only after an encounter: $base + Constitution ($constitution) + level ($level) = $total. Restores $gain Health';
  }

  @override
  String sleepTooltip(
    int hours,
    int base,
    int constitution,
    int level,
    int total,
    int gain,
  ) {
    return 'At least $hours h of quiet sleep: $base + Constitution ($constitution) + level ($level) = $total. Restores $gain Health';
  }

  @override
  String restManaHourTooltip(int magic, int max) {
    return 'Each hour of rest or meditation: 1d6 + Magic ($magic), rolled on the dice panel. Up to $max Mana per roll';
  }

  @override
  String restManaFullTooltip(int hours, int missing) {
    return '$hours h of rest or meditation without a break: restores $missing Mana';
  }

  @override
  String get healthFullTooltip => 'Health is full: nothing to restore';

  @override
  String get manaFullTooltip => 'Mana is full: nothing to restore';

  @override
  String damageTakenTooltip(int armor) {
    return 'Subtracted after armor ($armor): from bonus Health first, then from current Health';
  }

  @override
  String get damageTakenNoArmorTooltip =>
      'Subtracted in full, armor is not counted: from bonus Health first, then from current Health';

  @override
  String damageTakenPenetratingTooltip(int armor) {
    return 'Penetrating damage, subtracted after half the armor ($armor, Armor Training Master): from bonus Health first, then from current Health';
  }

  @override
  String get damageTakenPenetratingNoArmorTooltip =>
      'Penetrating damage ignores armor, subtracted in full: from bonus Health first, then from current Health';

  @override
  String get shieldBonusUntrainedTooltip =>
      'Without Weapon and Shield Style a shield gives at most +1';

  @override
  String get shieldBonusFullTooltip =>
      'Weapon and Shield Style: the full bonus of the shield';

  @override
  String get shieldBonusMasterTooltip =>
      'Weapon and Shield Style (Master): the bonus of the shield +1';

  @override
  String get shieldPutAwayTooltip =>
      'The shield does not protect while the bow or crossbow is drawn';

  @override
  String get damageBlockedTooltip =>
      'Health is 0: the character is already dying, there is no Health left to lose';

  @override
  String healingReceivedTooltip(int missing) {
    return 'Potions, spells or an ally\'s help. Added to Health, up to $missing';
  }

  @override
  String get healingBlockedTooltip => 'Health is full: nothing to heal';

  @override
  String get armorStrain => 'Armor strain';

  @override
  String armorStrainStat(int strain) {
    return 'Strain $strain';
  }

  @override
  String armorStrainTooltip(int strain) {
    return 'Extra Mana for each spell cast in the equipped armor: +$strain';
  }

  @override
  String armorDexterityPenaltyTooltip(int penalty) {
    return 'Armor penalty without the training for this armor: -$penalty to Dexterity, its tests, attacks and Defence';
  }

  @override
  String notEnoughManaForSpell(int total, int available) {
    return 'Not enough Mana: the spell needs $total with armor strain, only $available left';
  }

  @override
  String get dyingRestTooltip =>
      'Health is 0: rest does not help, the character needs healing';

  @override
  String restManaFull(int hours) {
    return 'Rest $hours h';
  }

  @override
  String get rollAttack => 'Roll attack';

  @override
  String get rollDamage => 'Roll damage';

  @override
  String rollDamageOfFirst(String target, int count) {
    return 'Roll damage against $target. Attacks waiting for their damage: $count';
  }

  @override
  String get removeWeapon => 'Remove weapon';

  @override
  String get addWeaponDetails => 'Add weapon details...';

  @override
  String get attack => 'Attack';

  @override
  String get attackBonus => 'Attack Bonus';

  @override
  String get damageModifier => 'Damage Modifier';

  @override
  String get focusShort => 'F';

  @override
  String get weaponShort => 'W';

  @override
  String get talentShort => 'T';

  @override
  String get equip => 'Equip';

  @override
  String get unequip => 'Unequip';

  @override
  String get noRangedWeapons => 'No ranged weapons added';

  @override
  String get rangeLabel => 'Range';

  @override
  String get reload => 'Reload';

  @override
  String get majorAction => 'Major Action';

  @override
  String get minorAction => 'Minor Action';

  @override
  String usualReloadCost(String cost) {
    return 'Usually: $cost';
  }

  @override
  String get freeAction => 'Free Action';

  @override
  String get notApplicable => 'N/A';

  @override
  String get quantityShort => 'Qty';

  @override
  String get ammunitionTypeShort => 'Type';

  @override
  String get notSpecified => 'Not specified';

  @override
  String get removeAmmunition => 'Remove ammunition';

  @override
  String get addAmmunitionDetails => 'Add ammunition details...';

  @override
  String get addAmmunition => 'Add Ammunition';

  @override
  String get addMeleeWeapon => 'Add Melee Weapon';

  @override
  String get editItem => 'Edit';

  @override
  String get editMeleeWeapon => 'Edit Melee Weapon';

  @override
  String get addRangedWeapon => 'Add Ranged Weapon';

  @override
  String get editRangedWeapon => 'Edit Ranged Weapon';

  @override
  String get editAmmunition => 'Edit Ammunition';

  @override
  String get addMiscellaneousItem => 'Add Miscellaneous Item';

  @override
  String get editMiscellaneousItem => 'Edit Miscellaneous Item';

  @override
  String get addArmor => 'Add Armor';

  @override
  String get editArmor => 'Edit Armor';

  @override
  String get addShield => 'Add Shield';

  @override
  String get editShield => 'Edit Shield';

  @override
  String get armorRating => 'Armor rating';

  @override
  String get shieldDefenseBonus => 'Defense bonus';

  @override
  String get itemName => 'Name';

  @override
  String get weaponGroup => 'Weapon Group';

  @override
  String get mainAttribute => 'Main Attribute';

  @override
  String get minStrength => 'Min Strength';

  @override
  String get cost => 'Cost';

  @override
  String get weaponDetails => 'Weapon Details';

  @override
  String get twoHandedWeapon => 'Two-handed';

  @override
  String get strikeType => 'Strike Type';

  @override
  String get strikeTypePiercing => 'Piercing';

  @override
  String get strikeTypeSlashing => 'Slashing';

  @override
  String get strikeTypeNone => 'Not set';

  @override
  String get mageWeapon => 'Mage Weapon';

  @override
  String get shortRange => 'Short Range';

  @override
  String get longRange => 'Long Range';

  @override
  String get quantityLabel => 'Quantity';

  @override
  String get details => 'Details';

  @override
  String get ammunitionType => 'Ammunition Type';

  @override
  String get ammunitionTypeArrows => 'Arrows';

  @override
  String get ammunitionTypeBolts => 'Bolts';

  @override
  String get noAmmunitionNeeded => 'None';

  @override
  String get ammunitionDetails => 'Ammunition Details';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get enterValidNumber => 'Enter a valid number';

  @override
  String minimumValue(int value) {
    return 'Minimum value is $value';
  }

  @override
  String get select => 'Select';

  @override
  String get addItem => 'Add Item';

  @override
  String get meleeWeapon => 'Melee Weapon';

  @override
  String get rangedWeapon => 'Ranged Weapon';

  @override
  String get miscellaneous => 'Miscellaneous';

  @override
  String get deleteItem => 'Delete item';

  @override
  String get equipped => 'Equipped';

  @override
  String get actions => 'Actions';

  @override
  String get allItemTypes => 'All';

  @override
  String typeFilter(String type) {
    return 'Type: $type';
  }

  @override
  String get noItemsInInventory => 'No items in inventory';

  @override
  String get searchCatalog => 'Search';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get nothingFound => 'Nothing found';

  @override
  String get createCustomItem => 'Create custom item';

  @override
  String get payFromPurse => 'Pay from purse';

  @override
  String get paymentAmount => 'Amount paid';

  @override
  String purseBalance(String amount) {
    return 'In purse: $amount';
  }

  @override
  String balanceAfterPayment(String amount) {
    return 'Left after payment: $amount';
  }

  @override
  String get editBeforeAdding => 'Edit first';

  @override
  String get add => 'Add';

  @override
  String get noFittingWeaponTooltip =>
      'No weapon in the inventory uses this ammunition';

  @override
  String get noFocusesYet => 'No focuses yet';

  @override
  String get manageFocuses => 'Manage Focuses';

  @override
  String get focusSourceBackground => 'Background';

  @override
  String get focusSourceClass => 'Class';

  @override
  String get focusSourceSpecialAbility => 'Special ability';

  @override
  String get focusSourceCustom => 'Custom';

  @override
  String get removeGainedFocusesTitle => 'Remove gained focuses?';

  @override
  String removeGainedFocusesMessage(String attribute) {
    return 'Your $attribute focuses will be saved without:';
  }

  @override
  String removedGainedFocus(String focus, String source) {
    return '$focus, gained from $source';
  }

  @override
  String get manageAttributeValue => 'Manage Value';

  @override
  String get attributeSourceRoll => 'Roll';

  @override
  String get attributeSourceBackground => 'Background';

  @override
  String attributeSourceBackgroundRoll(int number) {
    return 'Background Roll $number';
  }

  @override
  String get attributeSourceCustom => 'Custom';

  @override
  String get attributeSourceNone => 'none';

  @override
  String attributeAdvanceProgress(int progress, int cost, int next) {
    return 'Points spent: $progress of $cost to reach $next';
  }

  @override
  String attributeAdvancesSpent(int progress) {
    return 'Points spent: $progress';
  }

  @override
  String get changeGainedValuesTitle => 'Change gained values?';

  @override
  String changeGainedValuesMessage(String attribute) {
    return '$attribute will be saved with these changes:';
  }

  @override
  String changedGainedValue(String source, String from, String to) {
    return '$source: $from → $to';
  }

  @override
  String get noLanguages => 'No languages';

  @override
  String get canSpeak => 'Speak';

  @override
  String get canRead => 'Read';

  @override
  String get noWeaponProficiencies => 'No weapon proficiencies';

  @override
  String get noTalents => 'No talents';

  @override
  String get backToCharacters => 'Back to characters';

  @override
  String get diceSkins => 'Dice skins';

  @override
  String get apply => 'Apply';

  @override
  String get skinClassic => 'Classic';

  @override
  String get dragonDie => 'Dragon Die';

  @override
  String get skinSymbolDie => 'Symbol Die';

  @override
  String get rollAll => 'Roll all';

  @override
  String get total => 'Total';

  @override
  String dieNumber(int number) {
    return 'Die $number';
  }

  @override
  String get diceSumLabel => 'Dice Sum';

  @override
  String get modifier => 'Modifier';

  @override
  String get stunts => 'Stunts';

  @override
  String stuntCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stunts',
      one: '1 Stunt',
    );
    return '$_temp0';
  }

  @override
  String get combatStunts => 'Combat Stunts';

  @override
  String get spellStunts => 'Spell Stunts';

  @override
  String get favoriteStunt => 'Favorite stunt';

  @override
  String get addFavoriteStunt => 'Add to favorites';

  @override
  String get removeFavoriteStunt => 'Remove from favorites';

  @override
  String customStuntOf(String name) {
    return 'Only $name has this stunt';
  }

  @override
  String stuntPoints(int count) {
    return 'Stunt points: $count';
  }

  @override
  String get showStunts => 'Show stunts';

  @override
  String get closeStunts => 'Close stunts';

  @override
  String get dismissStunts => 'Dismiss stunts';

  @override
  String get rollHistory => 'Roll history';

  @override
  String get showRollHistory => 'Show the roll history';

  @override
  String get hideRollHistory => 'Hide the roll history';

  @override
  String get rollHistoryEmpty => 'No rolls yet';

  @override
  String rollHistoryAttack(String weapon) {
    return 'Attack ($weapon)';
  }

  @override
  String rollHistoryDamage(String weapon) {
    return 'Damage ($weapon)';
  }

  @override
  String get rollHistoryRestMana => 'Rest for Mana';

  @override
  String rollHistorySpellcasting(String spell) {
    return 'Cast ($spell)';
  }

  @override
  String rollHistoryHealing(String spell) {
    return 'Healing ($spell)';
  }

  @override
  String rollHistoryDice(int count) {
    return 'Roll ${count}d6';
  }

  @override
  String get levelUp => 'Level up';

  @override
  String get levelUpMaxLevelTooltip => 'The character is at the highest level';

  @override
  String get levelUpInFightTooltip =>
      'The level cannot be raised during a fight';

  @override
  String levelUpTitle(String name, int level) {
    return 'Congratulations! $name reaches level $level';
  }

  @override
  String levelUpTitleUnnamed(int level) {
    return 'Congratulations! Your hero reaches level $level';
  }

  @override
  String get levelUpSubtitle =>
      'Make every choice of the new level to raise your hero.';

  @override
  String get levelUpAdvanceTitle => 'Attribute advance';

  @override
  String get levelUpPrimaryAdvance =>
      'Even level: add 1 to a primary attribute.';

  @override
  String get levelUpSecondaryAdvance =>
      'Odd level: add 1 to a secondary attribute.';

  @override
  String get levelUpAnyAdvance => 'Add 1 to an attribute.';

  @override
  String get levelUpChooseAttribute => 'Spend the advance point to continue.';

  @override
  String get levelUpAdvancePointsTooltip => 'Attribute advance points to spend';

  @override
  String levelUpAdvanceProgress(
    String attribute,
    int value,
    int progress,
    int cost,
    int next,
  ) {
    return '$attribute $value ($progress/$cost points to increase to $next)';
  }

  @override
  String levelUpAdvanceMaxRating(String attribute, int value) {
    return '$attribute $value (cannot be raised further)';
  }

  @override
  String levelUpAdvanceSpent(String attribute) {
    return 'The point goes to $attribute.';
  }

  @override
  String get levelUpNoAdvanceTarget =>
      'No attribute of this level can be raised further.';

  @override
  String get levelUpSpend => 'Spend';

  @override
  String get levelUpUnspend => 'Return';

  @override
  String levelUpAttributeChosen(String attribute, int value) {
    return '$attribute grows to $value.';
  }

  @override
  String get levelUpHealthSubject => 'health for the level';

  @override
  String levelUpRollHealth(String dice) {
    return 'Roll $dice to gain Health.';
  }

  @override
  String levelUpHealthGained(int health) {
    return '+$health Health.';
  }

  @override
  String levelUpHealthTotal(String current, String gain, String total) {
    return 'Full Health: $current + $gain = $total';
  }

  @override
  String levelUpManaTotal(String current, String gain, String total) {
    return 'Full Mana: $current + $gain = $total';
  }

  @override
  String get levelUpHealthNoRoll =>
      'At levels 11-20 Health grows by Constitution only.';

  @override
  String get levelUpManaSubject => 'mana for the level';

  @override
  String levelUpRollMana(String dice) {
    return 'Roll $dice to gain Mana.';
  }

  @override
  String levelUpManaGained(int mana) {
    return '+$mana Mana.';
  }

  @override
  String get levelUpFocusTitle => 'Focus';

  @override
  String get levelUpPrimaryFocus =>
      'Even level: take a focus of a primary attribute.';

  @override
  String get levelUpSecondaryFocus =>
      'Odd level: take a focus of a secondary attribute.';

  @override
  String get levelUpAnyFocus => 'Take a focus of any attribute.';

  @override
  String get levelUpNoFocusTarget => 'No focus of this level is left to take.';

  @override
  String get levelUpPrimaryFocusOrImprove =>
      'Even level: take or improve an existing focus of a primary attribute.';

  @override
  String get levelUpSecondaryFocusOrImprove =>
      'Odd level: take or improve an existing focus of a secondary attribute.';

  @override
  String get levelUpAnyFocusOrImprove => 'Take or improve an existing focus.';

  @override
  String get levelUpUpgradePrimaryFocus =>
      'Upgrade an existing focus of a primary attribute to +3.';

  @override
  String get levelUpUpgradeSecondaryFocus =>
      'Upgrade an existing focus of a secondary attribute to +3.';

  @override
  String get levelUpUpgradeAnyFocus => 'Upgrade an existing focus to +3.';

  @override
  String get levelUpNewFocusTab => 'New Focus';

  @override
  String get levelUpImproveFocusTab => 'Improve Focus';

  @override
  String levelUpFocusTaken(String attribute, String focus) {
    return 'New focus: $attribute ($focus) +2.';
  }

  @override
  String levelUpFocusImproved(String attribute, String focus) {
    return '$attribute ($focus) improves to +3.';
  }

  @override
  String get focusSourceLevel => 'Level up';

  @override
  String get levelUpClassPowers => 'Class powers';

  @override
  String get levelUpChoosePower => 'Choose';

  @override
  String get levelUpChoosePowerOption => 'Make the choice to continue.';

  @override
  String get levelUpNoPowerOptions => 'Nothing is left to choose.';

  @override
  String levelUpPowerOptionChosen(String option) {
    return 'Chosen: $option.';
  }

  @override
  String get levelUpSpecializationPlaceholder =>
      'Specializations are not supported yet, so this power gives nothing for now.';

  @override
  String get weaponGroupKnown => 'You already know this weapon group.';

  @override
  String get levelUpDiceRollingTooltip => 'Wait until the dice stop rolling';

  @override
  String levelUpAdvanceAlreadySpentTooltip(String attribute) {
    return 'The point already goes to $attribute. Return it to spend it elsewhere';
  }

  @override
  String levelUpAdvanceMaxRatingTooltip(String attribute) {
    return '$attribute cannot be raised further';
  }

  @override
  String get levelUpFocusOwnedTooltip => 'You already have this focus';

  @override
  String get levelUpFocusTakenAsLevelFocusTooltip =>
      'Already taken as the focus of the level';

  @override
  String levelUpStillToDo(String items) {
    return 'Still to do: $items.';
  }

  @override
  String get levelUpTodoAdvance => 'spend the advance point';

  @override
  String get levelUpTodoFocus => 'choose a focus';

  @override
  String levelUpTodoPower(String power) {
    return 'choose $power';
  }

  @override
  String levelUpTodoLanguages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'choose $count languages',
      one: 'choose a language',
    );
    return '$_temp0';
  }

  @override
  String get levelUpTodoHealth => 'roll Health';

  @override
  String get levelUpTodoMana => 'roll Mana';

  @override
  String get levelUpConfirm => 'Level up';

  @override
  String get levelUpOnceMore => 'Level up once more';

  @override
  String get levelUpCongratulations => 'Congratulations!';

  @override
  String attributeSourceLevel(int level) {
    return 'Level $level';
  }

  @override
  String get exportCharacter => 'Export character';

  @override
  String get importCharacterButton => 'IMPORT CHARACTER';

  @override
  String get importCharacter => 'Import character';

  @override
  String get characterExported => 'Character saved to a file';

  @override
  String characterExportFailed(String error) {
    return 'Could not save the file: $error';
  }

  @override
  String get characterImportFailed =>
      'This is not a character file or it is damaged';

  @override
  String get gameTable => 'Table';

  @override
  String get joinTable => 'Join a table';

  @override
  String get tablePublishKeyLabel => 'Publish key';

  @override
  String get tableSubscribeKeyLabel => 'Subscribe key';

  @override
  String get tableKeysHint =>
      'Enter the PubNub keys of your group. Presence must be on for the keyset.';

  @override
  String get tablePinLabel => 'PIN';

  @override
  String get tablePinHint => '4 to 12 characters';

  @override
  String get showSecret => 'Show';

  @override
  String get hideSecret => 'Hide';

  @override
  String get tableJoin => 'Join';

  @override
  String get tableLeave => 'Leave the table';

  @override
  String get tablePublishKeyInvalid =>
      'Enter the publish key: it starts with pub-c-.';

  @override
  String get tableSubscribeKeyInvalid =>
      'Enter the subscribe key: it starts with sub-c-.';

  @override
  String get tableSecretKeyRejected =>
      'This is a secret key (sec-c-). Never enter it in the app.';

  @override
  String get tablePinInvalid => 'The PIN is 4 to 12 letters or digits.';

  @override
  String tableJoinFailed(String details) {
    return 'Could not join the table. Check the keys, the connection and that Presence is on. $details';
  }

  @override
  String tableJoined(String pin) {
    return 'You are at table $pin';
  }

  @override
  String get tablePlayers => 'Players';

  @override
  String get tablePlayersUnknown =>
      'PubNub does not show who is at the table. Rolls and the battle map still work. To see the players, turn on Presence for all channels in the settings of the keyset.';

  @override
  String get tableYou => 'you';

  @override
  String get tableGameMaster => 'Game master';

  @override
  String rollHistoryMagicMishap(String spell, String roll) {
    return 'Magic mishap ($spell): $roll';
  }

  @override
  String get magicMishapBacklashRounds => 'Backlash rounds';

  @override
  String get magicMishapTranceMinutes => 'Trance minutes';

  @override
  String get magicMishapWrongTargetDamage => 'Damage to the wrong target';

  @override
  String get magicMishapWrongTargetHealing => 'Healing of the wrong target';

  @override
  String get magicMishap => 'Magic mishap';

  @override
  String get magicMishapBadge => 'MAGIC\nMISHAP';

  @override
  String get magicMishapBadgeTooltip =>
      'Magic mishap: the spell failed with 1 on the dragon die';

  @override
  String magicMishapIntro(String spell, int target) {
    return '$spell failed with 1 on the dragon die. Test Willpower (Self-Discipline) against TN $target: on a success the mage only falls prone.';
  }

  @override
  String magicMishapTestSelfDiscipline(int target) {
    return 'Willpower (Self-Discipline), TN $target';
  }

  @override
  String magicMishapTestPassed(int total, int target) {
    return 'Willpower test passed: $total against TN $target.';
  }

  @override
  String get magicMishapFall =>
      'The mage falls prone: standing up takes a move action, and opponents get +1 to attack rolls against them. Paying the cost of the spell again keeps the mage standing.';

  @override
  String get magicMishapFallButton => 'Fall';

  @override
  String magicMishapAvoidFall(int mana) {
    return 'Pay $mana Mana to stay standing';
  }

  @override
  String magicMishapNotEnoughMana(int mana, int available) {
    return 'Not enough Mana: $available of $mana';
  }

  @override
  String magicMishapTestFailed(int total, int target, int dragon) {
    return 'Willpower test failed: $total against TN $target, dragon die $dragon.';
  }

  @override
  String get magicMishapDone => 'Done';

  @override
  String get magicMishapManaDrain => 'Mana Drain';

  @override
  String get magicMishapManaDrainDescription =>
      'The mage loses twice the cost of the spell in Mana on top of the cost already paid - three times the cost in all.';

  @override
  String get magicMishapManaBurn => 'Mana Burn';

  @override
  String get magicMishapManaBurnDescription =>
      'The mage loses Health equal to twice the cost of the spell.';

  @override
  String get magicMishapBacklash => 'Backlash';

  @override
  String get magicMishapBacklashDescription =>
      'The shock of the mishap leaves the mage unable to cast spells for 1d6 rounds.';

  @override
  String get magicMishapWrongTarget => 'Wrong Target';

  @override
  String get magicMishapWrongTargetDescription =>
      'The spell takes effect, but on an ally instead of an enemy or the other way round, or it does the opposite of what was meant, such as healing instead of harming. The GM decides.';

  @override
  String get magicMishapLostInFade => 'Lost in the Fade';

  @override
  String get magicMishapLostInFadeDescription =>
      'The mage falls into a trance, their spirit lost deep in the Fade for 2d6 minutes. All that time the mage is helpless, and an enemy can kill them with a single blow.';

  @override
  String get magicMishapTorment => 'Torment';

  @override
  String get magicMishapTormentDescription =>
      'As Lost in the Fade, but every two minutes the mage tests Willpower (Faith or Self-Discipline) against TN 13. On a failure a demon possesses them: the mage becomes an abomination under the GM\'s control, and the player makes a new character.';

  @override
  String magicMishapLoseMana(int mana) {
    return 'Lose $mana Mana';
  }

  @override
  String magicMishapLoseHealth(int health) {
    return 'Lose $health Health';
  }

  @override
  String magicMishapPenaltyCapped(int penalty, int amount) {
    return 'Twice the cost is $penalty, but the mage has only $amount.';
  }

  @override
  String magicMishapRounds(int count) {
    return 'Rounds without spells: $count';
  }

  @override
  String magicMishapMinutes(int count) {
    return 'Minutes in the trance: $count';
  }

  @override
  String magicMishapTormentFaith(int target) {
    return 'Willpower (Faith), TN $target';
  }

  @override
  String magicMishapTormentSelfDiscipline(int target) {
    return 'Willpower (Self-Discipline), TN $target';
  }

  @override
  String magicMishapLastTest(int total, int target, String outcome) {
    return 'Last test: $total against TN $target - $outcome';
  }

  @override
  String magicMishapTormentTests(int made, int count) {
    return 'Willpower tests: $made/$count';
  }

  @override
  String get magicMishapPossessed =>
      'A demon possesses the mage: they become an abomination under the GM\'s control.';

  @override
  String magicMishapDamageRolled(int total) {
    return 'Damage: $total';
  }

  @override
  String magicMishapHealingRolled(int total) {
    return 'Healing: $total';
  }

  @override
  String get dmTitle => 'NPCs';

  @override
  String get npcAdd => 'Add NPC';

  @override
  String get npcUnnamed => 'Unnamed';

  @override
  String get npcEmpty => 'No NPCs yet. Add one to fill in its stat block.';

  @override
  String get npcDescription => 'Description';

  @override
  String get npcAbilities => 'Abilities (Focuses)';

  @override
  String get npcAddFocus => 'Add focus';

  @override
  String get npcRemoveFocus => 'Remove focus';

  @override
  String get npcCombatRatings => 'Combat Ratings';

  @override
  String get npcPowers => 'Powers';

  @override
  String get npcFavoredStunts => 'Favored stunts';

  @override
  String get npcFavoredStuntsNote => 'Favored stunts, note';

  @override
  String get npcAddFavoredStunt => 'Add favored stunt';

  @override
  String get npcRemoveFavoredStunt => 'Remove favored stunt';

  @override
  String get npcStuntName => 'Stunt';

  @override
  String get npcStuntCost => 'Cost (SP)';

  @override
  String npcStuntPoints(String cost) {
    return '$cost SP';
  }

  @override
  String get npcStuntTable => 'Table';

  @override
  String get npcStuntScalable => 'More points can be spent';

  @override
  String get npcStuntFavored => 'Favored';

  @override
  String get npcAddCustomStunt => 'Add custom stunt';

  @override
  String get npcRemoveStunt => 'Remove stunt';

  @override
  String get npcPowerName => 'Power';

  @override
  String get npcPowerDescription => 'What it does';

  @override
  String get npcAddPower => 'Add power';

  @override
  String get npcRemovePower => 'Remove power';

  @override
  String get npcTalents => 'Talents';

  @override
  String get npcDelete => 'Delete NPC';

  @override
  String npcDeleteConfirm(String name) {
    return 'Delete $name? It cannot be brought back.';
  }

  @override
  String npcDeleteTokens(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count tokens leave the battle map too.',
      one: 'Its token leaves the battle map too.',
    );
    return '$_temp0';
  }

  @override
  String get npcDeleteAction => 'Delete';

  @override
  String get npcImport => 'Import NPCs';

  @override
  String get npcExport => 'Export';

  @override
  String get npcExportOne => 'Export this NPC';

  @override
  String get npcExportAll => 'Export all NPCs';

  @override
  String get npcExported => 'NPCs saved to a file';

  @override
  String get npcImportFailed => 'This is not an NPC file or it is damaged';

  @override
  String get npcHidesRollDetails => 'Hide roll details';

  @override
  String get npcHidesRollDetailsOn => 'Players see only the total of its rolls';

  @override
  String get npcHidesRollDetailsOff =>
      'Players see the dice and the bonus of its rolls';

  @override
  String get npcRollDetailsHidden => 'Players see only the totals';

  @override
  String get npcSave => 'Save';

  @override
  String get npcEdit => 'Edit';

  @override
  String get npcSheet => 'NPC sheet';

  @override
  String get npcTemplate => 'Template';

  @override
  String get npcCopiesHint =>
      'Each copy on the map has its own Health, Mana, ammunition, effects and turn. New copies start from the template.';

  @override
  String get npcClassNone => 'None';

  @override
  String get npcAuto => 'auto';

  @override
  String get npcOverrideHint =>
      'Leave Defense, Speed and Armor rating empty to work them out from the attributes and the equipment, as for a hero.';

  @override
  String get npcEquipmentHint =>
      'Weapons, armor, shields and items are added on the sheet after Save, in Equipment: from the catalog, or as custom items only this NPC has.';

  @override
  String get npcAddTalent => 'Add talent';

  @override
  String get npcRemoveTalent => 'Remove talent';

  @override
  String get npcAddCatalogSpell => 'Add a spell from the catalog';

  @override
  String get npcRemoveSpell => 'Remove spell';

  @override
  String get npcCustomSpells => 'Custom spells';

  @override
  String get npcAddCustomSpell => 'Add custom spell';

  @override
  String get npcSpellName => 'Spell';

  @override
  String get npcSpellSchool => 'School';

  @override
  String get npcSpellType => 'Type';

  @override
  String get npcSpellEffect => 'Effect';

  @override
  String get npcSpellEffectNone => 'None';

  @override
  String get npcSpellEffectDamage => 'Damage';

  @override
  String get npcSpellEffectHealing => 'Healing';

  @override
  String get npcSpellDice => 'Dice (d6)';

  @override
  String get npcSpellBonus => 'Bonus';

  @override
  String get npcSpellAddsMagic => '+ Magic';

  @override
  String get npcSpellPenetrating => 'Penetrating';

  @override
  String get rollHistoryDetailsGmOnly => 'details only GM sees';

  @override
  String get mainHand => 'Main hand';

  @override
  String get offHand => 'Off hand';

  @override
  String get mainHandShort => 'Main';

  @override
  String get offHandShort => 'Off';

  @override
  String get takeInMainHand => 'Take in the main hand';

  @override
  String get takeInOffHand => 'Take in the off hand';

  @override
  String get freeOffHand => 'Free the off hand';

  @override
  String get offHandNoTalent => 'Needs Dual Weapon Style';

  @override
  String get inventory => 'Inventory';

  @override
  String get inventorySubtitle =>
      'Drag an item onto the hero to equip it, and back to take it off';

  @override
  String get rangedSlot => 'Bow or crossbow';

  @override
  String get emptySlot => 'Empty';

  @override
  String get bothHands => 'Both hands';

  @override
  String get takeInHands => 'Take in the hands';

  @override
  String shieldStats(String bonus) {
    return 'Defence $bonus';
  }

  @override
  String armorRatingStat(int rating) {
    return 'AR $rating';
  }

  @override
  String armorPenaltyStat(int penalty) {
    return 'Penalty $penalty';
  }

  @override
  String get oneLess => 'One less';

  @override
  String get oneMore => 'One more';

  @override
  String get switchWeaponSet => 'Switch the weapon in hands';

  @override
  String get ammunitionMisfit => 'Does not fit the weapon';

  @override
  String get weaponNotMounted => 'Not while mounted';

  @override
  String get weaponOnlyMounted => 'Only while mounted';

  @override
  String get offHandNoMainWeapon =>
      'Take a melee weapon in the main hand first';

  @override
  String get offHandInMainHand => 'This weapon is in the main hand';

  @override
  String get offHandTwoHanded =>
      'A two-handed weapon cannot go in the off hand';

  @override
  String get offHandMainTwoHanded => 'The main hand weapon needs both hands';

  @override
  String offHandNotEnoughStrength(int strength) {
    return 'Needs Strength $strength in the off hand';
  }

  @override
  String get talentLevelNotImplemented =>
      'the app does not apply this rank yet, or only in part';

  @override
  String get talentRequirements => 'Requirements:';

  @override
  String get availableTalents => 'Available';

  @override
  String get unavailableTalents => 'Unavailable';

  @override
  String get requirementOr => 'or';

  @override
  String get noTalentMeetsRequirements =>
      'The character does not meet the requirements of any of these talents. You can continue without one.';

  @override
  String stuntSourceClassPower(String className, int level) {
    return '$className, level $level';
  }

  @override
  String get actionsSubtitle => 'What can be done on a turn';

  @override
  String get majorActions => 'Major actions';

  @override
  String get minorActions => 'Minor actions';

  @override
  String get freeActions => 'Free actions';

  @override
  String get noFreeActions => 'No free actions';

  @override
  String get actionRollTest => 'Roll test';

  @override
  String get backstabTestTooltip =>
      'Roll Dexterity (Stealth) against the target\'s Perception (Seeing). If you win, you can backstab';

  @override
  String rollDamageYourself(String damage) {
    return 'Roll $damage yourself';
  }

  @override
  String get actionBlockDying => 'Health is 0';

  @override
  String get actionBlockNoAmmunition => 'No ammunition';

  @override
  String get actionBlockNotLoaded => 'Not loaded';

  @override
  String get actionBlockAlreadyLoaded => 'Already loaded';

  @override
  String get actionBlockNotEnoughMana => 'Not enough Mana';

  @override
  String get actionBlockWeaponMounted => 'Cannot be used while mounted';

  @override
  String get actionBlockWeaponOnFoot => 'Can be used only while mounted';

  @override
  String get actionBlockWrongWeapons => 'Needs other weapons in hand';

  @override
  String get actionBlockProne => 'Stand up first';

  @override
  String get actionBlockMounted => 'Dismount first';

  @override
  String get singleWeaponStyleWeapons =>
      'One-handed weapon, the other hand free';

  @override
  String get dualWeaponStyleWeapons => 'A weapon in each hand';

  @override
  String get polearmStyleWeapons => 'Polearm or pike';

  @override
  String get actionBlockWeaponNotDrawn => 'Draw it first';

  @override
  String weaponInHands(String name) {
    return 'In hands: $name';
  }

  @override
  String switchToWeapon(String name) {
    return 'Switch to: $name';
  }

  @override
  String actionDistance(int meters) {
    return '$meters yd';
  }

  @override
  String actionPush(int meters) {
    return 'push $meters yd';
  }

  @override
  String actionRange(int shortRange, int longRange) {
    return '$shortRange/$longRange yd';
  }

  @override
  String actionManaCost(int cost) {
    return '$cost Mana';
  }

  @override
  String get actionUsed => 'used this turn';

  @override
  String get performAction => 'Take the action';

  @override
  String get rollInitiative => 'Roll initiative';

  @override
  String get rollInitiativeTooltip => 'Starts the encounter';

  @override
  String get reroll => 'Reroll';

  @override
  String get rerollTooltip => 'You can reroll. The second result stands';

  @override
  String get rerollFailedTooltip =>
      'If the test failed, you can reroll it. The second result stands';

  @override
  String rerollOnlyForFocus(String focus) {
    return 'only for $focus';
  }

  @override
  String get rerollOnlyForGroup => 'only when convincing a group';

  @override
  String get dismissReroll => 'Dismiss reroll';

  @override
  String get dismissOutcome => 'Dismiss outcome';

  @override
  String get dismissMagicMishapBadge => 'Dismiss mishap badge';

  @override
  String get dismissTalentReminder => 'Dismiss reminder';

  @override
  String get talentReminderLore =>
      'If the test succeeded, the Game Master must tell you one more thing about the subject';

  @override
  String get talentReminderContacts =>
      'If you tried to strike up an acquaintance and the test succeeded, the NPC becomes your acquaintance. It does not work on those who already dislike you';

  @override
  String get rollHistoryInitiative => 'Initiative';

  @override
  String get rollHistoryReroll => 'reroll';

  @override
  String rollHistoryRerollTalent(String talent) {
    return 'reroll: $talent';
  }

  @override
  String get endTurn => 'End turn';

  @override
  String get rewindTurn => 'Take the turn back';

  @override
  String get endTurnQuestion =>
      'The major action is not used yet, or somebody still has to answer or roll. What is still awaited comes to nothing. End the turn all the same?';

  @override
  String get endTurnFailed => 'The turn was not ended. Try again';

  @override
  String get initiativeEndFailed => 'The fight was not ended. Try again';

  @override
  String get turnStartUnknown =>
      'This device did not see the start of the turn. The button works again from the next one';

  @override
  String get turnChangeAwaited => 'Wait until the last action is done';

  @override
  String get turnOfNobody => 'Nobody\'s turn';

  @override
  String get rewindTurnFailed => 'The turn was not taken back. Try again';

  @override
  String get rewindTurnTooltip =>
      'Everything goes back to how it was at the start of this turn';

  @override
  String get rewindTurnQuestion =>
      'Take the whole turn back? Health, Mana, ammunition, effects, spells, actions, the battle map and the initiative order go back to the start of the turn, for everyone. What the others did in this turn goes too.';

  @override
  String get endTurnTooltip => 'The next one in the initiative order acts';

  @override
  String get turnAwaitsBeginning => 'Waiting for the fight to begin';

  @override
  String turnOfOther(String name) {
    return 'Turn: $name';
  }

  @override
  String initiativeRound(int round) {
    return 'Round $round';
  }

  @override
  String get initiativeGathering => 'Rolling initiative';

  @override
  String get initiativeYourTurn => 'Your turn';

  @override
  String get initiativeNoRoll => 'no roll';

  @override
  String get initiativeBeginWhenReady => 'Begin the fight when ready';

  @override
  String get initiativeBegin => 'Begin the fight';

  @override
  String get initiativeNext => 'Next turn';

  @override
  String get initiativeBack =>
      'Back to the previous turn (actions and effects are not restored)';

  @override
  String get initiativeEnd => 'End the fight';

  @override
  String get initiativeEndQuestion =>
      'End the fight for everyone? The initiative order is lost, and whatever waits for an answer comes to nothing.';

  @override
  String initiativeRoll(String name, String roll, int total) {
    return '$name: $roll = $total';
  }

  @override
  String initiativeTotal(String name, int total) {
    return '$name: $total';
  }

  @override
  String initiativeCorrected(String name, int total) {
    return '$name: $total (set by the GM)';
  }

  @override
  String get initiativeTie => 'Tie';

  @override
  String get initiativeTieTooltip =>
      'A tie the rules do not settle: drag one of them or keep this order';

  @override
  String initiativeEdit(String name) {
    return 'Change the place: $name';
  }

  @override
  String get initiativeSetTotal => 'Set the total';

  @override
  String get initiativeSettleTie => 'Keep this order';

  @override
  String get initiativeSeize => 'Seize the initiative';

  @override
  String get stuntSeized => 'First';

  @override
  String get stuntSeizeTooltip =>
      'Puts the token first in the initiative order';

  @override
  String get newTurn => 'New turn';

  @override
  String get newTurnTooltip =>
      'Your turn starts: actions are available again, effects until your next turn or the end of the round are over';

  @override
  String get endRound => 'End of round';

  @override
  String get endEncounter => 'End of encounter';

  @override
  String get endEncounterTooltip =>
      'All effects are over, except spells of minutes and hours, and every weapon is loaded again';

  @override
  String get removeEffect => 'Remove the effect';

  @override
  String get effectNextAction => 'until the next action';

  @override
  String get effectRound => 'until the end of the round';

  @override
  String get effectNextTest => 'until the next test';

  @override
  String effectPierceArmor(int count) {
    return 'Pierce Armor: $count SP cheaper';
  }

  @override
  String get stayAwareApplyTooltip =>
      'First pass the Perception test against 11. Apply it when the GM gives you +1 on the next test.';

  @override
  String get effectNextTurn => 'until your next turn';

  @override
  String get effectEncounter => 'until the end of the encounter';

  @override
  String get chooseAttackBonus => '+1 to melee attacks';

  @override
  String get chooseMeleeDefenceBonus => '+1 Defence against melee attacks';

  @override
  String get meleeDefence => 'Defence in melee';

  @override
  String effectDefence(String bonus) {
    return '$bonus Defence';
  }

  @override
  String effectMeleeDefence(String bonus) {
    return '$bonus Defence in melee';
  }

  @override
  String effectRangedDefence(String bonus) {
    return '$bonus Defence against ranged attacks';
  }

  @override
  String effectMeleeAttack(String bonus) {
    return '$bonus to melee attacks';
  }

  @override
  String effectRangedAttack(String bonus) {
    return '$bonus to ranged attacks';
  }

  @override
  String effectSpellcasting(String bonus) {
    return '$bonus to spellcasting';
  }

  @override
  String effectWillpowerTests(String bonus) {
    return '$bonus to Willpower tests';
  }

  @override
  String effectAttack(String bonus) {
    return '$bonus to attacks';
  }

  @override
  String effectTests(String bonus) {
    return '$bonus to tests';
  }

  @override
  String get expertStrikeOff => 'no trade';

  @override
  String get expertStrikeMoreAttack => 'More to the attack, less to damage';

  @override
  String get expertStrikeMoreDamage => 'More to damage, less to the attack';

  @override
  String get expertStrikeShort => 'ES';

  @override
  String expertStrikeValue(String attack, String damage) {
    return 'attack $attack, damage $damage';
  }

  @override
  String effectArmor(String bonus) {
    return '$bonus Armor';
  }

  @override
  String effectStuntPoints(String bonus) {
    return '$bonus stunt points';
  }

  @override
  String get stuntApply => 'Apply';

  @override
  String get stuntInEffect => 'In effect';

  @override
  String effectSpeed(String bonus) {
    return '$bonus Speed';
  }

  @override
  String effectMeleeDamage(String bonus) {
    return '$bonus melee damage';
  }

  @override
  String effectPrimalDamage(String bonus) {
    return '$bonus damage of primal spells';
  }

  @override
  String effectSpellpower(String bonus) {
    return '$bonus spellpower';
  }

  @override
  String effectCastingCost(String bonus) {
    return 'spells cost $bonus Mana';
  }

  @override
  String effectShieldDefence(int value) {
    return 'Defence $value';
  }

  @override
  String get effectUntilRemoved => 'until you end it';

  @override
  String get spellNeedsUpkeep => 'time to pay';

  @override
  String spellRoundsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds left',
      one: '1 round left',
    );
    return '$_temp0';
  }

  @override
  String spellExtend(int mana) {
    return 'Extend: $mana Mana';
  }

  @override
  String get spellOnSelf => 'on yourself';

  @override
  String get spellOnOther => 'on someone else';

  @override
  String effectAttribute(String bonus, String attribute) {
    String _temp0 = intl.Intl.selectLogic(attribute, {
      'COMMUNICATION': 'Communication',
      'CONSTITUTION': 'Constitution',
      'CUNNING': 'Cunning',
      'DEXTERITY': 'Dexterity',
      'MAGIC': 'Magic',
      'PERCEPTION': 'Perception',
      'STRENGTH': 'Strength',
      'WILLPOWER': 'Willpower',
      'other': '$attribute',
    });
    return '$bonus $_temp0';
  }

  @override
  String effectTestsAgainstSpellpower(String bonus) {
    return '$bonus to tests against spellpower';
  }

  @override
  String effectPenetratingMeleeDamage(String bonus) {
    return '$bonus penetrating melee damage';
  }

  @override
  String effectLightningAttack(int cost) {
    return 'Lightning Attack for $cost SP';
  }

  @override
  String get effectNoMajorAction => 'no major action';

  @override
  String get effectNoMoveOrAttack => 'no moving or attacking';

  @override
  String get effectNoActions => 'no actions';

  @override
  String get effectImmuneToDamage => 'takes no damage';

  @override
  String get effectOverruled => 'the same spell is in effect already';

  @override
  String get effectAwaitsUpkeep => 'waits for its upkeep';

  @override
  String zoneEventEntered(String name) {
    return '$name has entered';
  }

  @override
  String zoneEventTurnStarted(String name) {
    return '$name starts the turn inside';
  }

  @override
  String zoneEventMoved(String name) {
    return '$name has moved inside';
  }

  @override
  String zoneEventIgnited(String name) {
    return 'On fire: $name';
  }

  @override
  String zoneEventBumped(String name) {
    return '$name was pushed into an obstacle. You decide the damage';
  }

  @override
  String zoneTestRollFirst(String spell) {
    return 'Roll the test against the spell first: $spell';
  }

  @override
  String get zoneEventDismiss => 'Dismiss';

  @override
  String get zoneAwaitsUpkeep => 'awaits Mana';

  @override
  String zoneRemove(String name) {
    return 'Remove the zone: $name';
  }

  @override
  String get zoneIgnite => 'Set on fire';

  @override
  String get zoneIgniteTooltip =>
      '1d6 penetrating damage to all inside, then each turn until it burns down';

  @override
  String get battleMapClosedBeforeFight =>
      'You cannot stand here before the fight begins';

  @override
  String get zonesTitle => 'Zones';

  @override
  String get spellZonesPanelTitle => 'What happens in the zones';

  @override
  String spellTurnTitle(String name) {
    return 'Start of the turn: $name';
  }

  @override
  String spellTurnTest(int power) {
    return 'Test against spellpower $power';
  }

  @override
  String spellTurnDamage(String dice) {
    return 'Damage $dice';
  }

  @override
  String spellTurnHealing(String dice) {
    return 'Healing $dice';
  }

  @override
  String spellTurnAfterTest(String name) {
    return 'If $name fails the test';
  }

  @override
  String spellTurnWaitingForRoll(String name) {
    return 'Waiting for the roll of $name';
  }

  @override
  String spellEscapeTest(String test) {
    return 'Break free: $test';
  }

  @override
  String get spellEscapeWithoutTest => 'Climb out';

  @override
  String get spellEscapeFreeTooltip =>
      'A test to end the spell on you. A free action, once a turn';

  @override
  String get spellEscapeMinorTooltip =>
      'A test to end the spell on you. A minor action';

  @override
  String get spellEscapeOnlyTooltip =>
      'A test to end the spell on you, once a turn. It takes no action, but if you fail, you lose all the actions of this turn';

  @override
  String get spellEscapeWithoutTestTooltip =>
      'Get out without a test. A minor action';

  @override
  String get spellEscapeOtherTurn => 'Only on your own turn';

  @override
  String get spellEscapeTried => 'You have already tried this turn';

  @override
  String healingRefused(String name) {
    return 'A spell keeps $name from regaining Health';
  }

  @override
  String get healingForbiddenTooltip =>
      'A spell keeps you from regaining Health';

  @override
  String get healthNoteForbidden => 'no change, a spell forbids healing';

  @override
  String effectSetSpeed(int value) {
    return 'Speed $value';
  }

  @override
  String effectSpeedCut(int percent) {
    return '-$percent% Speed';
  }

  @override
  String get effectNoDexterityInDefence => 'no Dexterity in Defence';

  @override
  String get effectNoDexterityInSpeed => 'no Dexterity in Speed';

  @override
  String get effectNoHealing => 'cannot regain Health';

  @override
  String get effectNoStuntPoints => 'no stunt points';

  @override
  String effectAttackAgainst(String bonus) {
    return 'attackers: $bonus to attacks';
  }

  @override
  String effectDamageAgainst(String bonus) {
    return 'attackers: $bonus damage';
  }

  @override
  String effectStuntPointsAgainst(String bonus) {
    return 'attackers: $bonus stunt points on a hit';
  }

  @override
  String get effectNoRun => 'cannot run';

  @override
  String get effectNoMove => 'cannot move';

  @override
  String effectCastBy(String name) {
    return 'from $name';
  }

  @override
  String actionForbiddenBySpell(String spell) {
    return 'Not allowed by a spell: $spell';
  }

  @override
  String battleMapEndEffect(String spell) {
    return 'End the effect: $spell';
  }

  @override
  String get spellTargetTooltip => 'Change who the spell is on';

  @override
  String extraManaTooltip(int mana) {
    return 'Armor and spells in effect add $mana Mana to every spell';
  }

  @override
  String get actionBeforeMajor => 'only before the major action';

  @override
  String actionTargetTooFar(String name, int meters) {
    return '$name is out of reach: $meters yd';
  }

  @override
  String actionTargetTooClose(String name) {
    return '$name is too close';
  }

  @override
  String healingAlly(int health) {
    return 'The ally regains $health Health';
  }

  @override
  String healingDetails(String die, int cunning) {
    return '(dragon die $die + Cunning $cunning)';
  }

  @override
  String majorActionCount(int left) {
    return '$left/1 major';
  }

  @override
  String minorActionCount(int left) {
    return '$left/1 minor';
  }

  @override
  String twoMinorActionCount(int left) {
    return '$left/2 minor';
  }

  @override
  String metersLeftCount(int left, int total) {
    return '$left/$total yd';
  }

  @override
  String get oneMajorAction => '1 Major Action';

  @override
  String get oneMinorAction => '1 Minor\nAction';

  @override
  String get actionCounterTooltip => 'What is left of the turn';

  @override
  String get actionCountOr => 'or';

  @override
  String get combatSourceBase => 'Base value';

  @override
  String get combatSourceStatBlock => 'Stat block';

  @override
  String get combatSourceMounted => 'Mounted (Riding)';

  @override
  String get combatSourceUntrainedArmor => 'No training for the armor';

  @override
  String get combatSourceHalfSpeed => 'Half of Speed';

  @override
  String get combatSourceDoubleSpeed => 'Double Speed';

  @override
  String get combatSourceLost => 'Lost';

  @override
  String get combatSourceSpent => 'Spent';

  @override
  String combatSourceLevel(int level, String attribute, int value) {
    return 'Level $level: $attribute $value';
  }

  @override
  String combatSourceLevelRoll(
    int level,
    String attribute,
    int value,
    int roll,
  ) {
    return 'Level $level: $attribute $value, roll $roll';
  }

  @override
  String get changeCombatValueTitle => 'Change this value?';

  @override
  String changeCombatValueMessage(String source) {
    return 'The new value may not match the rules of the game. The difference is kept in the \"$source\" row, where it can be removed.';
  }

  @override
  String get majorActionUsedNote =>
      'The major action of this turn is already taken';

  @override
  String get minorActionUsedNote =>
      'The minor action of this turn is already taken';

  @override
  String get twoMinorActionsUsedNote =>
      'This turn is already spent on two minor actions';

  @override
  String get actionTooLateNote =>
      'Only before the major action, which is already taken this turn';

  @override
  String get damageNeedsAttack =>
      'Roll the attack first: damage is dealt only on a hit';

  @override
  String get damageAwaitsAnswer =>
      'Waiting for the GM to tell whether the attack hit';

  @override
  String damageAwaitsHero(String name) {
    return 'Waiting for the device of the player ($name) to tell whether the attack hit';
  }

  @override
  String attackAwaitsGm(String name) {
    return 'Attack: waiting for the GM ($name)';
  }

  @override
  String attackAwaitsPlayer(String name) {
    return 'Attack: waiting for the player ($name)';
  }

  @override
  String castAwaitsTests(String spell, String names) {
    return '$spell: waiting for the test ($names)';
  }

  @override
  String get rollHistoryCancelled => 'cancelled';

  @override
  String get rollHistoryRewound => 'taken back';

  @override
  String get damageAttackMissed =>
      'The attack missed: damage is dealt only on a hit';

  @override
  String get damageAlreadyRolled =>
      'The damage of this attack is already rolled: make another attack first';

  @override
  String get effectAlreadyRolled =>
      'The effect of this cast is already rolled: cast the spell again first';

  @override
  String effectAlreadyActive(String duration) {
    return 'Already in effect $duration';
  }

  @override
  String get testsShort => 'Tests';

  @override
  String get effectNeedsCast => 'Cast the spell first';

  @override
  String get effectCastFailed =>
      'The spell was not cast: the last casting roll failed';

  @override
  String get actionStillWorks => 'The button still works if the GM allows it';

  @override
  String get actionTestShort => 'Test';

  @override
  String get performActionShort => 'Take';

  @override
  String get healingShort => 'Healing';

  @override
  String get endRoundTooltip =>
      'The round is over: effects until the end of the round are over too';

  @override
  String get spellExtendTooltip =>
      'Pay the Mana to keep the spell for one more round';

  @override
  String get expertStrikeLimit => 'This is the most that can be traded';

  @override
  String get battleMap => 'Battle map';

  @override
  String get battleMapEnter => 'Join the map';

  @override
  String get battleMapLeave => 'Leave the map';

  @override
  String get battleMapClearTitle => 'Clear the map?';

  @override
  String get battleMapClearQuestion =>
      'All tokens and spell effects will be gone. You cannot bring them back.';

  @override
  String get battleMapClearFight => 'The fight will end too.';

  @override
  String get battleMapClearConfirm => 'Clear';

  @override
  String get battleMapClear => 'Clear the map';

  @override
  String get battleMapEnemies => 'Enemies';

  @override
  String get battleMapAllies => 'Allies of the players';

  @override
  String get battleMapEmptySide => 'Drag a token here';

  @override
  String get battleMapHideList => 'Hide the list of NPCs and characters';

  @override
  String get battleMapShowList => 'Show the list of NPCs and characters';

  @override
  String battleMapTokenHealth(String name, int health, int maxHealth) {
    return '$name - Health $health/$maxHealth';
  }

  @override
  String battleMapAddNpc(String name) {
    return 'Add to the map: $name';
  }

  @override
  String battleMapRemoveToken(String name) {
    return 'Remove from the map: $name';
  }

  @override
  String get battleMapNoNpcs => 'No NPCs yet. Add them on the NPCs screen.';

  @override
  String battleMapDistance(int distance) {
    return '$distance yd';
  }

  @override
  String get moveCostRunGoesOn => 'the run goes on';

  @override
  String get moveCostMoveGoesOn => 'the move goes on';

  @override
  String get moveCostMinor => 'minor action';

  @override
  String get moveCostRunInstead => 'major action instead of the minor';

  @override
  String get moveCostMajor => 'major action';

  @override
  String get moveCostMajorAndMinor => 'major and minor actions';

  @override
  String get moveCostOver => 'over major and minor actions';

  @override
  String rollHistoryMana(String spell) {
    return 'Mana ($spell)';
  }

  @override
  String spellTurnMana(String dice) {
    return 'Mana $dice';
  }

  @override
  String get manaNoteLabel => 'Mana';

  @override
  String get spellNoteShielded => 'spell shield, the spell does not work';

  @override
  String get spellNoteWithoutMana => 'no mana, the spell does not work';

  @override
  String get spellNoteStopped => 'stopped the spell';

  @override
  String spellNoteDispelled(String spell) {
    return '$spell is dispelled';
  }

  @override
  String castAwaitsStop(String spell, String names) {
    return '$spell: waiting whether it is stopped ($names)';
  }

  @override
  String castQuestion(String caster, int cost) {
    return '$caster spends $cost MP';
  }

  @override
  String castQuestionStop(int cost) {
    return 'Stop for $cost MP';
  }

  @override
  String get castQuestionLet => 'Let it be';

  @override
  String dispelOn(String spell, String name, int number) {
    return '$spell on $name, test vs $number';
  }

  @override
  String dispelZone(String spell, int number) {
    return '$spell, the zone, test vs $number';
  }

  @override
  String get dispelSkip => 'Skip';

  @override
  String bloomDismiss(int points) {
    return 'For $points SP';
  }

  @override
  String get bloomDismissTooltip =>
      'Dismiss the spell for stunt points: only for spell stunts, until the end of the turn';

  @override
  String bloomPoints(int points) {
    return '$points SP for spell stunts until the end of the turn';
  }

  @override
  String get bloomStunts => 'Spell stunts';

  @override
  String zoneEventCaught(String names) {
    return 'In the area: $names';
  }

  @override
  String get magicalEffectAdd => 'Add a magical effect';

  @override
  String get magicalEffectName => 'Name';

  @override
  String get magicalEffectResistance => 'Resistance';

  @override
  String get magicalEffectConfirm => 'Add';

  @override
  String get effectNoCasting => 'cannot cast spells';

  @override
  String get spellHealthPanelTitle => 'Spells and Health';

  @override
  String spellDyingTitle(String name) {
    return '$name has fallen to 0 Health';
  }

  @override
  String spellDeathTitle(String name) {
    return '$name dies';
  }

  @override
  String spellDeathBlast(String dice, String names) {
    return 'Explodes for $dice damage: $names';
  }

  @override
  String spellDeathBlastNobody(int meters) {
    return 'Explodes, but there is nobody within $meters yards';
  }

  @override
  String spellDeathMove(int meters, String caster) {
    return 'Goes on to another enemy within $meters yards. $caster picks them';
  }

  @override
  String spellDeathSpirit(String caster, int rounds) {
    return 'A spirit rises and fights for $caster, rounds: $rounds';
  }

  @override
  String spellDeathHealth(String name) {
    return '$name gains Health for the Constitution of the dead';
  }

  @override
  String spellDeathMana(String name) {
    return '$name gains Mana for the Magic of the dead';
  }

  @override
  String spellDeathWard(String spell) {
    return '$spell may still heal them: wait for its roll first';
  }

  @override
  String get spellDeathConfirm => 'Confirm';

  @override
  String get spellDeathDecline => 'Decline';

  @override
  String spellSpiritName(String name) {
    return '$name (spirit)';
  }

  @override
  String spellSparedHit(int damage) {
    return 'An ordinary weapon does not hurt a spirit. Damage of the hit: $damage';
  }

  @override
  String get spellSparedHitCount => 'Count the damage';

  @override
  String spellBlastFrom(String name, String targets) {
    return '$name explodes. Hit: $targets';
  }

  @override
  String spellMoveFrom(String name) {
    return '$name is dead. Whom does the spell go on to?';
  }

  @override
  String get spellMoveNobody => 'There is no enemy near';

  @override
  String spellMoveWaiting(String name) {
    return '$name picks a new target';
  }

  @override
  String get spellReactionDrop => 'Skip';

  @override
  String spellWardFired(String name) {
    return '$name has little Health left';
  }

  @override
  String spellHoldFrom(String name) {
    return '$name was caught by the explosion';
  }

  @override
  String battleMapMarkDead(String name) {
    return '$name is dead';
  }

  @override
  String effectDamage(String bonus) {
    return '$bonus damage';
  }
}
