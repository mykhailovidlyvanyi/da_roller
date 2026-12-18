//lib/data/l10n/action/combat_effect_name.dart

import 'package:da_roller/data/l10n/action/action_translations.dart';
import 'package:da_roller/data/l10n/stunt/stunt_translations.dart';
import 'package:da_roller/models/actions/combat_effect.dart';

// An effect has the name of the action or the stunt that gives it.
String getCombatEffectName(CombatEffectKind kind, String languageCode) =>
    kind.isStunt
    ? getStuntText('stunt.${kind.actionId}.name', languageCode)
    : getActionName(kind.actionId, languageCode);
