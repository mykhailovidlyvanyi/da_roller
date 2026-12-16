//lib/widgets/character/weapons/off_hand_block_text.dart

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/services/dual_weapon_service.dart';

/// Why [weapon] cannot go in the off hand.
String offHandBlockText(
  AppLocalizations l10n,
  OffHandBlock block,
  MeleeWeapon weapon,
) => switch (block) {
  OffHandBlock.noTalent => l10n.offHandNoTalent,
  OffHandBlock.noMainWeapon => l10n.offHandNoMainWeapon,
  OffHandBlock.inMainHand => l10n.offHandInMainHand,
  OffHandBlock.twoHanded => l10n.offHandTwoHanded,
  OffHandBlock.mainTwoHanded => l10n.offHandMainTwoHanded,
  OffHandBlock.notEnoughStrength => l10n.offHandNotEnoughStrength(
    DualWeaponService.requiredStrength(weapon) ?? 0,
  ),
};
