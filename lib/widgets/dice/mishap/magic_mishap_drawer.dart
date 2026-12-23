//lib/widgets/dice/mishap/magic_mishap_drawer.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/controllers/roll_follow_up_controller.dart';
import 'package:da_roller/data/l10n/action/combat_effect_name.dart';
import 'package:da_roller/widgets/common/rising_drawer.dart';
import 'package:da_roller/widgets/dice/dice_roll_controller.dart';
import 'package:da_roller/widgets/dice/mishap/magic_mishap_panel.dart';

// The panel of the magic mishap being handled, sliding out of the top edge of
// the dice panel. The screen rebuilds it with [followUps] and the mage.
class MagicMishapDrawer extends StatelessWidget {
  final RollFollowUpController followUps;
  final DiceRollController dice;

  // Room beside the panel in a drawer of this width.
  final EdgeInsets Function(double maxWidth) insetsOf;

  const MagicMishapDrawer({
    super.key,
    required this.followUps,
    required this.dice,
    required this.insetsOf,
  });

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final mishap = followUps.mishap;
    final mage = mishap?.owner.read();

    return Align(
      alignment: Alignment.bottomCenter,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final insets = insetsOf(constraints.maxWidth);

          return RisingDrawer(
            left: insets.left,
            right: insets.right,
            child: mishap == null || mage == null
                ? null
                : ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * 0.7,
                    ),
                    child: ListenableBuilder(
                      listenable: dice,
                      builder: (context, _) => MagicMishapPanel(
                        // A new mishap starts from its first step.
                        key: ObjectKey(mishap.castingRoll),
                        mishap: mishap.mishap,
                        attributes: mage.attributes,
                        combat: mage.combat,
                        onRoll: (roll) => followUps.rollMishap(
                          roll,
                          nameOf: (effect) =>
                              getCombatEffectName(effect.kind, languageCode),
                        ),
                        isRolling: dice.isRolling,
                        onSpendMana: followUps.spendMishapMana,
                        onLoseHealth: followUps.loseMishapHealth,
                        onFall: followUps.fallFromMishap,
                        onClose: followUps.closeMishap,
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

// Dims what is under it and takes its taps while a magic mishap is handled. It
// does not stop the keyboard: put what is under it in a BorrowedFocus.
class MagicMishapOverlay extends StatelessWidget {
  const MagicMishapOverlay({
    super.key = const ValueKey('magic-mishap-overlay'),
  });

  @override
  Widget build(BuildContext context) => AbsorbPointer(
    child: ColoredBox(color: AppColors.scrim.withValues(alpha: 0.6)),
  );
}
