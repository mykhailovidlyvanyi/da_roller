//lib/services/favored_stunts_reader.dart

import 'package:da_roller/data/l10n/stunt/stunt_translations.dart';
import 'package:da_roller/data/stunts/combat_stunts.dart';
import 'package:da_roller/data/stunts/spell_stunts.dart';
import 'package:da_roller/models/dm/npc.dart';

/// Finds stunts in the line NPC files used to keep favoured stunts in, like
/// "Fade Burst (3 SP), Lightning Attack."
class FavoredStuntsReader {
  static final _cost = RegExp(r'\([^)]*\)');
  static final _separator = RegExp(r'[,;\n]');
  static final _conjunction = RegExp(r'(?:^|\s+)(?:and|і|й|та)\s+');
  static final _trailingDots = RegExp(r'[.\s]+$');

  const FavoredStuntsReader._();

  /// The ids of the stunts named in [text], in any language of the app, and
  /// the parts of it that name no known stunt.
  static ({List<String> stuntIds, String rest}) read(
    String text, {
    List<NpcStunt> customStunts = const [],
  }) {
    final idsByName = {
      for (final texts in stuntTranslations.values)
        for (final stunt in [...combatStunts, ...spellStunts])
          if (texts[stunt.nameId] case final name?) _normalized(name): stunt.id,
      for (final stunt in customStunts)
        if (stunt.name.trim().isNotEmpty) _normalized(stunt.name): stunt.id,
    };

    final stuntIds = <String>{};
    final rest = <String>[];

    for (final part in text.split(_separator)) {
      if (_normalized(part).isEmpty) continue;

      final whole = idsByName[_normalized(part)];
      // "Skirmish and Mighty Blow" names two stunts.
      final ids = whole != null
          ? [whole]
          : [
              for (final name in part.split(_conjunction))
                if (_normalized(name).isNotEmpty) idsByName[_normalized(name)],
            ];

      if (ids.isNotEmpty && !ids.contains(null)) {
        stuntIds.addAll(ids.nonNulls);
      } else {
        rest.add(part.trim());
      }
    }

    return (stuntIds: stuntIds.toList(), rest: rest.join(', '));
  }

  static String _normalized(String name) => name
      .replaceAll(_cost, '')
      .replaceAll(_trailingDots, '')
      .trim()
      .toLowerCase();
}
