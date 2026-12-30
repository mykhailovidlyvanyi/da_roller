// lib/widgets/character/character_sheet.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/l10n/action/combat_effect_name.dart';
import 'package:da_roller/data/l10n/class_power/class_power_translations.dart';
import 'package:da_roller/data/l10n/equipment/equipment_name_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/miscellaneous_item.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/dice/roll_effect.dart';
import 'package:da_roller/services/active_spell_service.dart';

import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/equipment_slot.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';

import 'package:da_roller/models/actions/turn_attacks.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/services/combat_effect_service.dart';
import 'package:da_roller/services/dual_weapon_service.dart';
import 'package:da_roller/controllers/spell_casts_controller.dart';
import 'package:da_roller/widgets/battle_map/spell_turn_panel.dart';
import 'package:da_roller/widgets/character/actions_section/action_target.dart';
import 'package:da_roller/widgets/character/actions_section/actions_section.dart';
import 'package:da_roller/widgets/character/spells/spell_casting.dart';
import 'package:da_roller/widgets/character/spells/spells_section.dart';
import 'package:da_roller/widgets/character/attributes/attributes_section.dart';
import 'package:da_roller/widgets/character/attributes/compact_attributes_panel.dart';
import 'package:da_roller/widgets/character/character_info/biography_section.dart';
import 'package:da_roller/widgets/character/character_info/character_info_section.dart';
import 'package:da_roller/widgets/character/combat/combat_section.dart';
import 'package:da_roller/widgets/character/weapons/melee_weapons_section.dart';
import 'package:da_roller/widgets/character/weapons/weapon_in_hands_switch.dart';
import 'package:da_roller/widgets/character/weapons/ranged_weapons_and_ammunition_section.dart';
import 'package:da_roller/widgets/character/common/collapsible_section.dart';
import 'package:da_roller/widgets/character/inventory/inventory_section.dart';
import 'package:da_roller/widgets/character/inventory_board/inventory_board.dart';
import 'package:da_roller/widgets/character/notes_section/notes_section.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/battle_map/area_pick_request.dart';

import 'package:da_roller/widgets/character/weapon_proficiencies_section/weapon_proficiencies_section.dart';

import 'package:da_roller/models/character/character_mana.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/widgets/character/money/money_section.dart';

import 'package:da_roller/models/character/character_health.dart';
import 'package:da_roller/models/character/character_info.dart';

import 'package:da_roller/models/character/character_language.dart';
import 'package:da_roller/widgets/character/languages_section/languages_section.dart';

import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/services/own_bonus_service.dart';
import 'package:da_roller/services/target_test_service.dart';
import 'package:da_roller/widgets/character/talents_section/talent_focuses.dart';
import 'package:da_roller/widgets/character/talents_section/talents_section.dart';

import 'package:da_roller/models/character/background_resistance.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/class_power.dart';
import 'package:da_roller/widgets/character/class_powers_section/class_powers_section.dart';
import 'package:da_roller/widgets/character/resistances_section/resistances_section.dart';

class CharacterSheet extends StatelessWidget {
  final ValueChanged<DiceRoll> onRoll;

  // How the character casts spells.
  final SpellCasting casting;

  // Opens the grimoire on a spell, or on the first one for null.
  final ValueChanged<String?> onOpenGrimoire;

  final CharacterInventory inventory;
  final CharacterEquipment equipment;

  final ValueChanged<MeleeWeapon> onAddMeleeWeapon;
  final ValueChanged<MeleeWeapon> onUpdateMeleeWeapon;
  final ValueChanged<String> onRemoveMeleeWeapon;

  final ValueChanged<RangedWeapon> onAddRangedWeapon;
  final ValueChanged<RangedWeapon> onUpdateRangedWeapon;
  final ValueChanged<String> onRemoveRangedWeapon;

  final ValueChanged<MiscellaneousItem> onAddMiscellaneousItem;
  final ValueChanged<MiscellaneousItem> onUpdateMiscellaneousItem;
  final ValueChanged<String> onRemoveMiscellaneousItem;

  final ValueChanged<AmmunitionStorage> onAmmunitionStorageChanged;

  final ValueChanged<String?> onEquipMeleeWeapon;
  final ValueChanged<String?> onEquipOffHandWeapon;

  // Why a melee weapon cannot go in the off hand. Null without Dual Weapon
  // Style, when there is no off hand to choose.
  final OffHandBlock? Function(MeleeWeapon weapon)? offHandBlockOf;
  final ValueChanged<String?> onEquipBow;
  final ValueChanged<String?> onEquipThrownWeapon;

  // The ranged weapon the character attacks with now: the drawn bow, the thrown
  // weapon of the main hand or the Arcane Lance.
  final RangedWeapon? rangedWeaponInHands;

  // Whether the bow is drawn, so the weapons of both hands and the shield are
  // put away.
  final bool isBowInHands;
  final ValueChanged<bool>? onBowInHandsChanged;

  // The character whose equipment the inventory shows, and what changes a
  // slot of it. Only a hero has that block.
  final Character character;
  final void Function(EquipmentSlot slot, Object? item) onSlotChanged;

  // Adds pieces to the equipped ammunition, or takes them away.
  final ValueChanged<int> onAmmunitionChanged;
  final ValueChanged<String?> onEquipAmmunition;
  final ValueChanged<String?> onEquipArmor;
  final ValueChanged<String?> onEquipShield;

  final ValueChanged<Armor> onAddArmor;
  final ValueChanged<Shield> onAddShield;
  final ValueChanged<Armor> onUpdateArmor;
  final ValueChanged<Shield> onUpdateShield;
  final ValueChanged<String> onRemoveArmor;
  final ValueChanged<String> onRemoveShield;

  final CharacterMoney money;
  final ValueChanged<CharacterMoney> onMoneyChanged;

  final ValueChanged<DiceRoll> onRangedAttack;

  final CharacterInfo info;
  final ValueChanged<CharacterInfo> onInfoChanged;

  // Null while the character has no level.
  final int? level;

  // Opens the level up screen. Null at the highest level.
  final VoidCallback? onLevelUp;
  final bool isInFight;

  final List<CharacterAttribute> attributes;
  final ValueChanged<List<CharacterAttribute>> onAttributesChanged;

  final CharacterCombat combat;
  final ValueChanged<CharacterCombat> onCombatChanged;

  // See CharacterController.endSpell.
  final VoidCallback? Function(TokenEffect effect)? endSpell;

  // The tries to break free of a spell, see spellEscapeButtons.
  final List<SpellEscapeButton> Function(TokenEffect effect)? escapesOf;
  final SpellCaster? caster;

  // Rolls one hour of rest for Mana on the dice panel.
  final VoidCallback? onRestManaHour;

  final List<WeaponGroup> weaponProficiencies;

  final List<CharacterTalent> talents;

  // Gets the character with the focuses chosen for a talent.
  final ValueChanged<Character>? onTalentFocusesChanged;

  final List<CharacterLanguage> languages;

  // Class powers gained up to the level that no other block shows, see
  // ClassLevelPowerService.sheetPowers.
  final List<ClassPower> classPowers;

  // Holds the stunt types chosen for stunt type powers.
  final CharacterClassSelection? classSelection;

  // Resistances from the Background. The block is hidden without them.
  final List<BackgroundResistance> resistances;

  // The resistance that counts for the next test, by its id, or null.
  final String? activeResistanceId;
  final ValueChanged<String?>? onActiveResistanceChanged;

  // What that resistance adds to the test.
  final RollEffect? resistanceEffect;

  // Whether the character can attack with the Arcane Lance: a Mage holding
  // a mage weapon.
  final bool hasArcaneLance;

  /// The Fist, or the Gauntlet while plate armour is worn.
  final MeleeWeapon unarmedWeapon;

  /// Strain of the equipped armour: extra Mana for each spell.
  final int armorStrain;

  /// The parts of max Health and max Mana, or null when they are not known.
  final CharacterHealth? health;
  final CharacterMana? mana;

  /// Defence bonus of the equipped shield, with talents applied.
  final int shieldBonus;

  /// Whether a shield is equipped.
  final bool hasShield;

  /// Armor Rating of the equipped armour.
  final int armorRating;

  /// Armor Rating against penetrating damage.
  final int penetratingArmorRating;

  /// Armour penalty to Speed.
  final int armorPenalty;

  /// Armour penalty to Dexterity for a character not trained for the
  /// armour: lowers Dexterity tests, attacks and Defence.
  final int dexterityPenalty;

  /// Spells in the character's grimoire. The spells block is hidden
  /// without them.
  final List<Spell> spells;

  /// Everything the character can do on its turn, for the actions block. Only
  /// a hero has the block.
  final List<GameAction> actions;

  /// Effects of actions that still last.
  final List<ActiveEffect> activeEffects;

  /// Spells the character cast that still last.
  final List<SpellInEffect> spellsInEffect;

  /// Takes an action from the actions block.
  final PerformAction? onPerformAction;

  // What the effects add to a roll made from the sheet.
  final List<RollEffect> Function(DiceRoll roll)? effectsOn;

  /// Rolls the damage of an attack, what became of the attacks of this turn
  /// and the buttons that follow the turn, see ActionsSection.
  final void Function(GameAction action, DiceRoll roll)? onRollDamage;
  final TurnAttacks? attacks;
  final IsTargetHere? isTargetHere;

  // What the tests against the hero ask them to roll, lit in the folded
  // attributes column.
  final TestHighlight testHighlight;
  final Widget turnControls;
  final int turnNumber;

  /// The trade of Expert Strike, for melee attacks of the actions block, or
  /// of the weapon table of an NPC. Null without the power.
  final int? expertStrike;
  final ValueChanged<int>? onExpertStrikeChanged;

  const CharacterSheet({
    super.key,
    required this.onRoll,
    required this.casting,
    required this.onOpenGrimoire,
    required this.inventory,
    required this.equipment,
    required this.onAddMeleeWeapon,
    required this.onUpdateMeleeWeapon,
    required this.onRemoveMeleeWeapon,
    required this.onAmmunitionStorageChanged,
    required this.onAddRangedWeapon,
    required this.onUpdateRangedWeapon,
    required this.onRemoveRangedWeapon,
    required this.onAddMiscellaneousItem,
    required this.onUpdateMiscellaneousItem,
    required this.onRemoveMiscellaneousItem,
    required this.onEquipMeleeWeapon,
    required this.onEquipOffHandWeapon,
    this.offHandBlockOf,
    required this.onEquipBow,
    required this.onEquipThrownWeapon,
    this.rangedWeaponInHands,
    this.isBowInHands = false,
    this.onBowInHandsChanged,
    required this.character,
    required this.onSlotChanged,
    required this.onAmmunitionChanged,
    required this.onEquipAmmunition,
    required this.onEquipArmor,
    required this.onEquipShield,
    required this.onAddArmor,
    required this.onAddShield,
    required this.onUpdateArmor,
    required this.onUpdateShield,
    required this.onRemoveArmor,
    required this.onRemoveShield,
    required this.money,
    required this.onMoneyChanged,
    required this.onRangedAttack,
    required this.info,
    required this.onInfoChanged,
    this.level,
    this.onLevelUp,
    this.isInFight = false,
    required this.attributes,
    required this.onAttributesChanged,
    required this.combat,
    required this.onCombatChanged,
    this.endSpell,
    this.escapesOf,
    this.caster,
    this.onRestManaHour,
    required this.weaponProficiencies,
    required this.talents,
    this.onTalentFocusesChanged,
    required this.languages,
    this.classPowers = const [],
    this.classSelection,
    this.resistances = const [],
    this.activeResistanceId,
    this.onActiveResistanceChanged,
    this.resistanceEffect,
    required this.hasArcaneLance,
    required this.unarmedWeapon,
    this.armorStrain = 0,
    this.health,
    this.mana,
    this.shieldBonus = 0,
    this.hasShield = false,
    this.armorRating = 0,
    this.penetratingArmorRating = 0,
    this.armorPenalty = 0,
    this.dexterityPenalty = 0,
    this.spells = const [],
    this.actions = const [],
    this.activeEffects = const [],
    this.spellsInEffect = const [],
    this.onPerformAction,
    this.effectsOn,
    this.onRollDamage,
    this.attacks,
    this.isTargetHere,
    this.testHighlight = TestHighlight.none,
    this.turnControls = const SizedBox.shrink(),
    this.turnNumber = 0,
    this.expertStrike,
    this.onExpertStrikeChanged,
    this.attributesFolded = false,
    this.onAttributesFoldedChanged,
    this.header,
    this.abilitiesExtra,
    this.defenceOverride,
    this.speedOverride,
  });

  // Replaces the header and the hero block, and hides what only a hero of
  // a player has: languages, resistances, class powers and money. A game
  // master's NPC uses it for its own header.
  final Widget? header;

  // Shown at the top of the abilities and talents block, such as the
  // powers of an NPC.
  final Widget? abilitiesExtra;

  // Defence and Speed set by hand, see CombatSection.
  final int? defenceOverride;
  final int? speedOverride;

  bool get _isHero => header == null;

  // Whether the attributes column is folded into the narrow panel.
  final bool attributesFolded;

  // Folds or unfolds the attributes column. Null hides the fold arrows.
  final ValueChanged<bool>? onAttributesFoldedChanged;

  static const int _attributesFlex = 1;
  static const int _contentFlex = 4;
  static const double _columnGap = 16;

  // Width of the attributes column in a sheet of the given width, including
  // the gap after it. Overlays use it to keep the attributes visible.
  static double attributesColumnWidth(
    double sheetWidth, {
    bool attributesFolded = false,
  }) {
    if (attributesFolded) return CompactAttributesPanel.width + _columnGap;

    return (sheetWidth - _columnGap) *
            _attributesFlex /
            (_attributesFlex + _contentFlex) +
        _columnGap;
  }

  // Padding of the scrolling content column, sections excluded.
  static const EdgeInsets _contentPadding = EdgeInsets.fromLTRB(8, 24, 20, 180);

  // Left and right edges of the sections (spells, inventory and so on) in a
  // sheet of the given width, as insets from the sides of the sheet.
  // Panels over the sheet use them to line up with the sections.
  static EdgeInsets sectionInsets(
    double sheetWidth, {
    bool attributesFolded = false,
  }) {
    final left = attributesColumnWidth(
      sheetWidth,
      attributesFolded: attributesFolded,
    );

    return EdgeInsets.only(
      left: left + _contentPadding.left,
      right: _contentPadding.right,
    );
  }

  // A dying character makes no tests of their own, but still those that others
  // ask them for, such as that of a spell cast on them.
  static bool canRollAttributes(
    CharacterCombat combat,
    TestHighlight testHighlight,
  ) => !combat.isDying || !testHighlight.isEmpty;

  // What the turned on resistance and the effects of actions add to every
  // test, as the attribute panels show it.
  //
  // TODO: Show on the attributes and focuses all that the roll of an asked test
  // adds. The roll is right, only the number on the button is not: this list takes
  // modifiers.tests alone, while modifiers.testsAgainstSpellpower is added in
  // GameScreen only when the dice are rolled, as only a test against somebody's
  // spellpower gets it. So it has to be shown just on what the asked test lights,
  // see TestHighlight, and only when that test is against spellpower. NpcTestsPanel
  // has the same problem.
  // For example, a hero under Anti-Magic Ward has +5 against spellpower, but the lit
  // focus shows its value without the 5.
  // To see it: put a hero and an NPC mage on the battle map, cast Anti-Magic Ward on
  // the hero, then cast Daze on them as the NPC. The sheet of the hero lights the
  // focus to roll, and the number beside it has no +5. Roll it: the total has it.
  static List<RollEffect> testEffects({
    required RollEffect? resistanceEffect,
    required List<ActiveEffect> activeEffects,
    required List<SpellInEffect> spellsInEffect,
    required String languageCode,
  }) => [
    ?resistanceEffect,
    for (final active in activeEffects)
      if (active.modifiers.tests != 0 &&
          // It does not stack with other bonuses.
          (active.effect.kind != CombatEffectKind.stayAware ||
              (resistanceEffect?.bonus ?? 0) <= 0))
        (
          name: getCombatEffectName(active.effect.kind, languageCode),
          bonus: active.modifiers.tests,
          extraDice: 0,
          isPenetrating: false,
        ),
    for (final (:spell, :modifiers, active: _, hasChoiceOfTarget: _, onToken: _)
        in spellsInEffect)
      if (modifiers.tests != 0)
        (
          name: getSpellName(spell, languageCode),
          bonus: modifiers.tests,
          extraDice: 0,
          isPenetrating: false,
        ),
  ];

  static const String _armorPenaltyBonusKey = 'armor_penalty';

  // Attributes as rolls and attacks use them: Dexterity less the armour
  // penalty. The attributes column shows and edits the stored values.
  static List<CharacterAttribute> rollAttributes(
    List<CharacterAttribute> attributes, {
    required int dexterityPenalty,
  }) {
    if (dexterityPenalty == 0) return attributes;

    return [
      for (final attribute in attributes)
        attribute.name == 'DEXTERITY'
            ? attribute.copyWith(
                bonuses: {
                  ...attribute.bonuses,
                  _armorPenaltyBonusKey: -dexterityPenalty,
                },
              )
            : attribute,
    ];
  }

  // The equipment block of an NPC, and the table in the inventory of a hero,
  // which shows the equipped items on the hero instead.
  InventorySection _inventorySection({
    bool hidesEquipped = false,
    bool fillsHeight = false,
    Widget Function(Object item, Widget row)? wrapRow,
    String Function(Object item)? statsOf,
  }) {
    return InventorySection(
      hidesEquipped: hidesEquipped,
      fillsHeight: fillsHeight,
      wrapRow: wrapRow,
      statsOf: statsOf,
      showMageWeapon: info.isMage,
      showArmorStrain: info.isMage,
      money: money,
      onMoneyChanged: onMoneyChanged,
      strength: attributes
          .firstWhere((attribute) => attribute.name == 'STRENGTH')
          .value,
      inventory: inventory,
      equipment: equipment,
      onAddMeleeWeapon: onAddMeleeWeapon,
      onAddRangedWeapon: onAddRangedWeapon,
      onRemoveMeleeWeapon: onRemoveMeleeWeapon,
      onRemoveRangedWeapon: onRemoveRangedWeapon,
      onAmmunitionStorageChanged: onAmmunitionStorageChanged,
      onEquipMeleeWeapon: onEquipMeleeWeapon,
      onEquipOffHandWeapon: onEquipOffHandWeapon,
      offHandBlockOf: offHandBlockOf,
      onEquipBow: onEquipBow,
      onEquipThrownWeapon: onEquipThrownWeapon,
      onEquipAmmunition: onEquipAmmunition,
      onEquipArmor: onEquipArmor,
      onEquipShield: onEquipShield,
      onAddArmor: onAddArmor,
      onAddShield: onAddShield,
      onUpdateArmor: onUpdateArmor,
      onUpdateShield: onUpdateShield,
      onRemoveArmor: onRemoveArmor,
      onRemoveShield: onRemoveShield,
      onUpdateMeleeWeapon: onUpdateMeleeWeapon,
      onUpdateRangedWeapon: onUpdateRangedWeapon,
      onAddMiscellaneousItem: onAddMiscellaneousItem,
      onUpdateMiscellaneousItem: onUpdateMiscellaneousItem,
      onRemoveMiscellaneousItem: onRemoveMiscellaneousItem,
    );
  }

  // The switches over the melee and the ranged weapons: one set is in the
  // hands, the other offers to change to it. Null without a bow: there is then
  // nothing to change the hands for.
  ({Widget melee, Widget ranged})? _weaponSwitches(BuildContext context) {
    final bow = inventory.rangedWeapons
        .where((weapon) => weapon.id == equipment.equippedRangedWeaponId)
        .firstOrNull;
    if (bow == null) return null;

    String name(String? catalogId, String name) => getEquipmentName(
      catalogId: catalogId,
      name: name,
      languageCode: Localizations.localeOf(context).languageCode,
    );

    final handSet = [
      for (final id in [
        equipment.equippedMeleeWeaponId,
        equipment.equippedOffHandWeaponId,
      ])
        for (final weapon in inventory.meleeWeapons)
          if (weapon.id == id) name(weapon.catalogId, weapon.name),
      for (final weapon in inventory.rangedWeapons)
        if (weapon.id == equipment.equippedThrownWeaponId)
          name(weapon.catalogId, weapon.name),
      for (final shield in inventory.shields)
        if (shield.id == equipment.equippedShieldId)
          name(shield.catalogId, shield.name),
    ];

    return (
      melee: WeaponInHandsSwitch(
        key: const ValueKey('weapon-set-hands'),
        weapon: handSet.isEmpty
            ? name(unarmedWeapon.catalogId, unarmedWeapon.name)
            : handSet.join(' + '),
        isInHands: !isBowInHands,
        onSwitch: () => onBowInHandsChanged?.call(false),
      ),
      ranged: WeaponInHandsSwitch(
        key: const ValueKey('weapon-set-bow'),
        weapon: name(bow.catalogId, bow.name),
        isInHands: isBowInHands,
        onSwitch: () => onBowInHandsChanged?.call(true),
      ),
    );
  }

  // The bonuses of talents and class powers, by their names.
  static List<RollEffect> _named(List<OwnBonus> bonuses, String languageCode) =>
      [
        for (final bonus in bonuses)
          (
            name: bonus.isClassPower
                ? getClassPowerName(bonus.sourceId, languageCode)
                : getTalentName('talent.${bonus.sourceId}.name', languageCode),
            bonus: bonus.bonus,
            extraDice: 0,
            isPenetrating: false,
          ),
      ];

  List<RollEffect> _attackBonusesOf(Weapon weapon, String languageCode) =>
      _named(OwnBonusService.attackBonuses(character, weapon), languageCode);

  List<RollEffect> _damageBonusesOf(Weapon weapon, String languageCode) =>
      _named(OwnBonusService.damageBonuses(character, weapon), languageCode);

  // The list of the actions of [cost] as it is on the sheet, alone. The
  // battle map shows it in a panel, with a grimoire of its own.
  Widget actionList(
    BuildContext context,
    ActionCost cost, {
    ValueChanged<GameAction?>? onHighlight,
    ActionTarget? target,
    AreaPickStarter? onPickArea,
    VoidCallback? onOpenGrimoire,
  }) => _actionsSection(
    context,
    only: cost,
    onHighlight: onHighlight,
    target: target,
    onPickArea: onPickArea,
    openGrimoire: onOpenGrimoire,
  );

  Widget _actionsSection(
    BuildContext context, {
    ActionCost? only,
    ValueChanged<GameAction?>? onHighlight,
    ActionTarget? target,
    AreaPickStarter? onPickArea,
    VoidCallback? openGrimoire,
  }) {
    final languageCode = Localizations.localeOf(context).languageCode;

    return ActionsSection(
      only: only,
      onHighlight: onHighlight,
      target: target,
      onPickArea: onPickArea,
      actions: actions,
      casting: casting,
      onOpenGrimoire: spells.isEmpty
          ? null
          : openGrimoire ?? () => onOpenGrimoire(null),
      attributes: CharacterSheet.rollAttributes(
        attributes,
        dexterityPenalty: dexterityPenalty,
      ),
      combat: combat,
      onCombatChanged: onCombatChanged,
      endSpell: endSpell,
      escapesOf: escapesOf,
      caster: caster,
      attackBonusesOf: (weapon) => _attackBonusesOf(weapon, languageCode),
      damageBonusesOf: (weapon) => _damageBonusesOf(weapon, languageCode),
      activeEffects: activeEffects,
      spellsInEffect: spellsInEffect,
      onRollDamage: onRollDamage,
      attacks: attacks,
      isTargetHere: isTargetHere,
      turnControls: turnControls,
      turnNumber: turnNumber,
      expertStrike: expertStrike,
      onExpertStrikeChanged: onExpertStrikeChanged,
      onRoll: onRoll,
      effectsOn: effectsOn ?? (_) => const [],
      onPerform:
          onPerformAction ?? (_, {roll, effect, manaCost = 0}) async => null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final rollAttributes = CharacterSheet.rollAttributes(
      attributes,
      dexterityPenalty: dexterityPenalty,
    );
    final dexterity = attributes
        .firstWhere((attribute) => attribute.name == 'DEXTERITY')
        .value;
    final constitution = attributes
        .firstWhere((attribute) => attribute.name == 'CONSTITUTION')
        .value;
    // A dying character can only speak: no rolls from the sheet. The dice
    // panel stays available.
    final canAct = !combat.isDying;
    final l10n = context.l10n;
    final weaponSwitches = _weaponSwitches(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    List<RollEffect> attackBonusesOf(Weapon weapon) =>
        _attackBonusesOf(weapon, languageCode);
    List<RollEffect> damageBonusesOf(Weapon weapon) =>
        _damageBonusesOf(weapon, languageCode);
    final testEffects = CharacterSheet.testEffects(
      resistanceEffect: resistanceEffect,
      activeEffects: activeEffects,
      spellsInEffect: spellsInEffect,
      languageCode: languageCode,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (attributesFolded)
          SizedBox(
            width: CompactAttributesPanel.width,
            child: CompactAttributesPanel(
              attributes: attributes,
              dexterityPenalty: dexterityPenalty,
              testEffects: testEffects,
              testHighlight: testHighlight,
              onRoll: onRoll,
              canRoll: canRollAttributes(combat, testHighlight),
              onUnfold: () => onAttributesFoldedChanged?.call(false),
            ),
          )
        else
          Expanded(
            flex: _attributesFlex,
            child: AttributesSection(
              attributes: attributes,
              dexterityPenalty: dexterityPenalty,
              testEffects: testEffects,
              testHighlight: testHighlight,
              onChanged: onAttributesChanged,
              onRoll: onRoll,
              canRoll: canRollAttributes(combat, testHighlight),
              info: info,
              onFold: onAttributesFoldedChanged == null
                  ? null
                  : () => onAttributesFoldedChanged!(true),
            ),
          ),
        const SizedBox(width: _columnGap),
        Expanded(
          flex: _contentFlex,
          child: SingleChildScrollView(
            padding: _contentPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (header case final header?)
                  header
                else ...[
                  CharacterInfoSection(
                    key: const ValueKey('section_hero'),
                    info: info,
                    onChanged: onInfoChanged,
                    level: level,
                    onLevelUp: onLevelUp,
                    isInFight: isInFight,
                  ),
                  const SizedBox(height: 24),
                  CollapsibleSection(
                    key: const ValueKey('section_biography'),
                    title: l10n.biography.toUpperCase(),
                    initiallyExpanded: false,
                    child: BiographySection(
                      info: info,
                      onChanged: onInfoChanged,
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                CollapsibleSection(
                  key: const ValueKey('section_combat'),
                  title: l10n.combat.toUpperCase(),
                  subtitle: l10n.combatStatistics,
                  gap: 16,
                  child: CombatSection(
                    combat: combat,
                    dexterity: dexterity,
                    constitution: constitution,
                    onChanged: onCombatChanged,
                    level: level ?? 0,
                    magic: attributes
                        .firstWhere((attribute) => attribute.name == 'MAGIC')
                        .value,
                    onRestManaHour: canAct ? onRestManaHour : null,
                    race: info.race,
                    talents: talents,
                    armorStrain: armorStrain,
                    healthHistory: health,
                    manaHistory: mana,
                    isMage: info.isMage,
                    shieldBonus: shieldBonus,
                    hasShield: hasShield,
                    isShieldPutAway: isBowInHands,
                    armorRating: armorRating,
                    penetratingArmorRating: penetratingArmorRating,
                    armorPenalty: armorPenalty,
                    dexterityPenalty: dexterityPenalty,
                    defenceOverride: defenceOverride,
                    speedOverride: speedOverride,
                    activeEffects: activeEffects,
                    spellsInEffect: spellsInEffect,
                  ),
                ),
                const SizedBox(height: 24),
                CollapsibleSection(
                  key: const ValueKey('section_actions'),
                  title: l10n.actions.toUpperCase(),
                  subtitle: l10n.actionsSubtitle,
                  child: _actionsSection(context),
                ),
                if (_isHero) ...[
                  const SizedBox(height: 24),
                  CollapsibleSection(
                    key: const ValueKey('section_inventory_board'),
                    title: l10n.inventory.toUpperCase(),
                    subtitle: l10n.inventorySubtitle,
                    child: InventoryBoard(
                      character: character,
                      onSlotChanged: onSlotChanged,
                      onAmmunitionChanged: onAmmunitionChanged,
                      onBowInHandsChanged: onBowInHandsChanged ?? (_) {},
                      onEditItem: (item) =>
                          _inventorySection().editItem(context, item),
                      modifiersOf: (weapon) => WeaponModifiers(
                        weapon: weapon,
                        attributes: rollAttributes,
                        talentAttackBonus: attackBonusesOf(weapon).totalBonus,
                        talentDamageBonus: damageBonusesOf(weapon).totalBonus,
                        // For melee attacks only.
                        expertStrike: weapon is MeleeWeapon
                            ? expertStrike ?? 0
                            : 0,
                      ),
                      tableBuilder:
                          ({
                            required wrapRow,
                            required fillsHeight,
                            required statsOf,
                          }) => _inventorySection(
                            hidesEquipped: true,
                            fillsHeight: fillsHeight,
                            wrapRow: wrapRow,
                            statsOf: statsOf,
                          ),
                    ),
                  ),
                ] else ...[
                  // Where an NPC equips its weapons. A hero does it in the
                  // inventory instead.
                  const SizedBox(height: 24),
                  CollapsibleSection(
                    key: const ValueKey('section_melee_weapons'),
                    title: l10n.meleeWeapons.toUpperCase(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (weaponSwitches != null) ...[
                          weaponSwitches.melee,
                          const SizedBox(height: 12),
                        ],
                        MeleeWeaponsSection(
                          attributes: rollAttributes,
                          weapons: inventory.meleeWeapons,
                          onUpdateWeapon: onUpdateMeleeWeapon,
                          onRemoveWeapon: onRemoveMeleeWeapon,
                          onRoll: onRoll,
                          equippedWeaponId: equipment.equippedMeleeWeaponId,
                          onEquipWeapon: onEquipMeleeWeapon,
                          offHandWeaponId: equipment.equippedOffHandWeaponId,
                          onEquipOffHandWeapon: onEquipOffHandWeapon,
                          offHandBlockOf: offHandBlockOf,
                          unarmedWeapon: unarmedWeapon,
                          expertStrike: expertStrike,
                          onExpertStrikeChanged: onExpertStrikeChanged,
                          showMageWeapon: info.isMage,
                          isMounted: combat.isMounted,
                          canAct: canAct,
                          attackBonusesOf: attackBonusesOf,
                          damageBonusesOf: damageBonusesOf,
                          hasThrownWeapon:
                              equipment.equippedThrownWeaponId != null,
                          rangedWeaponInHands:
                              rangedWeaponInHands?.id ==
                                  EquipmentCatalog.arcaneLanceId
                              ? null
                              : rangedWeaponInHands,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  CollapsibleSection(
                    key: const ValueKey('section_ranged_weapons'),
                    title: l10n.rangedWeapons.toUpperCase(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (weaponSwitches != null) ...[
                          weaponSwitches.ranged,
                          const SizedBox(height: 12),
                        ],
                        RangedWeaponsAndAmmunitionSection(
                          attributes: rollAttributes,
                          onRoll: onRoll,
                          onRangedAttack: onRangedAttack,
                          weapons: inventory.rangedWeapons,
                          onUpdateWeapon: onUpdateRangedWeapon,
                          onRemoveWeapon: onRemoveRangedWeapon,
                          storage: inventory.ammunitionStorage,
                          onStorageChanged: onAmmunitionStorageChanged,
                          equippedWeaponId: equipment.equippedRangedWeaponId,
                          onEquipWeapon: onEquipBow,
                          thrownWeaponId: equipment.equippedThrownWeaponId,
                          onEquipThrownWeapon: onEquipThrownWeapon,
                          weaponInHandsId: rangedWeaponInHands?.id,
                          equippedAmmunitionId: equipment.equippedAmmunitionId,
                          onEquipAmmunition: onEquipAmmunition,
                          hasArcaneLance: hasArcaneLance,
                          isMounted: combat.isMounted,
                          canAct: canAct,
                          attackBonusesOf: attackBonusesOf,
                          damageBonusesOf: damageBonusesOf,
                          talents: talents,
                          unloadedWeaponIds: combat.unloadedWeaponIds,
                        ),
                      ],
                    ),
                  ),
                  if (spells.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    CollapsibleSection(
                      key: const ValueKey('section_spells'),
                      title: l10n.spells.toUpperCase(),
                      child: SpellsSection(
                        spells: spells,
                        casting: casting,
                        onOpenGrimoire: onOpenGrimoire,
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 24),
                CollapsibleSection(
                  key: const ValueKey('section_weapon_proficiencies'),
                  title: l10n.weaponProficiencies.toUpperCase(),
                  child: WeaponProficienciesSection(
                    proficiencies: weaponProficiencies,
                  ),
                ),
                if (_isHero) ...[
                  const SizedBox(height: 24),
                  CollapsibleSection(
                    key: const ValueKey('section_languages'),
                    title: l10n.languages.toUpperCase(),
                    child: LanguagesSection(languages: languages),
                  ),
                ],
                if (_isHero && resistances.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  CollapsibleSection(
                    key: const ValueKey('section_resistances'),
                    title: l10n.resistances.toUpperCase(),
                    child: ResistancesSection(
                      resistances: resistances,
                      activeId: activeResistanceId,
                      onActiveChanged: onActiveResistanceChanged ?? (_) {},
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                CollapsibleSection(
                  key: const ValueKey('section_abilities_and_talents'),
                  title: l10n.abilitiesAndTalents.toUpperCase(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (abilitiesExtra case final extra?) ...[
                        extra,
                        const SizedBox(height: 12),
                      ],
                      if (_isHero && classPowers.isNotEmpty) ...[
                        ClassPowersSection(
                          powers: classPowers,
                          classSelection:
                              classSelection ?? CharacterClassSelection(),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (!_isHero || classPowers.isEmpty || talents.isNotEmpty)
                        TalentsSection(talents: talents),
                      if (TalentFocuses.isNeededFor(character))
                        TalentFocuses(
                          character: character,
                          onChanged: onTalentFocusesChanged,
                        ),
                    ],
                  ),
                ),
                // A hero has the inventory under the actions instead.
                if (!_isHero) ...[
                  const SizedBox(height: 24),
                  CollapsibleSection(
                    key: const ValueKey('section_equipment'),
                    title: l10n.equipment.toUpperCase(),
                    child: _inventorySection(),
                  ),
                ],
                if (_isHero) ...[
                  const SizedBox(height: 24),
                  CollapsibleSection(
                    key: const ValueKey('section_money'),
                    title: l10n.money.toUpperCase(),
                    child: MoneySection(
                      money: money,
                      onChanged: onMoneyChanged,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                CollapsibleSection(
                  key: const ValueKey('section_notes'),
                  title: l10n.notes.toUpperCase(),
                  child: NotesSection(
                    notes: info.notes,
                    onChanged: (notes) =>
                        onInfoChanged(info.copyWith(notes: notes)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
