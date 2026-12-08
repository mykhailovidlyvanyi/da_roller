//lib/widgets/character/attributes/attribute_animation_controller.dart

import 'package:flutter/foundation.dart';

import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/services/character_background_service.dart';
import 'package:da_roller/services/character_level_service.dart';

class AttributeAnimation {
  final int id;
  final bool valueAdded;
  final int? removedValue;
  final Set<String> addedFocusKeys;
  final List<CharacterFocusAssignment> removedFocuses;

  // Focuses improved to +3, shown as added, and focuses whose improvement
  // was taken back, shown as removed.
  final Set<String> improvedFocusKeys;
  final Set<String> unimprovedFocusKeys;

  const AttributeAnimation({
    required this.id,
    this.valueAdded = false,
    this.removedValue,
    this.addedFocusKeys = const {},
    this.removedFocuses = const [],
    this.improvedFocusKeys = const {},
    this.unimprovedFocusKeys = const {},
  });

  bool get hasValueRemoval => removedValue != null;

  bool get hasFocusRemoval =>
      removedFocuses.isNotEmpty || unimprovedFocusKeys.isNotEmpty;

  bool get hasFocusAddition =>
      addedFocusKeys.isNotEmpty || improvedFocusKeys.isNotEmpty;
}

/// Detects attribute changes and notifies AttributeCards when an animation
/// should be played. Visual effects and their timers remain inside AttributeCard.
class AttributeAnimationController extends ChangeNotifier {
  final Map<String, AttributeAnimation> _animations = {};

  int _nextAnimationId = 0;
  int _resetVersion = 0;

  int get resetVersion => _resetVersion;

  AttributeAnimation? animationFor(String attributeName) {
    return _animations[attributeName];
  }

  /// Compares two attribute snapshots and publishes animations for changes.
  void update(
    List<CharacterAttribute> previousAttributes,
    List<CharacterAttribute> updatedAttributes,
  ) {
    final previousByName = {
      for (final attribute in previousAttributes) attribute.name: attribute,
    };

    var hasChanges = false;

    for (final updatedAttribute in updatedAttributes) {
      final previousAttribute = previousByName[updatedAttribute.name];

      if (previousAttribute == null) continue;

      final valueAdded =
          previousAttribute.baseValue == null &&
          updatedAttribute.baseValue != null;

      // Bonuses granted by the Background (its attribute benefit and the
      // attribute bonuses rolled on its table) and by level advances.
      final previousBackgroundBonuses = _gainedBonuses(previousAttribute);
      final updatedBackgroundBonuses = _gainedBonuses(updatedAttribute);

      final hasBackgroundBonusRemoval = previousBackgroundBonuses.keys.any(
        (key) => !updatedBackgroundBonuses.containsKey(key),
      );

      final hasBackgroundBonusIncrease = updatedBackgroundBonuses.entries.any((
        entry,
      ) {
        final previousBonus = previousBackgroundBonuses[entry.key];

        return previousBonus == null || entry.value > previousBonus;
      });

      final addedFocusKeys = _getFocusKeys(updatedAttribute.focuses)
          .difference(_getFocusKeys(previousAttribute.focuses));

      final previousFocusKeys = _getFocusKeys(previousAttribute.focuses);
      final updatedFocusKeys = _getFocusKeys(updatedAttribute.focuses);

      final removedFocusKeys = previousFocusKeys.difference(updatedFocusKeys);

      final removedFocuses = previousAttribute.focuses
          .where((focus) => removedFocusKeys.contains(_getFocusKey(focus)))
          .toList();

      final previousImproved = _getImprovedFocusKeys(previousAttribute.focuses);
      final updatedImproved = _getImprovedFocusKeys(updatedAttribute.focuses);

      final improvedFocusKeys = updatedImproved
          .difference(previousImproved)
          .intersection(previousFocusKeys);
      final unimprovedFocusKeys = previousImproved
          .difference(updatedImproved)
          .intersection(updatedFocusKeys);

      final shouldAnimate =
          valueAdded ||
          hasBackgroundBonusRemoval ||
          hasBackgroundBonusIncrease ||
          addedFocusKeys.isNotEmpty ||
          removedFocuses.isNotEmpty ||
          improvedFocusKeys.isNotEmpty ||
          unimprovedFocusKeys.isNotEmpty;

      if (!shouldAnimate) continue;

      final animation = AttributeAnimation(
        id: ++_nextAnimationId,
        valueAdded: valueAdded || hasBackgroundBonusIncrease,
        removedValue: hasBackgroundBonusRemoval
            ? previousAttribute.value
            : null,
        addedFocusKeys: addedFocusKeys,
        removedFocuses: removedFocuses,
        improvedFocusKeys: improvedFocusKeys,
        unimprovedFocusKeys: unimprovedFocusKeys,
      );

      _animations[updatedAttribute.name] = animation;
      hasChanges = true;
    }

    if (hasChanges) {
      notifyListeners();
    }
  }

  /// Clears active animations, for example when moving forward in the wizard.
  void reset() {
    _animations.clear();
    _resetVersion++;
    notifyListeners();
  }

  Map<String, int> _gainedBonuses(CharacterAttribute attribute) {
    return {
      for (final entry in attribute.bonuses.entries)
        if (entry.key == CharacterBackgroundService.attributeBonusKey ||
            entry.key.startsWith(
              CharacterBackgroundService.rollBonusKeyPrefix,
            ) ||
            CharacterLevelService.advanceLevel(entry.key) != null)
          entry.key: entry.value,
    };
  }

  Set<String> _getFocusKeys(List<CharacterFocusAssignment> focuses) {
    return focuses.map(_getFocusKey).toSet();
  }

  Set<String> _getImprovedFocusKeys(List<CharacterFocusAssignment> focuses) {
    return focuses.where((focus) => focus.isImproved).map(_getFocusKey).toSet();
  }

  String _getFocusKey(CharacterFocusAssignment focus) {
    return 'focus:${focus.focusId}';
  }
}
