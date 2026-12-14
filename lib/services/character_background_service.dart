// lib/services/character_background_service.dart

import 'package:da_roller/data/background/backgrounds.dart';
import 'package:da_roller/data/classes.dart';
import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/data/weapon_groups.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/background_resistance.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_background.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_focus.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';
import 'package:da_roller/models/character/home_county.dart';

import 'package:da_roller/services/character_class_service.dart';

// Background rules used during character creation.
//
// Every method is pure: it receives a Character and returns an updated copy.
// Methods returning `Character?` return null when the change is not allowed
// and the character must stay unchanged.
class CharacterBackgroundService {
  CharacterBackgroundService._();

  // Attribute bonus key used for the selected Background attribute benefit.
  static const String attributeBonusKey = 'background';

  // Prefix of keys used for random Background roll bonuses.
  static const String rollBonusKeyPrefix = 'background_roll_';

  static const int maxRollBonuses = 2;

  // Key of the bonus a Background roll gives: its attribute bonus, its
  // Focus source and its language source. Rolls count from 1.
  static String rollBonusKey(int rollNumber) =>
      '$rollBonusKeyPrefix$rollNumber';

  // Number of the Background roll a key belongs to, or null for another
  // key.
  static int? rollNumber(String key) {
    if (!key.startsWith(rollBonusKeyPrefix)) return null;

    return int.tryParse(key.substring(rollBonusKeyPrefix.length));
  }

  // ---------------------------------------------------------------------------
  // Lookup
  // ---------------------------------------------------------------------------

  // Finds a Background using its stable ID.
  static CharacterBackground? findById(String id) {
    if (id.isEmpty) return null;

    for (final background in backgrounds) {
      if (background.id == id) return background;
    }

    return null;
  }

  // Finds a Background that is available for the given race and gender.
  static CharacterBackground? findAvailable(
    String id, {
    required String race,
    required String gender,
  }) {
    final background = findById(id);

    if (background == null ||
        !background.isAvailableForRace(race) ||
        !background.isAvailableForGender(gender)) {
      return null;
    }

    return background;
  }

  // The character's Background, if it is still valid for its race and gender.
  static CharacterBackground? selectedBackground(Character character) {
    return findAvailable(
      character.info.backgroundId,
      race: character.info.race,
      gender: character.info.gender,
    );
  }

  // Resistances the character's Background gives for its race. Empty
  // without a Background.
  static List<BackgroundResistance> resistances(Character character) {
    final background = findById(character.info.backgroundId);

    if (background == null) return const [];

    return background.getBackgroundBonusResistanceForRace(character.info.race);
  }

  static CharacterFocus findFocusById(String id) {
    return focuses.firstWhere(
      (focus) => focus.id == id,
      orElse: () => throw StateError('Unknown Focus ID: $id'),
    );
  }

  // Returns Focus IDs available during character creation.
  static List<String> availableFocusIds({
    required List<String> focusIds,
    required String race,
  }) {
    return focusIds.where((id) {
      return findFocusById(id)
          .isAvailableFor(race: race, isGreyWarden: false, isTranquil: false);
    }).toList();
  }

  static List<String> _availableFocusIdsFor(
    CharacterBackground background,
    String race,
  ) {
    return availableFocusIds(
      focusIds: background.getBackgroundBonusFocusChooseOneForRace(race),
      race: race,
    );
  }

  // Keeps the selected caste only while the Background still offers it.
  static String _validCaste(
    CharacterBackground background,
    String race,
    String casteId,
  ) {
    return background
            .getBackgroundBonusCasteChooseOneForRace(race)
            .contains(casteId)
        ? casteId
        : '';
  }

  static List<String> _languageIdsFor(
    CharacterBackground background,
    String race,
  ) {
    return background
        .getBackgroundBonusLanguageChooseAllForRace(race)
        .map((language) => language.languageId)
        .toList();
  }

  // ---------------------------------------------------------------------------
  // Validation
  // ---------------------------------------------------------------------------

  // Checks whether the selected Background benefits are complete.
  static bool isSelectionComplete(Character character) {
    final background = selectedBackground(character);

    if (background == null) return false;

    final race = character.info.race;
    final info = character.info;

    final availableHomeCounties = background.getAvailableHomeCountiesForRace(
      race,
    );

    final isHomeCountyValid = availableHomeCounties.isEmpty
        ? info.homeCounty == null
        : availableHomeCounties.contains(info.homeCounty);

    final availableAttributes = background
        .getBackgroundBonusAttributeChooseOneForRace(race);

    final isAttributeValid = availableAttributes.isEmpty
        ? info.backgroundBonusAttribute.isEmpty
        : availableAttributes.contains(info.backgroundBonusAttribute);

    final availableFocuses = _availableFocusIdsFor(background, race);

    final isFocusValid = availableFocuses.isEmpty
        ? info.backgroundBonusFocus.isEmpty
        : availableFocuses.contains(info.backgroundBonusFocus);

    final availableCastes = background.getBackgroundBonusCasteChooseOneForRace(
      race,
    );

    final isCasteValid = availableCastes.isEmpty
        ? info.backgroundCaste.isEmpty
        : availableCastes.contains(info.backgroundCaste);

    final availableLanguageIds = _languageIdsFor(background, race).toSet();
    final selectedLanguages = info.backgroundBonusLanguages;

    final isLanguagesValid =
        selectedLanguages.length == availableLanguageIds.length &&
        selectedLanguages.toSet().containsAll(availableLanguageIds);

    return isHomeCountyValid &&
        isAttributeValid &&
        isFocusValid &&
        isCasteValid &&
        isLanguagesValid &&
        character.rollBackgroundBonuses.length == maxRollBonuses;
  }

  // ---------------------------------------------------------------------------
  // Attribute effects
  // ---------------------------------------------------------------------------

  // Removes the Background attribute bonus without affecting other bonuses.
  static List<CharacterAttribute> removeAttributeBonus(
    List<CharacterAttribute> attributes,
  ) {
    return attributes.map((attribute) {
      final bonuses = Map<String, int>.of(attribute.bonuses)
        ..remove(attributeBonusKey);

      return attribute.copyWith(bonuses: bonuses);
    }).toList();
  }

  // Removes Focus assignments granted by a Background.
  static List<CharacterAttribute> removeFocusAssignments(
    List<CharacterAttribute> attributes,
  ) {
    final backgroundIds = backgrounds
        .map((background) => background.id)
        .toSet();

    return attributes.map((attribute) {
      return attribute.copyWith(
        focuses: attribute.focuses.where((focus) {
          return focus.source.type != CharacterFocusSourceType.background ||
              !backgroundIds.contains(focus.source.id);
        }).toList(),
      );
    }).toList();
  }

  // Removes effects granted by Background roll bonuses.
  static List<CharacterAttribute> removeRollBonusEffects(
    List<CharacterAttribute> attributes,
  ) {
    return attributes.map((attribute) {
      final bonuses = Map<String, int>.of(attribute.bonuses)
        ..removeWhere((key, _) => key.startsWith(rollBonusKeyPrefix));

      final focuses = attribute.focuses.where((focus) {
        return focus.source.type != CharacterFocusSourceType.background ||
            !focus.source.id.startsWith(rollBonusKeyPrefix);
      }).toList();

      return attribute.copyWith(bonuses: bonuses, focuses: focuses);
    }).toList();
  }

  // Removes every attribute effect granted by a Background:
  // the attribute bonus, the Focus and the random roll bonuses.
  static List<CharacterAttribute> removeAllEffects(
    List<CharacterAttribute> attributes,
  ) {
    return removeRollBonusEffects(
      removeFocusAssignments(removeAttributeBonus(attributes)),
    );
  }

  // Parses an attribute benefit, e.g. "Constitution +1".
  static ({String attributeName, int bonus})? parseAttributeBonus(
    String benefit,
  ) {
    final match = RegExp(r'^(.+?)\s*([+-]\d+)$').firstMatch(benefit.trim());

    if (match == null) return null;

    final attributeName = match.group(1)?.trim();
    final bonus = int.tryParse(match.group(2) ?? '');

    if (attributeName == null ||
        attributeName.isEmpty ||
        bonus == null ||
        bonus == 0) {
      return null;
    }

    return (attributeName: attributeName.toUpperCase(), bonus: bonus);
  }

  // Applies the selected Background bonus to the corresponding attribute.
  static List<CharacterAttribute> applyAttributeBonus(
    List<CharacterAttribute> attributes,
    String benefit,
  ) {
    final updatedAttributes = removeAttributeBonus(attributes);
    final parsedBonus = parseAttributeBonus(benefit);

    if (parsedBonus == null) return updatedAttributes;

    return updatedAttributes.map((attribute) {
      if (attribute.name.toUpperCase() != parsedBonus.attributeName) {
        return attribute;
      }

      return attribute.copyWith(
        bonuses: {...attribute.bonuses, attributeBonusKey: parsedBonus.bonus},
      );
    }).toList();
  }

  // Adds a Focus to its attribute unless it is already assigned
  // through another source.
  static List<CharacterAttribute> _assignFocus(
    List<CharacterAttribute> attributes, {
    required String focusId,
    required String sourceId,
  }) {
    final alreadyAssigned = attributes.any(
      (attribute) =>
          attribute.focuses.any((assignment) => assignment.focusId == focusId),
    );

    if (alreadyAssigned) return attributes;

    final selectedFocus = findFocusById(focusId);

    return attributes.map((attribute) {
      if (attribute.name.toLowerCase() !=
          selectedFocus.attribute.toLowerCase()) {
        return attribute;
      }

      return attribute.copyWith(
        focuses: [
          ...attribute.focuses,
          CharacterFocusAssignment(
            focusId: selectedFocus.id,
            source: CharacterFocusSource(
              type: CharacterFocusSourceType.background,
              id: sourceId,
            ),
          ),
        ],
      );
    }).toList();
  }

  // Grants the fallback Focus of each roll bonus whose weapon group the
  // class already grants, and removes it again when the class stops granting
  // that group. Without a fallback Focus a roll bonus is left as it is.
  static List<CharacterAttribute> syncRollBonusFallbackFocuses(
    List<CharacterAttribute> attributes,
    List<CharacterRollBackgroundBonus> bonuses, {
    required Set<WeaponGroup> classWeaponGroups,
  }) {
    var updatedAttributes = attributes;

    for (var index = 0; index < bonuses.length; index++) {
      final bonus = bonuses[index];
      final fallbackFocusId = bonus.fallbackFocusId;

      if (fallbackFocusId == null) continue;

      final sourceId = rollBonusKey(index + 1);

      updatedAttributes = classWeaponGroups.contains(bonus.weaponGroup)
          ? _assignFocus(
              updatedAttributes,
              focusId: fallbackFocusId,
              sourceId: sourceId,
            )
          : _removeFocusFromSource(
              updatedAttributes,
              focusId: fallbackFocusId,
              sourceId: sourceId,
            );
    }

    return updatedAttributes;
  }

  // Removes one Focus only if it was granted by the given Background source.
  static List<CharacterAttribute> _removeFocusFromSource(
    List<CharacterAttribute> attributes, {
    required String focusId,
    required String sourceId,
  }) {
    return attributes.map((attribute) {
      final focuses = attribute.focuses.where((focus) {
        return focus.focusId != focusId ||
            focus.source.type != CharacterFocusSourceType.background ||
            focus.source.id != sourceId;
      }).toList();

      if (focuses.length == attribute.focuses.length) return attribute;

      return attribute.copyWith(focuses: focuses);
    }).toList();
  }

  // Applies the selected Background Focus to its corresponding attribute.
  static List<CharacterAttribute> applyFocus(
    List<CharacterAttribute> attributes, {
    required String focusId,
    required String backgroundId,
  }) {
    final updatedAttributes = removeFocusAssignments(attributes);

    if (focusId.isEmpty) return updatedAttributes;

    return _assignFocus(
      updatedAttributes,
      focusId: focusId,
      sourceId: backgroundId,
    );
  }

  // Applies one accepted Background roll bonus.
  static List<CharacterAttribute> applyRollBonus(
    List<CharacterAttribute> attributes,
    CharacterRollBackgroundBonus bonus, {
    required int bonusIndex,
  }) {
    final bonusKey = rollBonusKey(bonusIndex);

    switch (bonus.type) {
      case CharacterRollBackgroundBonusType.attribute:
        return attributes.map((attribute) {
          if (attribute.name.toUpperCase() != bonus.attribute!.toUpperCase()) {
            return attribute;
          }

          return attribute.copyWith(
            bonuses: {...attribute.bonuses, bonusKey: bonus.attributeBonus!},
          );
        }).toList();

      case CharacterRollBackgroundBonusType.focus:
        return _assignFocus(
          attributes,
          focusId: bonus.focusId!,
          sourceId: bonusKey,
        );

      case CharacterRollBackgroundBonusType.language:
        // Language is stored in CharacterRollBackgroundBonus.
        // Language integration is handled by CharacterLanguageService.
        return attributes;

      case CharacterRollBackgroundBonusType.weaponProficiency:
        return attributes;
    }
  }

  // Applies the attribute bonus and Focus of a Background.
  // Previous attribute bonus and Focus are replaced.
  static List<CharacterAttribute> _applyBenefits(
    List<CharacterAttribute> attributes, {
    required String bonusAttribute,
    required String focusId,
    required String backgroundId,
  }) {
    final withoutOldBenefits = removeFocusAssignments(
      removeAttributeBonus(attributes),
    );

    final withBonus = bonusAttribute.isEmpty
        ? withoutOldBenefits
        : applyAttributeBonus(withoutOldBenefits, bonusAttribute);

    return applyFocus(withBonus, focusId: focusId, backgroundId: backgroundId);
  }

  // ---------------------------------------------------------------------------
  // Character updates
  // ---------------------------------------------------------------------------

  // Removes the Background and every benefit it granted.
  // Weapon proficiencies are not recalculated here.
  static Character clearBackground(Character character) {
    return character.copyWith(
      attributes: removeAllEffects(character.attributes),
      rollBackgroundBonuses: [],
      info: character.info.copyWith(
        backgroundId: '',
        clearHomeCounty: true,
        additionalBenefit: '',
        backgroundBonusAttribute: '',
        backgroundBonusFocus: '',
        backgroundCaste: '',
        backgroundBonusLanguages: [],
      ),
    );
  }

  // Resets the Background step and recalculates weapon proficiencies.
  static Character resetStep(Character character) {
    return CharacterClassService.withUpdatedWeaponProficiencies(
      clearBackground(character),
    );
  }

  // Selects a Background. Returns null when it is already selected
  // or not available for the character's race and gender.
  static Character? selectBackground(Character character, String backgroundId) {
    if (backgroundId == character.info.backgroundId) return null;

    final race = character.info.race;

    final background = findAvailable(
      backgroundId,
      race: race,
      gender: character.info.gender,
    );

    if (background == null) return null;

    final availableHomeCounties = background.getAvailableHomeCountiesForRace(
      race,
    );

    final homeCounty = availableHomeCounties.length == 1
        ? availableHomeCounties.first
        : null;

    final availableClasses = CharacterClassService.availableClasses(
      race: race,
      gender: character.info.gender,
      backgroundId: background.id,
    );

    final currentClass = character.info.characterClassId;

    final selectedClass = availableClasses.contains(currentClass)
        ? currentClass
        : '';

    final classSelection = selectedClass == currentClass
        ? character.classSelection
        : CharacterClassSelection();

    final availableAttributes = background
        .getBackgroundBonusAttributeChooseOneForRace(race);

    final bonusAttribute = availableAttributes.isEmpty
        ? ''
        : availableAttributes.first;

    final bonusFocus =
        _availableFocusIdsFor(
          background,
          race,
        ).contains(character.info.backgroundBonusFocus)
        ? character.info.backgroundBonusFocus
        : '';

    final caste = _validCaste(background, race, character.info.backgroundCaste);

    // Benefits of the previous Background and all random roll effects
    // are removed before the new benefits are applied.
    final updatedAttributes = _applyBenefits(
      removeAllEffects(character.attributes),
      bonusAttribute: bonusAttribute,
      focusId: bonusFocus,
      backgroundId: background.id,
    );

    return CharacterClassService.withUpdatedWeaponProficiencies(
      character.copyWith(
        attributes: updatedAttributes,
        rollBackgroundBonuses: [],
        info: character.info.copyWith(
          backgroundId: background.id,
          homeCounty: homeCounty,
          clearHomeCounty: homeCounty == null,
          additionalBenefit: '',
          backgroundBonusAttribute: bonusAttribute,
          backgroundBonusFocus: bonusFocus,
          backgroundCaste: caste,
          characterClassId: selectedClass,
          backgroundBonusLanguages: _languageIdsFor(background, race),
        ),
        classSelection: classSelection,
      ),
    );
  }

  // Updates race or gender and revalidates the Background and Class.
  //
  // If the Background is no longer available, it is removed with all its
  // benefits. Otherwise its benefits are revalidated for the new race.
  // A race change always discards random roll bonuses, because the roll
  // tables depend on both race and Background.
  static Character changeRaceOrGender(
    Character character, {
    String? race,
    String? gender,
  }) {
    final updatedRace = race ?? character.info.race;
    final updatedGender = gender ?? character.info.gender;

    final raceChanged = updatedRace != character.info.race;

    final background = findAvailable(
      character.info.backgroundId,
      race: updatedRace,
      gender: updatedGender,
    );

    if (background == null) {
      final currentClass = character.info.characterClassId;
      final validClass = characterClasses.contains(currentClass)
          ? currentClass
          : '';

      final cleared = clearBackground(character);

      return CharacterClassService.withUpdatedWeaponProficiencies(
        cleared.copyWith(
          info: cleared.info.copyWith(
            race: updatedRace,
            gender: updatedGender,
            characterClassId: validClass,
          ),
          classSelection: validClass.isEmpty
              ? CharacterClassSelection()
              : character.classSelection,
        ),
      );
    }

    final availableHomeCounties = background.getAvailableHomeCountiesForRace(
      updatedRace,
    );

    final currentHomeCounty = character.info.homeCounty;

    final homeCounty = availableHomeCounties.contains(currentHomeCounty)
        ? currentHomeCounty
        : availableHomeCounties.length == 1
        ? availableHomeCounties.first
        : null;

    final availableAttributes = background
        .getBackgroundBonusAttributeChooseOneForRace(updatedRace);

    final selectedAttribute = character.info.backgroundBonusAttribute;

    final bonusAttribute = availableAttributes.contains(selectedAttribute)
        ? selectedAttribute
        : availableAttributes.isEmpty
        ? ''
        : availableAttributes.first;

    final selectedFocus = character.info.backgroundBonusFocus;

    final validFocus =
        _availableFocusIdsFor(background, updatedRace).contains(selectedFocus)
        ? selectedFocus
        : '';

    final selectedClass = character.info.characterClassId;

    final validClass =
        CharacterClassService.availableClasses(
          race: updatedRace,
          gender: updatedGender,
          backgroundId: background.id,
        ).contains(selectedClass)
        ? selectedClass
        : '';

    final attributesWithBenefits = _applyBenefits(
      character.attributes,
      bonusAttribute: bonusAttribute,
      focusId: validFocus,
      backgroundId: background.id,
    );

    final updatedAttributes = raceChanged
        ? removeRollBonusEffects(attributesWithBenefits)
        : attributesWithBenefits;

    return CharacterClassService.withUpdatedWeaponProficiencies(
      character.copyWith(
        attributes: updatedAttributes,
        rollBackgroundBonuses: raceChanged
            ? []
            : character.rollBackgroundBonuses,
        info: character.info.copyWith(
          race: updatedRace,
          gender: updatedGender,
          backgroundId: background.id,
          homeCounty: homeCounty,
          clearHomeCounty: homeCounty == null,
          backgroundBonusAttribute: bonusAttribute,
          backgroundBonusFocus: validFocus,
          backgroundCaste: _validCaste(
            background,
            updatedRace,
            character.info.backgroundCaste,
          ),
          characterClassId: validClass,
          backgroundBonusLanguages: _languageIdsFor(background, updatedRace),
        ),
        classSelection: validClass.isEmpty
            ? CharacterClassSelection()
            : character.classSelection,
      ),
    );
  }

  // Selects a Home County. Returns null when there is no valid Background
  // or the Home County is not available for it.
  static Character? selectHomeCounty(
    Character character,
    HomeCounty? homeCounty,
  ) {
    final background = selectedBackground(character);

    if (background == null) return null;

    final availableHomeCounties = background.getAvailableHomeCountiesForRace(
      character.info.race,
    );

    if (homeCounty != null && !availableHomeCounties.contains(homeCounty)) {
      return null;
    }

    return character.copyWith(
      info: character.info.copyWith(
        homeCounty: homeCounty,
        clearHomeCounty: homeCounty == null,
      ),
    );
  }

  // Selects the Background Focus. An empty ID clears it.
  // Returns null without a Background or for an unavailable Focus.
  static Character? selectFocus(Character character, String focusId) {
    final background = selectedBackground(character);

    if (background == null) return null;

    if (focusId.isNotEmpty &&
        !_availableFocusIdsFor(
          background,
          character.info.race,
        ).contains(focusId)) {
      return null;
    }

    return character.copyWith(
      attributes: applyFocus(
        character.attributes,
        focusId: focusId,
        backgroundId: background.id,
      ),
      info: character.info.copyWith(backgroundBonusFocus: focusId),
    );
  }

  // Selects the Background caste. An empty ID clears it.
  // Returns null without a Background or for an unavailable caste.
  static Character? selectCaste(Character character, String casteId) {
    final background = selectedBackground(character);

    if (background == null) return null;

    if (casteId.isNotEmpty &&
        !background
            .getBackgroundBonusCasteChooseOneForRace(character.info.race)
            .contains(casteId)) {
      return null;
    }

    return character.copyWith(
      info: character.info.copyWith(backgroundCaste: casteId),
    );
  }

  static bool canAddRollBonus(Character character) {
    return character.rollBackgroundBonuses.length < maxRollBonuses &&
        character.info.race.isNotEmpty &&
        character.info.backgroundId.isNotEmpty;
  }

  static bool isDuplicateRollBonus(
    Character character,
    CharacterRollBackgroundBonus bonus,
  ) {
    return character.rollBackgroundBonuses.any(
      (existing) => existing.hasSameBonusAs(bonus),
    );
  }

  // Adds an accepted random Background bonus and applies its effects.
  static Character addRollBonus(
    Character character,
    CharacterRollBackgroundBonus bonus,
  ) {
    final currentBonuses = character.rollBackgroundBonuses;

    return CharacterClassService.withUpdatedWeaponProficiencies(
      character.copyWith(
        attributes: applyRollBonus(
          character.attributes,
          bonus,
          bonusIndex: currentBonuses.length + 1,
        ),
        rollBackgroundBonuses: [...currentBonuses, bonus],
      ),
    );
  }
}
