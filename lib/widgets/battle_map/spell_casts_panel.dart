//lib/widgets/battle_map/spell_casts_panel.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/spell_casts_controller.dart';
import 'package:da_roller/controllers/spell_turn_roller.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/spells/spell_mana.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/spell_turn_panel.dart';
import 'package:da_roller/widgets/character/attributes/allowed_test_rolls.dart';

// The stunt points of one who has dismissed their Spellbloom.
typedef BloomPoints = ({BattleMapToken token, int points});

// What the casts of this turn ask of the characters of the screen: whether they stop
// the spell of somebody else, the tests that take spells off, and the stunt points of
// Spellbloom.
class SpellCastsPanel extends StatelessWidget {
  final SpellCastsController casts;
  final SpellTurnRoller roller;

  final List<CastAsked> questions;
  final List<SpellDispel> dispels;
  final List<BloomPoints> blooms;
  final ValueChanged<BloomPoints> onOpenStunts;

  // False while other dice are still rolling.
  final bool canRoll;

  const SpellCastsPanel({
    super.key,
    required this.casts,
    required this.roller,
    required this.questions,
    required this.dispels,
    required this.blooms,
    required this.onOpenStunts,
    required this.canRoll,
  });

  // Null when they ask nothing now.
  static SpellCastsPanel? of(
    SpellCastsController casts,
    SpellTurnRoller roller, {
    required ValueChanged<BloomPoints> onOpenStunts,
    required bool canRoll,
  }) {
    final questions = casts.questionsFor(roller.rollsFor);
    final dispels = casts.dispelsFor(roller.rollsFor);
    final blooms = [
      for (final token in roller.battleMap.map.tokens)
        if (casts.bloomPointsOf(token.id) case final points?
            when roller.rollsFor(token))
          (token: token, points: points),
    ];
    if (questions.isEmpty && dispels.isEmpty && blooms.isEmpty) return null;

    return SpellCastsPanel(
      casts: casts,
      roller: roller,
      questions: questions,
      dispels: dispels,
      blooms: blooms,
      onOpenStunts: onOpenStunts,
      canRoll: canRoll,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Container(
      key: const ValueKey('spell-casts-panel'),
      width: SpellTurnPanel.width,
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.testRequest),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            for (final ask in questions) _buildQuestion(ask, l10n),
            for (final dispel in dispels) ..._buildDispel(dispel, l10n),
            for (final bloom in blooms) _buildBloom(bloom, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestion(CastAsked ask, AppLocalizations l10n) => Column(
    key: ValueKey('cast-question-${ask.mage.tokenId}'),
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      _title('${_nameOf(manaCleanseId, l10n)} (${ask.mage.name})'),
      _note(l10n.castQuestion(ask.caster.name, ask.cost)),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          OutlinedButton(
            key: ValueKey('stop-cast-${ask.mage.tokenId}'),
            onPressed: canRoll && casts.canPayFor(ask)
                ? () => casts.answer(ask, isStopped: true)
                : null,
            child: Text(l10n.castQuestionStop(ask.cost)),
          ),
          TextButton(
            key: ValueKey('let-cast-${ask.mage.tokenId}'),
            onPressed: () => casts.answer(ask, isStopped: false),
            child: Text(l10n.castQuestionLet),
          ),
        ],
      ),
    ],
  );

  List<Widget> _buildDispel(SpellDispel dispel, AppLocalizations l10n) => [
    _title(_nameOf(dispel.spellId, l10n)),
    for (final items
        in dispel.isShared
            ? [dispel.items]
            : [
                for (final item in dispel.items) [item],
              ])
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          for (final item in items) _note(_textOf(item, l10n)),
          _buildDispelButtons(dispel, items, l10n),
        ],
      ),
  ];

  Widget _buildDispelButtons(
    SpellDispel dispel,
    List<DispelItem> items,
    AppLocalizations l10n,
  ) {
    final caster = roller.battleMap.map.tokenById(dispel.casterId);
    final character = caster == null ? null : roller.characterOf(caster);
    final key = dispel.isShared ? 'all' : items.first.key.castId;

    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        if (character != null)
          for (final (key: rollKey, :label, :roll) in allowedTestRolls(
            const [dispelFocusId],
            character,
            l10n,
          ))
            OutlinedButton(
              key: ValueKey('dispel-$key-$rollKey'),
              onPressed: canRoll
                  ? () => roller.rollDispel(dispel, items, roll, l10n)
                  : null,
              child: Text(label),
            ),
        TextButton(
          key: ValueKey('skip-dispel-$key'),
          onPressed: canRoll ? () => casts.endDispel(dispel, items) : null,
          child: Text(l10n.dispelSkip),
        ),
      ],
    );
  }

  static String _textOf(DispelItem item, AppLocalizations l10n) {
    final spell = item.name ?? _nameOf(item.spellId, l10n);

    return switch (item.targetName) {
      final name? => l10n.dispelOn(spell, name, item.spellpower),
      null => l10n.dispelZone(spell, item.spellpower),
    };
  }

  Widget _buildBloom(BloomPoints bloom, AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      _title(_nameOf('spellbloom', l10n)),
      _note(l10n.bloomPoints(bloom.points)),
      OutlinedButton(
        key: ValueKey('bloom-stunts-${bloom.token.id}'),
        onPressed: () => onOpenStunts(bloom),
        child: Text(l10n.bloomStunts),
      ),
    ],
  );

  static String _nameOf(String spellId, AppLocalizations l10n) =>
      switch (findSpellById(spellId)) {
        final spell? => getSpellName(spell, l10n.localeName),
        null => spellId,
      };

  static Widget _title(String text) => Text(
    text,
    style: const TextStyle(
      color: AppColors.foreground,
      fontWeight: FontWeight.bold,
    ),
  );

  static Widget _note(String text) => Text(
    text,
    style: const TextStyle(color: AppColors.secondary, fontSize: 12),
  );
}
