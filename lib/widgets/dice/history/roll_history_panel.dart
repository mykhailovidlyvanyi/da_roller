//lib/widgets/dice/history/roll_history_panel.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/equipment/equipment_name_translations.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/services/magic_mishap_service.dart';

// What a roll was for, such as "Strength", "Axes (Strength)" or
// "Attack (Battle Axe)", in the language of the app.
String rollSubjectLabel(
  RollRecord record,
  AppLocalizations l10n,
  String languageCode,
) {
  return switch (record.subject) {
    null => l10n.rollHistoryDice(record.diceCount),
    AttributeRollSubject(:final attributeName) => getAttributeName(
      attributeName,
      languageCode,
    ),
    FocusRollSubject(:final attributeName, :final focusId) =>
      '${getCharacterFocusName(focusId, languageCode)} '
          '(${getAttributeName(attributeName, languageCode)})',
    AttackRollSubject(:final weaponCatalogId, :final weaponName) =>
      l10n.rollHistoryAttack(
        getEquipmentName(
          catalogId: weaponCatalogId,
          name: weaponName,
          languageCode: languageCode,
        ),
      ),
    DamageRollSubject(:final weaponCatalogId, :final weaponName) =>
      l10n.rollHistoryDamage(
        getEquipmentName(
          catalogId: weaponCatalogId,
          name: weaponName,
          languageCode: languageCode,
        ),
      ),
    SpellcastingRollSubject(:final spellId, :final spellName) =>
      l10n.rollHistorySpellcasting(
        spellName ?? _spellName(spellId, languageCode),
      ),
    SpellEffectRollSubject(
      :final spellId,
      :final isHealing,
      :final isMana,
      :final spellName,
    ) =>
      isMana
          ? l10n.rollHistoryMana(spellName ?? _spellName(spellId, languageCode))
          : isHealing
          ? l10n.rollHistoryHealing(
              spellName ?? _spellName(spellId, languageCode),
            )
          : l10n.rollHistoryDamage(
              spellName ?? _spellName(spellId, languageCode),
            ),
    InitiativeRollSubject() => l10n.rollHistoryInitiative,
    RestManaRollSubject() => l10n.rollHistoryRestMana,
    MagicMishapRollSubject(:final spellId, :final kind) =>
      l10n.rollHistoryMagicMishap(
        _spellName(spellId, languageCode),
        _magicMishapRollLabel(kind, l10n, languageCode),
      ),
  };
}

// What a roll of a magic mishap is for, such as
// "Self-Discipline (Willpower)" or "Trance minutes".
String _magicMishapRollLabel(
  MagicMishapRollKind kind,
  AppLocalizations l10n,
  String languageCode,
) {
  String willpower(String focusId) =>
      '${getCharacterFocusName(focusId, languageCode)} '
      '(${getAttributeName(MagicMishapService.willpowerAttribute, languageCode)})';

  return switch (kind) {
    MagicMishapRollKind.selfDiscipline ||
    MagicMishapRollKind.tormentSelfDiscipline => willpower(
      MagicMishapService.selfDisciplineFocus,
    ),
    MagicMishapRollKind.tormentFaith => willpower(
      MagicMishapService.faithFocus,
    ),
    MagicMishapRollKind.backlashRounds => l10n.magicMishapBacklashRounds,
    MagicMishapRollKind.tranceMinutes => l10n.magicMishapTranceMinutes,
    MagicMishapRollKind.wrongTargetDamage => l10n.magicMishapWrongTargetDamage,
    MagicMishapRollKind.wrongTargetHealing =>
      l10n.magicMishapWrongTargetHealing,
  };
}

// Same text id as Spell.nameId.
String _spellName(String spellId, String languageCode) =>
    getSpellText('spell.$spellId.name', languageCode);

// Rolls of a character and of other players, as in a chat: the oldest on
// top, the latest at the bottom, scrolled to the latest. Each row reads
// "Name - Subject - die 1, die 2, dragon die, +modifiers = total", and a
// roll with a target number, such as casting a spell, ends with
// "- Success (TN 13)" or "- Failure (TN 13)". A roll that hides its details
// has only the total for the players. Characters of other players
// have their names in another color.
//
// A note of the Health a token lost reads
// "Name - Health: 25 - (8 - 3) = 20".
class RollHistoryPanel extends StatelessWidget {
  // Oldest first, as the history keeps them.
  final List<HistoryEntry> entries;

  // The game master sees the details of the rolls that hide them, and the
  // Defence of every target as a number, as other target numbers.
  final bool isGameMaster;

  const RollHistoryPanel({
    super.key,
    required this.entries,
    this.isGameMaster = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final latestFirst = entries.reversed.toList();

    return Material(
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              l10n.rollHistory.toUpperCase(),
              style: const TextStyle(
                color: AppColors.foreground,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Expanded(
            child: latestFirst.isEmpty
                ? Center(
                    child: Text(
                      l10n.rollHistoryEmpty,
                      style: const TextStyle(color: AppColors.faint),
                    ),
                  )
                // Reversed, so the list starts at the latest roll and new
                // rolls come in at the bottom.
                : ListView.separated(
                    reverse: true,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: latestFirst.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, color: AppColors.divider),
                    itemBuilder: (context, index) =>
                        switch (latestFirst[index]) {
                          final RollRecord record => RollHistoryRow(
                            record: record,
                            isGameMaster: isGameMaster,
                          ),
                          final HealthNote note => HealthNoteRow(
                            name: note.name,
                            isRewound: note.isRewound,
                            label: context.l10n.healthNoteLabel,
                            result: _healthResult(context.l10n, note),
                          ),
                          final ManaNote note => HealthNoteRow(
                            name: note.name,
                            isRewound: note.isRewound,
                            label: context.l10n.manaNoteLabel,
                            result: _manaResult(note),
                          ),
                          final SpellNote note => HealthNoteRow(
                            name: note.name,
                            isRewound: note.isRewound,
                            label: null,
                            result: [
                              TextSpan(text: _spellNoteText(context, note)),
                            ],
                          ),
                          final HealthRefusedNote note => HealthNoteRow(
                            name: note.name,
                            isRewound: note.isRewound,
                            label: context.l10n.healthNoteLabel,
                            result: [
                              TextSpan(
                                text: switch (note.reason) {
                                  HealthRefusalReason.notDying =>
                                    context.l10n.healthNoteNotDying,
                                  HealthRefusalReason.forbidden =>
                                    context.l10n.healthNoteForbidden,
                                },
                              ),
                            ],
                          ),
                        },
                  ),
          ),
        ],
      ),
    );
  }
}

class RollHistoryRow extends StatelessWidget {
  // Index of the dragon die among the dice, as on the dice panel.
  static const int _dragonDieIndex = 2;

  final RollRecord record;
  final bool isGameMaster;

  const RollHistoryRow({
    super.key,
    required this.record,
    this.isGameMaster = false,
  });

  static String _signed(int value) => value < 0 ? '$value' : '+$value';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final subject = rollSubjectLabel(record, l10n, languageCode);
    final targetNumber = record.targetNumber;
    final isSuccess = record.isSuccess;

    const valueStyle = TextStyle(
      color: AppColors.foreground,
      fontWeight: FontWeight.bold,
    );

    final dice = record.diceResults;
    final hasDetails =
        record.sumOnly == null && (isGameMaster || !record.hidesDetails);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(color: AppColors.secondary, fontSize: 13),
          children: [
            TextSpan(
              text: record.characterName,
              style: TextStyle(
                color: record.isRemote
                    ? AppColors.otherPlayer
                    : AppColors.foreground,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (record.hidesDetails && hasDetails) ...[
              const TextSpan(text: ' '),
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Icon(
                  Icons.visibility_off,
                  size: 14,
                  color: AppColors.muted,
                ),
              ),
              TextSpan(
                text: ' ${l10n.rollHistoryDetailsGmOnly}',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            TextSpan(text: ' - $subject'),
            if (record.target case final target?)
              TextSpan(
                text: ' → ${target.name}',
                style: const TextStyle(color: AppColors.foreground),
              ),
            if (record.reroll case final reroll?)
              TextSpan(
                text: switch (reroll.talentId) {
                  final talentId? =>
                    ' (${l10n.rollHistoryRerollTalent(getTalentName('talent.$talentId.name', languageCode))})',
                  null => ' (${l10n.rollHistoryReroll})',
                },
                style: const TextStyle(color: AppColors.diceSum),
              ),
            const TextSpan(text: ' - '),
            if (hasDetails) ...[
              for (var i = 0; i < dice.length; i++) ...[
                TextSpan(
                  text: '${dice[i]}',
                  style: i == _dragonDieIndex
                      ? valueStyle.copyWith(color: AppColors.diceDragon)
                      : valueStyle,
                ),
                const TextSpan(text: ', '),
              ],
              TextSpan(
                text: _signed(record.totalModifier),
                style: valueStyle.copyWith(color: AppColors.diceModifier),
              ),
              const TextSpan(text: ' = '),
            ],
            TextSpan(
              text: '${record.total}',
              style: valueStyle.copyWith(color: AppColors.diceTotal),
            ),
            if (record.isRewound || record.isCancelled)
              TextSpan(
                text: record.isRewound
                    ? ' - ${l10n.rollHistoryRewound}'
                    : ' - ${l10n.rollHistoryCancelled}',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontStyle: FontStyle.italic,
                ),
              )
            else if (isSuccess != null) ...[
              const TextSpan(text: ' - '),
              TextSpan(
                text: isSuccess ? l10n.diceSuccess : l10n.diceFailure,
                style: valueStyle.copyWith(
                  color: isSuccess ? AppColors.success : AppColors.error,
                ),
              ),
              TextSpan(
                text:
                    targetNumber == null ||
                        (record.hidesTargetNumber && !isGameMaster)
                    ? ' (${l10n.defence})'
                    : ' (${l10n.diceTargetNumber(targetNumber)})',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

List<InlineSpan> _healthResult(AppLocalizations l10n, HealthNote note) => [
  TextSpan(
    text: switch (note.healing) {
      final healing? => '${note.before} + $healing = ',
      null => '${note.before} - (${note.damage} - ${note.armor}) = ',
    },
  ),
  TextSpan(
    text: '${note.after}',
    style: const TextStyle(
      color: AppColors.health,
      fontWeight: FontWeight.bold,
    ),
  ),
  if (note.isFull) TextSpan(text: ' (${l10n.healthNoteFull})'),
];

// "12 - 6 = 6": the Mana before, the change and the Mana after it.
List<InlineSpan> _manaResult(ManaNote note) => [
  TextSpan(
    text:
        '${note.before} ${note.change < 0 ? '-' : '+'} '
        '${note.change.abs()} = ',
  ),
  TextSpan(
    text: '${note.after}',
    style: const TextStyle(color: AppColors.mana, fontWeight: FontWeight.bold),
  ),
];

String _spellNoteText(BuildContext context, SpellNote note) {
  final l10n = context.l10n;

  return switch (note.kind) {
    SpellNoteKind.shielded => l10n.spellNoteShielded,
    SpellNoteKind.withoutMana => l10n.spellNoteWithoutMana,
    SpellNoteKind.stopped => l10n.spellNoteStopped,
    SpellNoteKind.dispelled => l10n.spellNoteDispelled(switch (note.spell) {
      final id? when findSpellById(id) != null => _spellName(
        id,
        l10n.localeName,
      ),
      final name => name ?? '',
    }),
  };
}

class HealthNoteRow extends StatelessWidget {
  final String name;
  final bool isRewound;

  // What of theirs has changed. Null when that is not a number of theirs.
  final String? label;

  // What comes after the name.
  final List<InlineSpan> result;

  const HealthNoteRow({
    super.key,
    required this.name,
    required this.isRewound,
    required this.label,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      key: const ValueKey('health-note'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(color: AppColors.secondary, fontSize: 13),
          children: [
            TextSpan(
              text: name,
              style: const TextStyle(
                color: AppColors.foreground,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextSpan(
              text: [
                if (name.isNotEmpty) ' - ',
                if (label case final label?) '$label: ',
              ].join(),
            ),
            ...result,
            if (isRewound)
              TextSpan(
                text: ' - ${l10n.rollHistoryRewound}',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontStyle: FontStyle.italic,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
