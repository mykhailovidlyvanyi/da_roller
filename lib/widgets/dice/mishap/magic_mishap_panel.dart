//lib/widgets/dice/mishap/magic_mishap_panel.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/spells/magic_mishap.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/services/magic_mishap_service.dart';
import 'package:da_roller/widgets/dice/dice_roll_button.dart';

// The panel of a magic mishap, from the Willpower (Self-Discipline) test to
// its outcome:
// - a passed test: the mage falls, or pays the cost of the spell again to
//   stay standing;
// - a failed test: the row of the Magic Mishaps table, with the Mana or
//   Health it takes and the rolls it needs.
// It has no close button: it closes once the mishap is handled.
class MagicMishapPanel extends StatefulWidget {
  final MagicMishap mishap;
  final List<CharacterAttribute> attributes;

  // Read for the Mana and Health the mage has; changed only through
  // onSpendMana and onLoseHealth.
  final CharacterCombat combat;

  // Rolls on the dice panel and returns the result, or null without one.
  final RollDice onRoll;

  // True while the dice roll: the roll buttons wait for them.
  final bool isRolling;

  final ValueChanged<int> onSpendMana;
  final ValueChanged<int> onLoseHealth;

  // The mishap is handled.
  final VoidCallback onClose;

  const MagicMishapPanel({
    super.key,
    required this.mishap,
    required this.attributes,
    required this.combat,
    required this.onRoll,
    required this.isRolling,
    required this.onSpendMana,
    required this.onLoseHealth,
    required this.onClose,
  });

  @override
  State<MagicMishapPanel> createState() => _MagicMishapPanelState();
}

class _MagicMishapPanelState extends State<MagicMishapPanel> {
  // The Willpower (Self-Discipline) test, null until it is rolled.
  DiceRollResult? _willpowerTest;

  // Results of the rolls the table row asks for.
  int? _backlashRounds;
  int? _tranceMinutes;
  DiceRollResult? _tormentTest;
  int _tormentTestsMade = 0;

  // The damage or healing that hit the wrong target, rolled once.
  int? _wrongTargetTotal;

  // True from a tap on a roll button until its result comes back.
  bool _awaitingRoll = false;

  MagicMishap get _mishap => widget.mishap;

  bool get _canRoll => !widget.isRolling && !_awaitingRoll;

  Future<DiceRollResult?> _roll(DiceRoll roll) async {
    if (!_canRoll) return null;

    setState(() => _awaitingRoll = true);

    final result = await widget.onRoll(roll);

    if (mounted) setState(() => _awaitingRoll = false);

    return result;
  }

  Future<void> _rollWillpowerTest() async {
    final l10n = context.l10n;
    final result = await _roll(
      MagicMishapService.selfDisciplineTest(
        mishap: _mishap,
        attributes: widget.attributes,
        attributeLabel: l10n.attribute,
        focusLabel: l10n.focus,
      ),
    );

    if (result == null || !mounted) return;

    setState(() => _willpowerTest = result);
  }

  Future<void> _rollBacklashRounds() async {
    final result = await _roll(MagicMishapService.backlashRoundsRoll(_mishap));

    if (result == null || !mounted) return;

    setState(() => _backlashRounds = result.total);
  }

  Future<void> _rollTranceMinutes() async {
    final result = await _roll(MagicMishapService.tranceMinutesRoll(_mishap));

    if (result == null || !mounted) return;

    setState(() => _tranceMinutes = result.total);
  }

  Future<void> _rollTormentTest({required bool faith}) async {
    final l10n = context.l10n;
    final result = await _roll(
      MagicMishapService.tormentTest(
        mishap: _mishap,
        faith: faith,
        attributes: widget.attributes,
        attributeLabel: l10n.attribute,
        focusLabel: l10n.focus,
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      _tormentTest = result;
      _tormentTestsMade++;
    });
  }

  Future<void> _rollWrongTarget(DiceRoll roll) async {
    final result = await _roll(roll);

    if (result == null || !mounted) return;

    setState(() => _wrongTargetTotal = result.total);
  }

  void _avoidFall() {
    widget.onSpendMana(_mishap.manaCost);
    widget.onClose();
  }

  void _loseMana(int amount) {
    widget.onSpendMana(amount);
    widget.onClose();
  }

  void _loseHealth(int amount) {
    widget.onLoseHealth(amount);
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final spellName = getSpellText(_mishap.spell.nameId, languageCode);

    const borderRadius = BorderRadius.vertical(top: Radius.circular(12));

    final willpowerTest = _willpowerTest;

    return Container(
      key: const ValueKey('magic-mishap-panel'),
      decoration: BoxDecoration(
        color: AppColors.mishapSurface,
        borderRadius: borderRadius,
        border: Border.all(color: AppColors.mishap.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(
            color: AppColors.scrim.withValues(alpha: 0.7),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.magicMishap.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.mishap,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      spellName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.secondary,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: switch (willpowerTest?.isSuccess) {
                    null => _buildWillpowerStep(l10n, spellName),
                    true => _buildFallStep(l10n, willpowerTest!),
                    false => _buildTableStep(l10n, willpowerTest!),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildWillpowerStep(AppLocalizations l10n, String spellName) {
    return [
      _Paragraph(l10n.magicMishapIntro(spellName, _mishap.spell.targetNumber)),
      const SizedBox(height: 12),
      _RollRow(
        buttonKey: const ValueKey('magic-mishap-self-discipline'),
        diceCount: 3,
        isRolling: widget.isRolling,
        label: l10n.magicMishapTestSelfDiscipline(_mishap.spell.targetNumber),
        color: AppColors.mishap,
        onPressed: _canRoll ? _rollWillpowerTest : null,
      ),
    ];
  }

  List<Widget> _buildFallStep(
    AppLocalizations l10n,
    DiceRollResult willpowerTest,
  ) {
    final cost = _mishap.manaCost;
    final available = widget.combat.availableMana;
    final canPay = MagicMishapService.canAvoidFall(_mishap, widget.combat);
    final notEnough = l10n.magicMishapNotEnoughMana(cost, available);
    final avoidFall = _PanelButton(
      key: const ValueKey('magic-mishap-avoid-fall'),
      label: l10n.magicMishapAvoidFall(cost),
      color: AppColors.mana,
      onPressed: canPay ? _avoidFall : null,
    );

    return [
      _Paragraph(
        l10n.magicMishapTestPassed(
          willpowerTest.total,
          _mishap.spell.targetNumber,
        ),
        color: AppColors.success,
      ),
      const SizedBox(height: 8),
      _Paragraph(l10n.magicMishapFall),
      const SizedBox(height: 12),
      _AlignRight(
        child: Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _PanelButton(
              key: const ValueKey('magic-mishap-fall'),
              label: l10n.magicMishapFallButton,
              color: AppColors.secondary,
              onPressed: widget.onClose,
            ),
            if (canPay)
              avoidFall
            else
              Tooltip(message: notEnough, child: avoidFall),
          ],
        ),
      ),
      if (!canPay) ...[
        const SizedBox(height: 8),
        _AlignRight(
          child: Text(
            notEnough,
            key: const ValueKey('magic-mishap-not-enough-mana'),
            textAlign: TextAlign.end,
            style: const TextStyle(color: AppColors.error, fontSize: 12),
          ),
        ),
      ],
    ];
  }

  List<Widget> _buildTableStep(
    AppLocalizations l10n,
    DiceRollResult willpowerTest,
  ) {
    final effect = MagicMishapService.effectOf(willpowerTest);

    final (name, description) = switch (effect) {
      MagicMishapEffect.manaDrain => (
        l10n.magicMishapManaDrain,
        l10n.magicMishapManaDrainDescription,
      ),
      MagicMishapEffect.manaBurn => (
        l10n.magicMishapManaBurn,
        l10n.magicMishapManaBurnDescription,
      ),
      MagicMishapEffect.backlash => (
        l10n.magicMishapBacklash,
        l10n.magicMishapBacklashDescription,
      ),
      MagicMishapEffect.wrongTarget => (
        l10n.magicMishapWrongTarget,
        l10n.magicMishapWrongTargetDescription,
      ),
      MagicMishapEffect.lostInFade => (
        l10n.magicMishapLostInFade,
        l10n.magicMishapLostInFadeDescription,
      ),
      MagicMishapEffect.torment => (
        l10n.magicMishapTorment,
        l10n.magicMishapTormentDescription,
      ),
    };

    return [
      _Paragraph(
        l10n.magicMishapTestFailed(
          willpowerTest.total,
          _mishap.spell.targetNumber,
          effect.dragonDie,
        ),
        color: AppColors.error,
      ),
      const SizedBox(height: 12),
      Text(
        '${effect.dragonDie}. ${name.toUpperCase()}',
        key: ValueKey('magic-mishap-effect-${effect.name}'),
        style: const TextStyle(
          color: AppColors.mishap,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 4),
      _Paragraph(description),
      const SizedBox(height: 12),
      ..._buildEffectActions(l10n, effect),
    ];
  }

  List<Widget> _buildEffectActions(
    AppLocalizations l10n,
    MagicMishapEffect effect,
  ) {
    final done = _AlignRight(
      child: _PanelButton(
        key: const ValueKey('magic-mishap-done'),
        label: l10n.magicMishapDone,
        color: AppColors.secondary,
        onPressed: widget.onClose,
      ),
    );

    switch (effect) {
      case MagicMishapEffect.manaDrain:
        final amount = MagicMishapService.manaDrain(_mishap, widget.combat);

        return [
          ..._cappedNote(l10n, amount),
          if (amount == 0)
            done
          else
            _AlignRight(
              child: _PanelButton(
                key: const ValueKey('magic-mishap-lose-mana'),
                label: l10n.magicMishapLoseMana(amount),
                color: AppColors.mana,
                onPressed: () => _loseMana(amount),
              ),
            ),
        ];

      case MagicMishapEffect.manaBurn:
        final amount = MagicMishapService.manaBurn(_mishap, widget.combat);

        return [
          ..._cappedNote(l10n, amount),
          if (amount == 0)
            done
          else
            _AlignRight(
              child: _PanelButton(
                key: const ValueKey('magic-mishap-lose-health'),
                label: l10n.magicMishapLoseHealth(amount),
                color: AppColors.damageRoll,
                onPressed: () => _loseHealth(amount),
              ),
            ),
        ];

      case MagicMishapEffect.backlash:
        final rounds = _backlashRounds;

        // The rounds are rolled once, and the mishap is done only after.
        if (rounds == null) {
          return [
            _RollRow(
              buttonKey: const ValueKey('magic-mishap-roll-rounds'),
              diceCount: 1,
              isRolling: widget.isRolling,
              label: l10n.magicMishapBacklashRounds,
              color: AppColors.mishap,
              onPressed: _canRoll ? _rollBacklashRounds : null,
            ),
          ];
        }

        return [
          _Paragraph(l10n.magicMishapRounds(rounds), bold: true),
          const SizedBox(height: 12),
          done,
        ];

      case MagicMishapEffect.wrongTarget:
        final roll = MagicMishapService.wrongTargetRoll(
          mishap: _mishap,
          attributes: widget.attributes,
          attributeLabel: l10n.attribute,
          bonusLabel: l10n.spellBonus,
        );
        final isHealing =
            _mishap.spell.rollAt(_mishap.step)?.kind == SpellRollKind.healing;
        final total = _wrongTargetTotal;
        final languageCode = Localizations.localeOf(context).languageCode;

        return [
          // What the spell does, so the GM can pick the wrong target or the
          // opposite effect.
          Container(
            key: const ValueKey('magic-mishap-spell-description'),
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
              color: AppColors.scrim.withValues(alpha: 0.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getSpellText(_mishap.spell.nameId, languageCode),
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                _Paragraph(
                  getSpellText(_mishap.spell.descriptionId, languageCode),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (roll != null) ...[
            // Rolled once: the button gives way to the result.
            if (total == null)
              _RollRow(
                buttonKey: const ValueKey('magic-mishap-roll-effect'),
                diceCount: roll.diceCount,
                isRolling: widget.isRolling,
                label: isHealing
                    ? l10n.magicMishapWrongTargetHealing
                    : l10n.magicMishapWrongTargetDamage,
                color: isHealing ? AppColors.health : AppColors.damageRoll,
                onPressed: _canRoll ? () => _rollWrongTarget(roll) : null,
              )
            else
              _Paragraph(
                isHealing
                    ? l10n.magicMishapHealingRolled(total)
                    : l10n.magicMishapDamageRolled(total),
                key: const ValueKey('magic-mishap-effect-total'),
                color: isHealing ? AppColors.health : AppColors.damageRoll,
                bold: true,
              ),
          ],
          // With a roll the mishap is done only once it is rolled.
          if (roll == null || total != null) ...[
            if (roll != null) const SizedBox(height: 12),
            done,
          ],
        ];

      case MagicMishapEffect.lostInFade:
        final minutes = _tranceMinutes;

        // The minutes are rolled once, and the mishap is done only after.
        if (minutes == null) return [_rollMinutesButton(l10n)];

        return [
          _Paragraph(l10n.magicMishapMinutes(minutes), bold: true),
          const SizedBox(height: 12),
          done,
        ];

      case MagicMishapEffect.torment:
        final minutes = _tranceMinutes;

        // First the minutes of the trance, rolled once.
        if (minutes == null) return [_rollMinutesButton(l10n)];

        final test = _tormentTest;
        final count = MagicMishapService.tormentTestCount(minutes);
        final isPossessed = test?.isSuccess == false;
        final isOver = isPossessed || _tormentTestsMade >= count;
        const target = MagicMishapService.tormentTargetNumber;

        return [
          _Paragraph(l10n.magicMishapMinutes(minutes), bold: true),
          const SizedBox(height: 12),
          if (!isOver) ...[
            Column(
              children: [
                _RollRow(
                  buttonKey: const ValueKey('magic-mishap-torment-faith'),
                  diceCount: 3,
                  isRolling: widget.isRolling,
                  label: l10n.magicMishapTormentFaith(target),
                  color: AppColors.mishap,
                  onPressed: _canRoll
                      ? () => _rollTormentTest(faith: true)
                      : null,
                ),
                const SizedBox(height: 8),
                _RollRow(
                  buttonKey: const ValueKey(
                    'magic-mishap-torment-self-discipline',
                  ),
                  diceCount: 3,
                  isRolling: widget.isRolling,
                  label: l10n.magicMishapTormentSelfDiscipline(target),
                  color: AppColors.mishap,
                  onPressed: _canRoll
                      ? () => _rollTormentTest(faith: false)
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          _Paragraph(
            l10n.magicMishapTormentTests(_tormentTestsMade, count),
            key: const ValueKey('magic-mishap-torment-tests'),
            bold: true,
          ),
          if (test != null) ...[
            const SizedBox(height: 8),
            _Paragraph(
              l10n.magicMishapLastTest(
                test.total,
                target,
                test.isSuccess == true ? l10n.diceSuccess : l10n.diceFailure,
              ),
              color: test.isSuccess == true
                  ? AppColors.success
                  : AppColors.error,
              bold: true,
            ),
          ],
          if (isPossessed) ...[
            const SizedBox(height: 8),
            _Paragraph(
              l10n.magicMishapPossessed,
              key: const ValueKey('magic-mishap-possessed'),
              color: AppColors.error,
              bold: true,
            ),
          ],
          if (isOver) ...[const SizedBox(height: 12), done],
        ];
    }
  }

  Widget _rollMinutesButton(AppLocalizations l10n) {
    return _RollRow(
      buttonKey: const ValueKey('magic-mishap-roll-minutes'),
      diceCount: 2,
      isRolling: widget.isRolling,
      label: l10n.magicMishapTranceMinutes,
      color: AppColors.mishap,
      onPressed: _canRoll ? _rollTranceMinutes : null,
    );
  }

  // Says that less than twice the cost is taken, when the mage has less.
  List<Widget> _cappedNote(AppLocalizations l10n, int amount) {
    if (amount >= _mishap.penalty) return const [];

    return [
      _Paragraph(
        l10n.magicMishapPenaltyCapped(_mishap.penalty, amount),
        color: AppColors.warning,
      ),
      const SizedBox(height: 8),
    ];
  }
}

class _Paragraph extends StatelessWidget {
  final String text;
  final Color color;
  final bool bold;

  const _Paragraph(
    this.text, {
    super.key,
    this.color = AppColors.secondary,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: 13,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}

// An outlined button in the color of what it does. Null onPressed greys
// it out.
class _PanelButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback? onPressed;

  const _PanelButton({
    super.key,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final shown = onPressed == null ? AppColors.disabled : color;

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: shown,
        disabledForegroundColor: AppColors.disabled,
        side: BorderSide(color: shown.withValues(alpha: 0.7)),
        backgroundColor: onPressed == null
            ? null
            : color.withValues(alpha: 0.08),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}

// What a roll is for on the left and, on the right, a button with one 🎲
// per die it rolls.
class _RollRow extends StatelessWidget {
  // Key of the dice button, for tests.
  final Key buttonKey;
  final String label;
  final int diceCount;
  final Color color;
  final bool isRolling;
  final VoidCallback? onPressed;

  const _RollRow({
    required this.buttonKey,
    required this.label,
    required this.diceCount,
    required this.color,
    required this.isRolling,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 12),
        DiceRollButton(
          key: buttonKey,
          diceCount: diceCount,
          subject: label,
          isRolling: isRolling,
          onPressed: onPressed,
        ),
      ],
    );
  }
}

// Puts the buttons of the panel on the right, under the dice buttons.
class _AlignRight extends StatelessWidget {
  final Widget child;

  const _AlignRight({required this.child});

  @override
  Widget build(BuildContext context) {
    return Align(alignment: Alignment.centerRight, child: child);
  }
}
