//lib/widgets/dice/history/roll_history_panel.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/equipment/equipment_name_translations.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';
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
    null => l10n.rollHistoryDice(record.diceResults.length),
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
      :final spellName,
    ) =>
      isHealing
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
// "- Success (TN 13)" or "- Failure (TN 13)". Characters of other players
// have their names in another color.
//
// A note of the Health a token lost reads
// "Name - Health: 25 - (8 - 3) = 20".
class RollHistoryPanel extends StatelessWidget {
  // Oldest first, as the history keeps them.
  final List<HistoryEntry> entries;
  final VoidCallback onClose;

  // True for the game master, who may know the Defence of every target: it
  // shows as a number, as other target numbers do.
  final bool showsHiddenTargetNumbers;

  const RollHistoryPanel({
    super.key,
    required this.entries,
    required this.onClose,
    this.showsHiddenTargetNumbers = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final latestFirst = entries.reversed.toList();

    return Material(
      color: AppColors.surface,
      elevation: 12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
            child: Row(
              children: [
                Expanded(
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
                IconButton(
                  onPressed: onClose,
                  icon: const Icon(Icons.close, color: AppColors.secondary),
                  tooltip: l10n.closeRollHistory,
                ),
              ],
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
                            showsHiddenTargetNumber: showsHiddenTargetNumbers,
                          ),
                          final HealthNote note => HealthNoteRow(note: note),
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
  final bool showsHiddenTargetNumber;

  const RollHistoryRow({
    super.key,
    required this.record,
    this.showsHiddenTargetNumber = false,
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
            if (record.isGmOnly) ...[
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
                text: ' ${l10n.rollHistoryGmOnly}',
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
            TextSpan(
              text: '${record.total}',
              style: valueStyle.copyWith(color: AppColors.diceTotal),
            ),
            if (targetNumber != null && isSuccess != null) ...[
              const TextSpan(text: ' - '),
              TextSpan(
                text: isSuccess ? l10n.diceSuccess : l10n.diceFailure,
                style: valueStyle.copyWith(
                  color: isSuccess ? AppColors.success : AppColors.error,
                ),
              ),
              TextSpan(
                text: record.hidesTargetNumber && !showsHiddenTargetNumber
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

class HealthNoteRow extends StatelessWidget {
  final HealthNote note;

  const HealthNoteRow({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const valueStyle = TextStyle(
      color: AppColors.foreground,
      fontWeight: FontWeight.bold,
    );

    return Padding(
      key: const ValueKey('health-note'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(color: AppColors.secondary, fontSize: 13),
          children: [
            TextSpan(
              text: note.name,
              style: const TextStyle(
                color: AppColors.foreground,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextSpan(text: ' - ${l10n.healthNoteLabel}: '),
            TextSpan(
              text: '${note.before} - (${note.damage} - ${note.armor}) = ',
            ),
            TextSpan(
              text: '${note.after}',
              style: valueStyle.copyWith(color: AppColors.health),
            ),
          ],
        ),
      ),
    );
  }
}
