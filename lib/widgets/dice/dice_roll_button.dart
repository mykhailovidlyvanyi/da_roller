//lib/widgets/dice/dice_roll_button.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';

// Button that rolls dice and shows only one 🎲 per rolled die.
// What it rolls is told by the tooltip: 'Roll <subject>' (or 'Reroll
// <subject>'), 'Rolling <subject>' while the dice are rolling and
// '<Subject> already rolled' once the roll is done.
// A disabled button shows the dice in grey.
class DiceRollButton extends StatelessWidget {
  final int diceCount;
  final String subject;
  final bool isRolling;
  final bool isReroll;
  // The roll is done and cannot be repeated; the button stays disabled.
  final bool isRolled;
  final VoidCallback? onPressed;

  const DiceRollButton({
    super.key,
    required this.diceCount,
    required this.subject,
    required this.onPressed,
    this.isRolling = false,
    this.isReroll = false,
    this.isRolled = false,
  });

  String tooltipFor(AppLocalizations l10n) {
    if (isRolling) return l10n.diceRollingTooltip(subject);
    if (isRolled) return l10n.diceAlreadyRolledTooltip(_capitalize(subject));

    return isReroll
        ? l10n.diceRerollTooltip(subject)
        : l10n.diceRollTooltip(subject);
  }

  static String _capitalize(String text) {
    if (text.isEmpty) return text;

    return '${text[0].toUpperCase()}${text.substring(1)}';
  }

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isRolling && !isRolled;

    // The tooltip also gives the button its screen reader label.
    return Tooltip(
      message: tooltipFor(context.l10n),
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        child: DiceEmojis(count: diceCount, enabled: enabled),
      ),
    );
  }
}

// A row of 🎲, one per die. Grey and faded when disabled.
class DiceEmojis extends StatelessWidget {
  // Keeps the brightness of each color and drops its saturation.
  static const ColorFilter _greyscale = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  // Material's opacity for disabled content.
  static const double _disabledOpacity = 0.38;

  final int count;
  final bool enabled;

  const DiceEmojis({super.key, required this.count, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    // The tooltip says what is rolled; the dice are decoration.
    final dice = ExcludeSemantics(
      child: Text(
        List.filled(count, '🎲').join(' '),
        style: const TextStyle(fontSize: 18),
      ),
    );

    if (enabled) return dice;

    return Opacity(
      opacity: _disabledOpacity,
      child: ColorFiltered(colorFilter: _greyscale, child: dice),
    );
  }
}
