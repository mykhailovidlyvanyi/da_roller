//lib/widgets/character/combat/combat_section.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/action/combat_effect_name.dart';
import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_health.dart';
import 'package:da_roller/models/character/character_mana.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/combat_stat.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/combat_effect_service.dart';
import 'package:da_roller/services/mounted_combat_service.dart';
import 'package:da_roller/services/own_bonus_service.dart';
import 'package:da_roller/services/recovery_service.dart';
import 'package:da_roller/services/shield_defence_service.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/combat/combat_column.dart';
import 'package:da_roller/widgets/character/combat/combat_stat_card.dart';
import 'package:da_roller/widgets/character/combat/combat_value_dialog.dart';
import 'package:da_roller/widgets/character/combat/dying_rounds_card.dart';
import 'package:da_roller/widgets/character/combat/recovery_action_card.dart';

class CombatSection extends StatelessWidget {
  final CharacterCombat combat;
  final int dexterity;

  /// Sets how many rounds a dying character lives (Constitution + 2) and
  /// how much Health a breather and sleep restore.
  final int constitution;

  /// Adds to the Health a breather and sleep restore.
  final int level;

  /// Added to the 1d6 of an hour of rest for Mana. Shown in its tooltip.
  final int magic;
  final String race;
  final ValueChanged<CharacterCombat> onChanged;

  /// Talents of the character, for the Defence bonus while mounted.
  final List<CharacterTalent> talents;

  /// Rolls one hour of rest for Mana (1d6 + Magic) on the dice panel. Null
  /// while the character cannot roll.
  final VoidCallback? onRestManaHour;

  /// Strain of the equipped armour: extra Mana for each spell.
  final int armorStrain;

  /// Mages see [armorStrain] in the armour column, and the Mana column even
  /// before their Mana is set. Others see Mana only when they have it.
  final bool isMage;

  /// Defence bonus of the equipped shield, with Weapon and Shield Style
  /// applied. 0 without a shield.
  final int shieldBonus;

  /// Whether a shield is equipped: only then the Shield active toggle shows.
  final bool hasShield;

  /// Whether the shield is put away for a bow, so it gives no bonus.
  final bool isShieldPutAway;

  /// Armor Rating of the equipped armour: taken off the damage.
  final int armorRating;

  /// Armor Rating against penetrating damage: half the rating with Armor
  /// Training Master, otherwise 0.
  final int penetratingArmorRating;

  /// Armour penalty to Speed.
  final int armorPenalty;

  /// Armour penalty to Dexterity, for a character not trained for the
  /// armour. Lowers Defence; Speed already has [armorPenalty].
  final int dexterityPenalty;

  /// Effects of actions that still last: they change Defence. The actions
  /// block lists them.
  final List<ActiveEffect> activeEffects;

  /// Spells that still last: they change Defence, armour and Speed.
  final List<SpellInEffect> spellsInEffect;

  /// The parts of max Health and max Mana, or null when they are not known.
  final CharacterHealth? healthHistory;
  final CharacterMana? manaHistory;

  const CombatSection({
    super.key,
    required this.combat,
    required this.dexterity,
    required this.constitution,
    required this.level,
    required this.magic,
    required this.race,
    required this.onChanged,
    this.talents = const [],
    this.onRestManaHour,
    this.armorStrain = 0,
    this.isMage = false,
    this.shieldBonus = 0,
    this.hasShield = false,
    this.isShieldPutAway = false,
    this.armorRating = 0,
    this.penetratingArmorRating = 0,
    this.armorPenalty = 0,
    this.dexterityPenalty = 0,
    this.activeEffects = const [],
    this.spellsInEffect = const [],
    this.healthHistory,
    this.manaHistory,
    this.defenceOverride,
    this.speedOverride,
  });

  // Defence and Speed set by hand, as an NPC's stat block gives them. Null
  // works them out from the attributes and the equipment.
  final int? defenceOverride;
  final int? speedOverride;

  // TODO: Add a way to take the Pierce Armor stunt of an attacker: it halves
  // the Armor Rating of this character against that hit.

  int get _spellArmor => spellsInEffect.total((m) => m.armor);

  // Armour with the spells and what the player changed by hand.
  int get _fullArmor => max(
    0,
    armorRating + _spellArmor + combat.customValue(CombatStat.armorRating),
  );

  // Armour taken off the damage taken: none without Include armor, and
  // against penetrating damage only what Armor Training Master leaves.
  int get _armorAgainstDamage {
    if (!combat.includeArmor) return 0;
    return combat.penetratingDamage ? penetratingArmorRating : _fullArmor;
  }

  // Why the shield gives the bonus it does.
  String _shieldBonusTooltip(AppLocalizations l10n) {
    if (isShieldPutAway) return l10n.shieldPutAwayTooltip;

    return switch (ShieldDefenceService.styleLevel(talents)) {
      null => l10n.shieldBonusUntrainedTooltip,
      TalentLevel.master => l10n.shieldBonusMasterTooltip,
      _ => l10n.shieldBonusFullTooltip,
    };
  }

  void _applyDamage(int? damageTaken) {
    if (damageTaken != null && !spellsInEffect.isImmuneToDamage) {
      final damage = damageTaken - _armorAgainstDamage;

      combat.takeDamage(damage);
    }

    combat.damageTaken = null;
    onChanged(combat);
  }

  void _applyHealing(int? healing) {
    if (healing != null && !spellsInEffect.blocksHealing) combat.heal(healing);
    onChanged(combat);
  }

  void _heal(int amount) {
    combat.heal(amount);
    onChanged(combat);
  }

  void _restoreAllMana() {
    combat.restoreAllMana();
    onChanged(combat);
  }

  // A number that opens its sources on a double tap. [onChanged] gets what
  // the player saved there, and the section as it is by then: the turn may have
  // been taken back while the dialog was open. [change] is the part of it that
  // effects give.
  Widget _stat(
    BuildContext context, {
    Key? key,
    required String title,
    required CombatValueBreakdown breakdown,
    required void Function(CombatSection now, CombatValueChange change)
    onChanged,
    String? tooltip,
    int change = 0,
    Color? valueColor,
  }) {
    return CombatStatCard(
      key: key,
      title: title,
      value: breakdown.value,
      tooltip: tooltip,
      change: change,
      valueColor: valueColor ?? AppColors.ofChange(change),
      onDoubleTap: () async {
        final change = await showDialog<CombatValueChange>(
          context: context,
          builder: (_) => CombatValueDialog(
            title: title,
            breakdown: breakdown,
            note: tooltip,
          ),
        );

        if (change == null || !context.mounted) return;

        onChanged(context.widget as CombatSection, change);
      },
    );
  }

  // A bonus is only ever given by hand, so it has no sources to open: its
  // field is typed in right away. A dying character gets no bonuses.
  Widget _bonus(
    AppLocalizations l10n, {
    required Key key,
    required String title,
    required int value,
    required Color color,
    required String tooltip,
    required String clearTooltip,
    required ValueChanged<int> onChanged,
  }) {
    final canGetBonus = !combat.isDying;

    return CombatStatCard(
      key: key,
      title: title,
      value: value,
      valueColor: color,
      isAlwaysEditing: true,
      savesWhileTyping: true,
      isEditable: canGetBonus,
      tooltip: canGetBonus ? tooltip : l10n.bonusBlockedTooltip,
      hasClearButton: true,
      clearTooltip: clearTooltip,
      onClear: value > 0 ? () => onChanged(0) : null,
      onValueChanged: (value) => onChanged(value ?? 0),
    );
  }

  // A number the app works out: a change by hand is kept apart from it.
  Widget _calculated(
    BuildContext context, {
    Key? key,
    required CombatStat stat,
    required String title,
    required List<CombatValueSource> sources,
    int? minimum,
    String? tooltip,
    int change = 0,
    Color? valueColor,
  }) {
    return _stat(
      context,
      key: key,
      title: title,
      tooltip: tooltip,
      change: change,
      valueColor: valueColor,
      breakdown: CombatValueBreakdown(
        sources: sources,
        custom: combat.customValue(stat),
        minimum: minimum,
      ),
      onChanged: (now, change) {
        now.combat.setCustomValue(stat, change.custom);
        now.onChanged(now.combat);
      },
    );
  }

  // Sources with a name each, without those that add nothing.
  static List<CombatValueSource> _nonZero(List<CombatValueSource> sources) =>
      sources.where((source) => source.value != 0).toList();

  List<CombatValueSource> _effectSources(
    String languageCode,
    int Function(EffectModifiers modifiers) value,
  ) => _nonZero([
    for (final active in activeEffects)
      (
        label: getCombatEffectName(active.effect.kind, languageCode),
        value: value(active.modifiers),
      ),
  ]);

  List<CombatValueSource> _spellSources(
    String languageCode,
    int Function(SpellModifiers modifiers) value,
  ) => _nonZero([
    for (final inEffect in spellsInEffect)
      (
        label: getSpellName(inEffect.spell, languageCode),
        value: value(inEffect.modifiers),
      ),
  ]);

  List<CombatValueSource> _defenceSources(
    AppLocalizations l10n,
    String languageCode,
  ) {
    final override = defenceOverride;
    final mountedBonus = MountedCombatService.defenceBonus(
      isMounted: combat.isMounted,
      talents: talents,
    );
    final base = override != null
        ? <CombatValueSource>[
            (label: l10n.combatSourceStatBlock, value: override),
            // The stat block knows nothing of the Dexterity a spell changes.
            ..._spellSources(languageCode, (m) => m.attribute('DEXTERITY')),
          ]
        : <CombatValueSource>[
            (label: l10n.combatSourceBase, value: 10),
            (
              label: getAttributeName('DEXTERITY', languageCode),
              value: dexterity,
            ),
            ..._nonZero([
              (
                label: l10n.combatSourceUntrainedArmor,
                value: -dexterityPenalty,
              ),
              (
                label: l10n.shieldBonus,
                value: combat.shieldActive
                    ? shieldBonus + combat.customValue(CombatStat.shieldBonus)
                    : 0,
              ),
              (label: l10n.combatSourceMounted, value: mountedBonus),
              (
                label: getTalentName(
                  'talent.${OwnBonusService.creationMagicId}.name',
                  languageCode,
                ),
                value: OwnBonusService.defenceBonus(talents),
              ),
            ]),
          ];

    // A shield that sets Defence does not stack with the ones that add to it:
    // the better counts. Actions such as Defend add to either.
    final baseDefence = base.fold(0, (sum, source) => sum + source.value);
    final added = spellsInEffect.total((m) => m.defence);
    final set = spellsInEffect.shieldDefence;

    final sources = [
      ...base,
      if (set != null && set > baseDefence + added)
        (
          label: getSpellName(
            spellsInEffect
                .firstWhere((s) => s.modifiers.shieldDefence == set)
                .spell,
            languageCode,
          ),
          value: set - baseDefence,
        )
      else
        ..._spellSources(languageCode, (m) => m.defence),
      ..._effectSources(languageCode, (m) => m.defence),
    ];
    final change = spellsInEffect.defenceChange(
      _sumOf(sources),
      dexterity: dexterity - dexterityPenalty,
    );

    return [
      ...sources,
      ..._changeSources(languageCode, [?change]),
    ];
  }

  static int _sumOf(List<CombatValueSource> sources) =>
      sources.fold(0, (sum, source) => sum + source.value);

  // The spells that do more than add, see SpellsInEffect.defenceChange.
  static List<CombatValueSource> _changeSources(
    String languageCode,
    List<({Spell spell, int change})> changes,
  ) => _nonZero([
    for (final (:spell, :change) in changes)
      (label: getSpellName(spell, languageCode), value: change),
  ]);

  List<CombatValueSource> _speedSources(
    AppLocalizations l10n,
    String languageCode,
  ) {
    final override = speedOverride;
    final sources = override != null
        ? [
            (label: l10n.combatSourceStatBlock, value: override),
            ..._spellSources(
              languageCode,
              (m) => m.speed + m.attribute('DEXTERITY'),
            ),
          ]
        : [
            (label: l10n.race, value: combat.calculateBaseSpeed(race)),
            (
              label: getAttributeName('DEXTERITY', languageCode),
              value: dexterity,
            ),
            ..._nonZero([
              (
                label: l10n.armorPenalty,
                value:
                    combat.customValue(CombatStat.armorPenalty) - armorPenalty,
              ),
            ]),
            ..._spellSources(languageCode, (m) => m.speed),
          ];

    return [
      ...sources,
      ..._changeSources(
        languageCode,
        spellsInEffect.speedChanges(_sumOf(sources), dexterity: dexterity),
      ),
    ];
  }

  List<CombatValueSource> _maxHealthSources(
    AppLocalizations l10n,
    String languageCode,
  ) {
    final history = healthHistory;
    if (history == null) return const [];

    final name = getAttributeName(CharacterHealth.attributeName, languageCode);
    return [
      (label: l10n.characterClass, value: history.baseHealth),
      for (final level in history.levels)
        (
          label: level.roll == null
              ? l10n.combatSourceLevel(level.level, name, level.constitution)
              : l10n.combatSourceLevelRoll(
                  level.level,
                  name,
                  level.constitution,
                  level.roll!,
                ),
          value: level.gain,
        ),
    ];
  }

  List<CombatValueSource> _maxManaSources(
    AppLocalizations l10n,
    String languageCode,
  ) {
    final history = manaHistory;
    if (history == null || combat.maxMana == null) return const [];

    final name = getAttributeName(CharacterMana.attributeName, languageCode);
    return [
      (label: l10n.characterClass, value: history.baseMana),
      for (final level in history.levels)
        (
          label: l10n.combatSourceLevelRoll(
            level.level,
            name,
            level.magic,
            level.roll,
          ),
          value: level.gain,
        ),
    ];
  }

  // A number the combat block stores as a whole: what [sources] do not
  // explain is the custom part.
  static CombatValueBreakdown _stored(
    int? value, {
    List<CombatValueSource> sources = const [],
    String? customLabel,
    int? maximum,
    bool isOptional = false,
  }) {
    final sum = sources.fold(0, (sum, source) => sum + source.value);

    return CombatValueBreakdown(
      sources: sources,
      custom: value == null ? null : value - sum,
      customLabel: customLabel,
      minimum: 0,
      maximum: maximum,
      isOptional: isOptional,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;

    final defenceSources = _defenceSources(l10n, languageCode);
    final defence =
        defenceSources.fold(0, (sum, source) => sum + source.value) +
        combat.customValue(CombatStat.defence);
    final baseDefence =
        (defenceOverride ??
            combat.calculateDefence(
              dexterity - dexterityPenalty,
              shieldBonus: shieldBonus,
              mountedBonus: MountedCombatService.defenceBonus(
                isMounted: combat.isMounted,
                talents: talents,
              ),
              talentBonus: OwnBonusService.defenceBonus(talents),
            )) +
        combat.customValue(CombatStat.defence);
    final meleeDefenceSources = _effectSources(
      languageCode,
      (m) => m.meleeDefence,
    );

    final speedSources = _speedSources(l10n, languageCode);
    final speed =
        speedSources.fold(0, (sum, source) => sum + source.value) +
        combat.customValue(CombatStat.speed);

    final breatherHealing = RecoveryService.breatherHealing(
      constitution: constitution,
      level: level,
    );
    final sleepHealing = RecoveryService.sleepHealing(
      constitution: constitution,
      level: level,
    );
    // Rests show what they really restore: never more than is missing.
    final shownHealth = combat.currentHealth;
    final missingHealth = combat.maxHealth - shownHealth;
    final breatherGain = min(breatherHealing, missingHealth);
    final sleepGain = min(sleepHealing, missingHealth);
    final maxMana = combat.maxMana;
    final missingMana = maxMana == null
        ? 0
        : maxMana - (combat.currentMana ?? 0);

    // Why a rest is off, or null while it can restore something. A dying
    // character needs someone else's healing.
    String? healthRestBlock() {
      if (spellsInEffect.blocksHealing) return l10n.healingForbiddenTooltip;
      if (combat.isDying) return l10n.dyingRestTooltip;
      if (missingHealth <= 0) return l10n.healthFullTooltip;
      return null;
    }

    String? manaRestBlock() {
      if (combat.isDying) return l10n.dyingRestTooltip;
      if (missingMana <= 0) return l10n.manaFullTooltip;
      return null;
    }

    final healthBlock = healthRestBlock();
    // A dying character has no Health left to lose.
    final canTakeDamage = combat.currentHealth > 0;
    final manaBlock = manaRestBlock();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 16,
          children: [
            CombatColumn(
              title: l10n.defense.toUpperCase(),
              children: [
                _calculated(
                  context,
                  key: const ValueKey('combat_defence'),
                  stat: CombatStat.defence,
                  title: l10n.defence,
                  sources: defenceSources,
                  change: defence - baseDefence,
                  tooltip: dexterityPenalty > 0
                      ? l10n.armorDexterityPenaltyTooltip(dexterityPenalty)
                      : null,
                ),
                if (meleeDefenceSources.isNotEmpty)
                  _calculated(
                    context,
                    key: const ValueKey('combat_melee_defence'),
                    stat: CombatStat.meleeDefence,
                    title: l10n.meleeDefence,
                    sources: [
                      (label: l10n.defence, value: defence),
                      ...meleeDefenceSources,
                    ],
                    valueColor: AppColors.added,
                  ),
                _calculated(
                  context,
                  key: const ValueKey('combat_shield_bonus'),
                  stat: CombatStat.shieldBonus,
                  title: l10n.shieldBonus,
                  sources: [(label: l10n.shield, value: shieldBonus)],
                  tooltip: hasShield ? _shieldBonusTooltip(l10n) : null,
                ),
                if (hasShield)
                  CombatStatCard(
                    key: const ValueKey('combat_shield_active'),
                    title: l10n.shieldActive,
                    isToggle: true,
                    toggleValue: combat.shieldActive,
                    onToggleChanged: (v) {
                      combat.shieldActive = v;
                      onChanged(combat);
                    },
                  ),
              ],
            ),
            CombatColumn(
              title: l10n.armor.toUpperCase(),
              children: [
                _calculated(
                  context,
                  key: const ValueKey('combat_armor_rating'),
                  stat: CombatStat.armorRating,
                  title: l10n.armor,
                  sources: [
                    (label: l10n.armor, value: armorRating),
                    ..._spellSources(languageCode, (m) => m.armor),
                  ],
                  minimum: 0,
                  change: _spellArmor,
                ),
                _calculated(
                  context,
                  key: const ValueKey('combat_armor_penalty'),
                  stat: CombatStat.armorPenalty,
                  title: l10n.armorPenalty,
                  sources: [
                    (
                      label: l10n.armor,
                      // In a web build -0 is the JavaScript number -0, which
                      // prints as "-0.0".
                      value: armorPenalty == 0 ? 0 : -armorPenalty,
                    ),
                  ],
                  tooltip: dexterityPenalty > 0
                      ? l10n.armorDexterityPenaltyTooltip(dexterityPenalty)
                      : null,
                ),
                if (isMage)
                  _calculated(
                    context,
                    key: const ValueKey('combat_armor_strain'),
                    stat: CombatStat.armorStrain,
                    title: l10n.armorStrain,
                    sources: [(label: l10n.armor, value: armorStrain)],
                    minimum: 0,
                    tooltip: l10n.armorStrainTooltip(
                      max(
                        0,
                        armorStrain +
                            combat.customValue(CombatStat.armorStrain),
                      ),
                    ),
                  ),
              ],
            ),
            CombatColumn(
              title: l10n.movement.toUpperCase(),
              children: [
                _calculated(
                  context,
                  key: const ValueKey('combat_speed'),
                  stat: CombatStat.speed,
                  title: l10n.speed,
                  sources: speedSources,
                  change: spellsInEffect.total((m) => m.speed),
                ),
                _calculated(
                  context,
                  key: const ValueKey('combat_charge'),
                  stat: CombatStat.charge,
                  title: l10n.charge,
                  sources: [
                    (label: l10n.combatSourceHalfSpeed, value: speed ~/ 2),
                  ],
                ),
                _calculated(
                  context,
                  key: const ValueKey('combat_run'),
                  stat: CombatStat.run,
                  title: l10n.run,
                  sources: [
                    (label: l10n.combatSourceDoubleSpeed, value: speed * 2),
                  ],
                ),
                CombatStatCard(
                  key: const ValueKey('combat_mounted'),
                  title: l10n.mounted,
                  isToggle: true,
                  toggleValue: combat.isMounted,
                  onToggleChanged: (v) {
                    combat.isMounted = v;
                    onChanged(combat);
                  },
                ),
                CombatStatCard(
                  key: const ValueKey('combat_prone'),
                  title: l10n.prone,
                  isToggle: true,
                  toggleValue: combat.isProne,
                  onToggleChanged: (v) {
                    combat.isProne = v;
                    onChanged(combat);
                  },
                ),
              ],
            ),
            CombatColumn(
              title: l10n.health.toUpperCase(),
              children: [
                _stat(
                  context,
                  key: const ValueKey('combat_max_health'),
                  valueColor: AppColors.health,
                  title: l10n.maxHealth,
                  breakdown: _stored(
                    combat.maxHealth,
                    sources: _maxHealthSources(l10n, languageCode),
                  ),
                  onChanged: (now, change) {
                    now.combat.maxHealth = change.total ?? 0;
                    now.onChanged(now.combat);
                  },
                ),
                _stat(
                  context,
                  key: const ValueKey('combat_current_health'),
                  valueColor: AppColors.health,
                  title: l10n.currentHealth,
                  // The player may still change it by hand.
                  tooltip: spellsInEffect.blocksHealing
                      ? l10n.healingForbiddenTooltip
                      : null,
                  breakdown: _stored(
                    shownHealth,
                    sources: [(label: l10n.maxHealth, value: combat.maxHealth)],
                    customLabel: l10n.combatSourceLost,
                    maximum: combat.maxHealth,
                  ),
                  onChanged: (now, change) {
                    // Damage may have come while the dialog was open.
                    final gained = (change.total ?? 0) - shownHealth;
                    now.combat.currentHealth += gained;
                    if (gained < 0) now.combat.noteHit();
                    now.onChanged(now.combat);
                  },
                ),
                _bonus(
                  l10n,
                  key: const ValueKey('combat_bonus_health'),
                  title: l10n.bonusHealth,
                  value: combat.bonusHealth,
                  color: AppColors.health,
                  tooltip: l10n.bonusHealthTooltip,
                  clearTooltip: l10n.clearBonusHealth,
                  onChanged: (value) {
                    combat.bonusHealth = value;
                    onChanged(combat);
                  },
                ),
                if (combat.isDying)
                  DyingRoundsCard(
                    rounds: CharacterCombat.dyingRounds(constitution),
                    roundsPassed: combat.dyingRoundsPassed,
                    onRoundsPassedChanged: (v) {
                      combat.dyingRoundsPassed = v;
                      onChanged(combat);
                    },
                  ),
                RecoveryActionCard(
                  key: const ValueKey('recovery_breather'),
                  title: l10n.breather(RecoveryService.breatherMinutes),
                  value: '+$breatherGain',
                  color: RecoveryActionCard.healthColor,
                  tooltip:
                      healthBlock ??
                      l10n.breatherTooltip(
                        RecoveryService.breatherBase,
                        constitution,
                        level,
                        breatherHealing,
                        breatherGain,
                      ),
                  onTap: healthBlock != null
                      ? null
                      : () => _heal(breatherHealing),
                ),
                RecoveryActionCard(
                  key: const ValueKey('recovery_sleep'),
                  title: l10n.sleep(RecoveryService.sleepHours),
                  value: '+$sleepGain',
                  color: RecoveryActionCard.healthColor,
                  tooltip:
                      healthBlock ??
                      l10n.sleepTooltip(
                        RecoveryService.sleepHours,
                        RecoveryService.sleepBase,
                        constitution,
                        level,
                        sleepHealing,
                        sleepGain,
                      ),
                  onTap: healthBlock != null ? null : () => _heal(sleepHealing),
                ),
              ],
            ),
            if (isMage || maxMana != null)
              CombatColumn(
                title: l10n.mana.toUpperCase(),
                children: [
                  _stat(
                    context,
                    key: const ValueKey('combat_max_mana'),
                    valueColor: AppColors.mana,
                    title: l10n.maxMana,
                    breakdown: _stored(
                      combat.maxMana,
                      sources: _maxManaSources(l10n, languageCode),
                      isOptional: true,
                    ),
                    onChanged: (now, change) {
                      now.combat.maxMana = change.total;
                      now.onChanged(now.combat);
                    },
                  ),
                  _stat(
                    context,
                    key: const ValueKey('combat_current_mana'),
                    valueColor: AppColors.mana,
                    title: l10n.currentMana,
                    breakdown: _stored(
                      combat.currentMana,
                      sources: [
                        if (maxMana != null && combat.currentMana != null)
                          (label: l10n.maxMana, value: maxMana),
                      ],
                      customLabel: l10n.combatSourceSpent,
                      maximum: combat.maxMana,
                      isOptional: true,
                    ),
                    onChanged: (now, change) {
                      now.combat.currentMana = change.total;
                      now.onChanged(now.combat);
                    },
                  ),
                  _bonus(
                    l10n,
                    key: const ValueKey('combat_bonus_mana'),
                    title: l10n.bonusMana,
                    value: combat.bonusMana,
                    color: AppColors.mana,
                    tooltip: l10n.bonusManaTooltip,
                    clearTooltip: l10n.clearBonusMana,
                    onChanged: (value) {
                      combat.bonusMana = value;
                      onChanged(combat);
                    },
                  ),
                  if (maxMana != null) ...[
                    RecoveryActionCard(
                      key: const ValueKey('recovery_mana_hour'),
                      title: l10n.restManaHour,
                      value: '🎲',
                      color: RecoveryActionCard.manaColor,
                      tooltip:
                          manaBlock ??
                          l10n.restManaHourTooltip(
                            magic,
                            // Never more than is missing.
                            min(
                              RecoveryService.maxRestManaPerHour(magic),
                              missingMana,
                            ),
                          ),
                      onTap: manaBlock != null ? null : onRestManaHour,
                    ),
                    RecoveryActionCard(
                      key: const ValueKey('recovery_mana_full'),
                      title: l10n.restManaFull(
                        RecoveryService.fullManaRestHours,
                      ),
                      value: '+$missingMana',
                      color: RecoveryActionCard.manaColor,
                      tooltip:
                          manaBlock ??
                          l10n.restManaFullTooltip(
                            RecoveryService.fullManaRestHours,
                            missingMana,
                          ),
                      onTap: manaBlock != null ? null : _restoreAllMana,
                    ),
                  ],
                ],
              ),
            CombatColumn(
              title: l10n.damage.toUpperCase(),
              children: [
                CombatStatCard(
                  key: const ValueKey('combat_damage_taken'),
                  title: l10n.damageTaken,
                  value: combat.damageTaken,
                  isAlwaysEditing: true,
                  isEditable: canTakeDamage,
                  tooltip: !canTakeDamage
                      ? l10n.damageBlockedTooltip
                      : !combat.includeArmor
                      ? l10n.damageTakenNoArmorTooltip
                      : !combat.penetratingDamage
                      ? l10n.damageTakenTooltip(_fullArmor)
                      : penetratingArmorRating > 0
                      ? l10n.damageTakenPenetratingTooltip(
                          penetratingArmorRating,
                        )
                      : l10n.damageTakenPenetratingNoArmorTooltip,
                  onValueChanged: _applyDamage,
                ),
                CombatStatCard(
                  key: const ValueKey('combat_penetrating_damage'),
                  title: l10n.penetratingDamage,
                  isToggle: true,
                  toggleValue: combat.penetratingDamage,
                  onToggleChanged: (v) {
                    combat.penetratingDamage = v;
                    onChanged(combat);
                  },
                ),
                CombatStatCard(
                  key: const ValueKey('combat_include_armor'),
                  title: l10n.includeArmor,
                  isToggle: true,
                  toggleValue: combat.includeArmor,
                  onToggleChanged: (v) {
                    combat.includeArmor = v;
                    onChanged(combat);
                  },
                ),
                CombatStatCard(
                  key: const ValueKey('combat_healing_received'),
                  title: l10n.healingReceived,
                  isAlwaysEditing: true,
                  isEditable:
                      missingHealth > 0 && !spellsInEffect.blocksHealing,
                  tooltip: spellsInEffect.blocksHealing
                      ? l10n.healingForbiddenTooltip
                      : missingHealth > 0
                      ? l10n.healingReceivedTooltip(missingHealth)
                      : l10n.healingBlockedTooltip,
                  autofocus: false,
                  onValueChanged: _applyHealing,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
