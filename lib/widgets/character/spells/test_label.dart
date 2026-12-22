//lib/widgets/character/spells/test_label.dart

import 'package:collection/collection.dart';

import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';

// "Perception (Hearing / Seeing / Smelling)": the attribute of a test with the
// focuses that can be picked for it, by the attribute of the first focus. The
// [short] name of the attribute, as "Per", fits a table cell.
String testLabel(
  List<String> focusIds,
  String languageCode, {
  bool short = false,
}) {
  final attribute = focuses
      .firstWhereOrNull((focus) => focus.id == focusIds.firstOrNull)
      ?.attribute;
  final focusNames = focusIds
      .map((id) => getCharacterFocusName(id, languageCode))
      .join(' / ');

  if (attribute == null) return focusNames;

  final attributeName = short
      ? getAttributeShortName(attribute, languageCode)
      : getAttributeName(attribute, languageCode);

  return '$attributeName ($focusNames)';
}
