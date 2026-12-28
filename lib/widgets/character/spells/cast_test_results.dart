//lib/widgets/character/spells/cast_test_results.dart

import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/table/cast_test.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/spells/spell_casting.dart';
import 'package:material_ui/material_ui.dart';

// Who of the targets of a cast with an area failed their test and who passed it,
// such as who believed a hallucination.
class CastTestResults extends StatelessWidget {
  final Spell spell;
  final List<CastTest> tests;

  // Start of the key, as the results of a spell can be in several places.
  final String keyPrefix;

  // Takes the results away. No button for it when null.
  final VoidCallback? onClose;

  const CastTestResults({
    super.key,
    required this.spell,
    required this.tests,
    this.keyPrefix = 'cast-results',
    this.onClose,
  });

  // The tests of the last cast of [spell], or null while one of the targets has
  // still to roll and for a spell without an area.
  static List<CastTest>? of(Spell spell, SpellCasting casting) {
    if (spell.area == null) return null;

    final tests = casting.secondaryTestsOf(spell);
    return tests.isEmpty ||
            tests.any((test) => test.stage == TargetTestStage.awaited)
        ? null
        : tests;
  }

  String _namesOf(TargetTestStage stage) {
    final names = [
      for (final test in tests)
        if (test.stage == stage) test.target.name,
    ];
    return names.isEmpty ? '0' : names.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            l10n.castTestResults(
              getSpellName(spell, languageCode),
              _namesOf(TargetTestStage.failed),
              _namesOf(TargetTestStage.passed),
            ),
            key: ValueKey('$keyPrefix-${spell.id}'),
            style: const TextStyle(color: AppColors.secondary, fontSize: 13),
          ),
        ),
        if (onClose case final onClose?)
          IconButton(
            key: ValueKey('$keyPrefix-close-${spell.id}'),
            onPressed: onClose,
            tooltip: l10n.close,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close, size: 16, color: AppColors.muted),
          ),
      ],
    );
  }
}
