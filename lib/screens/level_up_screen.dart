//lib/screens/level_up_screen.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/encounter_turns_controller.dart';
import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/class_power/class_power_translations.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';
import 'package:da_roller/data/l10n/weapon_group/weapon_group_name_translations.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_health.dart';
import 'package:da_roller/models/character/character_mana.dart';
import 'package:da_roller/models/character/class_power.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/screens/skin_selection_screen.dart';
import 'package:da_roller/services/character_level_service.dart';
import 'package:da_roller/services/class_level_power_service.dart';
import 'package:da_roller/services/talents/talent_focus_service.dart';
import 'package:da_roller/services/talents/talent_language_service.dart';
import 'package:da_roller/widgets/character/attributes/attribute_animation_controller.dart';
import 'package:da_roller/widgets/character/attributes/attributes_section.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_blocks.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_status.dart';
import 'package:da_roller/widgets/character/common/weapon_group_chips.dart';
import 'package:da_roller/widgets/character/common/talent_chips.dart';
import 'package:da_roller/widgets/character/common/talent_focus_picker.dart';
import 'package:da_roller/widgets/character/common/talent_language_picker.dart';
import 'package:da_roller/widgets/character/level_up/level_up_focus_table.dart';
import 'package:da_roller/widgets/character/spells/spell_list_details.dart';
import 'package:da_roller/widgets/dice/dice_roll_button.dart';
import 'package:da_roller/widgets/dice/dice_roll_controller.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel.dart';

// Raises the character one level at a time: the attribute advance, the
// focus, the class powers of the level, the Health roll (levels up to 10) and, for classes with Mana, the Mana roll.
//
// Nothing is saved until Level up: it pops the screen with the character
// raised by every level made on it. Level up once more keeps the level on
// screen aside and shows the next one. Back returns to the level kept
// aside last, with its choices and rolls, or leaves the screen without any
// change from the first level.
class LevelUpScreen extends StatefulWidget {
  final Character character;

  // While a fight goes on the level waits, see EncounterTurnsController.isFightOn.
  final EncounterTurnsController? turns;

  // Rolls the dice instead of the dice panel. Tests use it.
  final DiceRollController? diceController;

  const LevelUpScreen({
    super.key,
    required this.character,
    this.turns,
    this.diceController,
  });

  // Opens the screen. Returns the raised character when the player left it
  // with Level up, null otherwise.
  static Future<Character?> open(
    BuildContext context, {
    required Character character,
    EncounterTurnsController? turns,
  }) {
    return Navigator.of(context).push<Character>(
      MaterialPageRoute(
        builder: (_) => LevelUpScreen(character: character, turns: turns),
      ),
    );
  }

  @override
  State<LevelUpScreen> createState() => _LevelUpScreenState();
}

// One level kept aside by Level up once more: the character before it and
// the choices made for it.
class _PendingLevel {
  final Character character;
  final String? attributeName;
  final String? focusId;
  final Map<String, String> powerChoices;
  final List<String> languages;
  final Map<String, List<String>> talentFocuses;
  final int? healthRoll;
  final int? manaRoll;

  const _PendingLevel({
    required this.character,
    required this.attributeName,
    required this.focusId,
    required this.powerChoices,
    required this.languages,
    required this.talentFocuses,
    required this.healthRoll,
    required this.manaRoll,
  });
}

// The full value after the level: the current maximum + the gain of the
// level = the new maximum.
class _TotalFormula extends StatelessWidget {
  final String text;

  const _TotalFormula(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(fontWeight: FontWeight.bold));
  }
}

// The advance points left to spend on the level, in a frame.
class _AdvancePointsBox extends StatelessWidget {
  final int points;
  final String tooltip;

  const _AdvancePointsBox({required this.points, required this.tooltip});

  @override
  Widget build(BuildContext context) {
    final color = points > 0 ? AppColors.levelUpPoints : AppColors.faint;

    return Tooltip(
      message: tooltip,
      child: Container(
        key: const ValueKey('level-up-advance-points'),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '$points',
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _LevelUpScreenState extends State<LevelUpScreen>
    with SingleTickerProviderStateMixin {
  // Tabs of the level focus from level 11: a new focus or an improvement.
  static const int _newFocusTab = 0;
  static const int _improveFocusTab = 1;

  static const String _diceLabel =
      '${CharacterHealth.diceCount}d${CharacterHealth.diceSides}';

  // Stands for the gain and the total until the die is rolled.
  static const String _unknown = '?';

  late final DiceRollController _dice;
  late final bool _ownsDice;

  final _attributeAnimations = AttributeAnimationController();

  late final TabController _focusTabs;

  // The character before the level on screen, with the pending levels.
  late Character _character;

  final List<_PendingLevel> _pendingLevels = [];

  // The Health the hero had when the first level was kept aside: the next ones
  // are made on a copy, which the damage others deal meanwhile does not reach.
  ({int current, int bonus})? _healthKept;

  String? _attributeName;
  String? _focusId;

  // The choice of each class power of the level, by power id.
  Map<String, String> _powerChoices = const {};

  // The languages chosen for a talent that gives them.
  List<String> _languages = const [];

  // The focuses chosen for a talent that rerolls failed tests, by talent id.
  Map<String, List<String>> _talentFocuses = const {};

  int? _healthRoll;
  int? _manaRoll;

  @override
  void initState() {
    super.initState();

    _focusTabs = TabController(length: 2, vsync: this)
      ..addListener(_onFocusTabChanged);

    _character = widget.character;
    _ownsDice = widget.diceController == null;
    _dice = widget.diceController ?? DiceRollController();
    _dice.addListener(_onDiceChanged);
    widget.turns?.addListener(_onTurnsChanged);
  }

  @override
  void dispose() {
    widget.turns?.removeListener(_onTurnsChanged);
    _dice.removeListener(_onDiceChanged);
    if (_ownsDice) _dice.dispose();
    _attributeAnimations.dispose();
    _focusTabs.dispose();
    super.dispose();
  }

  void _onFocusTabChanged() {
    if (mounted) setState(() {});
  }

  // Shows the tab of the chosen focus, the New focus tab without one.
  void _showChosenFocusTab() {
    final focusId = _focusId;
    final chosen = focusId == null
        ? null
        : CharacterLevelService.focusOption(_character, _level, focusId);

    _focusTabs.index = chosen?.isImprovement ?? false
        ? _improveFocusTab
        : _newFocusTab;
  }

  void _onDiceChanged() {
    if (mounted) setState(() {});
  }

  void _onTurnsChanged() => setState(() {});

  // The level on screen. The screen opens only for a character with a
  // level, see CharacterLevelService.canLevelUp.
  int get _level => _character.level! + 1;

  List<ClassPower> get _powers =>
      ClassLevelPowerService.powersAt(_character, _level);

  // The character with the choices of the level. With beforePowerId, the
  // character that class power chooses for.
  Character _preview({String? beforePowerId}) {
    return CharacterLevelService.preview(
      _character,
      level: _level,
      attributeName: _attributeName,
      focusId: _focusId,
      powerChoices: _powerChoices,
      beforePowerId: beforePowerId,
    );
  }

  // The attributes with the advance spent and the focuses taken, shown on
  // the attributes panel.
  List<CharacterAttribute> get _shownAttributes => _preview().attributes;

  // Drops the class power choices an earlier change left without a place,
  // for example a talent whose requirement was a returned focus.
  void _dropInvalidPowerChoices() {
    final kept = <String, String>{};

    for (final power in _powers) {
      final choice = _powerChoices[power.id];

      if (choice == null) continue;

      final base = CharacterLevelService.preview(
        _character,
        level: _level,
        attributeName: _attributeName,
        focusId: _focusId,
        powerChoices: kept,
        beforePowerId: power.id,
      );

      if (ClassLevelPowerService.canChoose(base, power, choice)) {
        kept[power.id] = choice;
      }
    }

    _powerChoices = kept;
    if (_requiredLanguageCount == 0) _languages = const [];
    _dropInvalidTalentFocuses();
  }

  // Drops the focuses of a returned talent and the returned lore focuses.
  void _dropInvalidTalentFocuses() {
    final preview = _preview();
    final talentIds = CharacterLevelService.chosenTalents(
      _character,
      _level,
      _powerChoices,
    );

    _talentFocuses = {
      for (final MapEntry(key: talentId, value: focusIds)
          in _talentFocuses.entries)
        if (talentIds.contains(talentId))
          talentId: focusIds
              .where(TalentFocusService.options(preview, talentId).contains)
              .toList(),
    };
  }

  int get _requiredLanguageCount => CharacterLevelService.requiredLanguageCount(
    _character,
    _level,
    _powerChoices,
  );

  // Changes a choice of the level and plays the attribute animation.
  void _changeChoices(VoidCallback change) {
    final before = _shownAttributes;

    setState(() {
      change();
      _dropInvalidPowerChoices();
    });

    _attributeAnimations.update(before, _shownAttributes);
  }

  void _setSpentAdvance(String? name) {
    _changeChoices(() => _attributeName = name);
  }

  void _setFocus(String? focusId) {
    _changeChoices(() => _focusId = focusId);
  }

  void _setPowerChoice(ClassPower power, String? choice) {
    _changeChoices(() {
      final choices = Map.of(_powerChoices);

      if (choice == null) {
        choices.remove(power.id);
      } else {
        choices[power.id] = choice;
      }

      _powerChoices = choices;
    });
  }

  // Focuses the class powers of the level took, which the level focus
  // cannot repeat.
  Set<String> get _classFocusIds => {
    for (final power in _powers)
      if (power.type == ClassPowerType.focus && _powerChoices[power.id] != null)
        _powerChoices[power.id]!,
  };

  List<LevelUpFocusOption> get _focusOptions {
    final taken = _classFocusIds;

    return CharacterLevelService.focusOptions(
      _character,
      _level,
    ).where((option) => !taken.contains(option.focusId)).toList();
  }

  Future<void> _pickPowerOption(ClassPower power) async {
    if (_dice.isRolling || _powerChoices[power.id] != null) return;

    final base = _preview(beforePowerId: power.id);
    final options = ClassLevelPowerService.options(base, power);
    final unavailableTalents = ClassLevelPowerService.unavailableTalents(
      base,
      power,
    );
    final languageCode = Localizations.localeOf(context).languageCode;

    final choice = await showDialog<String>(
      context: context,
      builder: (_) => power.type == ClassPowerType.spell
          ? _SpellChoiceDialog(
              title: getClassPowerName(power.textId, languageCode),
              character: base,
              learnableSpellIds: options.toSet(),
            )
          : _OptionDialog(
              title: getClassPowerName(power.textId, languageCode),
              options: {
                for (final option in options)
                  option: _optionLabel(base, power, option, languageCode),
              },
              // Talents show as chips with a tooltip of their ranks.
              character: power.type == ClassPowerType.talent ? base : null,
              unavailableTalentIds: unavailableTalents,
              gainableLevels: {
                if (power.type == ClassPowerType.talent)
                  for (final option in [...options, ...unavailableTalents])
                    option: ?ClassLevelPowerService.nextTalentLevel(
                      base,
                      option,
                    ),
              },
            ),
    );

    if (!mounted || choice == null) return;
    if (!ClassLevelPowerService.canChoose(
      _preview(beforePowerId: power.id),
      power,
      choice,
    )) {
      return;
    }

    _setPowerChoice(power, choice);
  }

  void _returnPowerOption(ClassPower power) {
    if (_dice.isRolling) return;

    _setPowerChoice(power, null);
  }

  // The option as the player reads it. A talent shows the rank it gains.
  String _optionLabel(
    Character base,
    ClassPower power,
    String option,
    String languageCode,
  ) {
    switch (power.type) {
      case ClassPowerType.talent:
        final name = getTalentName('talent.$option.name', languageCode);
        final rank = ClassLevelPowerService.nextTalentLevel(base, option);

        return rank == null
            ? name
            : '$name: ${getTalentLevelName(rank, languageCode)}';
      case ClassPowerType.focus:
        final attribute = ClassLevelPowerService.focusAttribute(option);
        final focus = getCharacterFocusName(option, languageCode);

        return attribute == null
            ? focus
            : '${getAttributeName(attribute, languageCode)} ($focus)';
      case ClassPowerType.weaponGroup:
        return getWeaponGroupName(
          WeaponGroup.values.byName(option),
          languageCode,
        );
      case ClassPowerType.stuntType:
        return getStuntTypeName(option, languageCode);
      case ClassPowerType.spell:
        return getSpellText('spell.$option.name', languageCode);
      default:
        return option;
    }
  }

  void _spendAdvance(String name) {
    if (_dice.isRolling || _attributeName != null) return;
    if (!CharacterLevelService.canSpendAdvance(_character, _level, name)) {
      return;
    }

    _setSpentAdvance(name);
  }

  void _unspendAdvance() {
    if (_dice.isRolling) return;

    _setSpentAdvance(null);
  }

  bool get _isComplete => CharacterLevelService.isComplete(
    _character,
    level: _level,
    attributeName: _attributeName,
    focusId: _focusId,
    powerChoices: _powerChoices,
    languages: _languages,
    talentFocuses: _talentFocuses,
    healthRoll: _healthRoll,
    manaRoll: _manaRoll,
  );

  bool get _isInFight => widget.turns?.isFightOn ?? false;

  bool get _canSave => _isComplete && !_dice.isRolling && !_isInFight;

  bool get _canLevelUpOnceMore =>
      _canSave && _level < CharacterLevelService.maxLevel;

  Future<DiceRollResult?> _roll(DiceRoll roll) async {
    try {
      final result = await _dice.roll(roll);

      return mounted ? result : null;
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.unableToRollDice('$error'))),
        );
      }

      return null;
    }
  }

  // The panel adds the attribute to the die, so its total is the gain.
  Future<void> _rollHealth() async {
    if (_dice.isRolling || _healthRoll != null) return;

    final result = await _roll(
      DiceRoll(
        type: DiceRollType.simple1d6roll,
        diceCount: CharacterHealth.diceCount,
        targetDieIndex: 0,
        modifier: CharacterLevelService.attributeValue(
          _character,
          CharacterHealth.attributeName,
        ),
        modifierLabel: context.l10n.health,
      ),
    );

    if (result == null) return;

    setState(() => _healthRoll = result.diceSum);
  }

  Future<void> _rollMana() async {
    if (_dice.isRolling || _manaRoll != null) return;

    final result = await _roll(
      DiceRoll(
        type: DiceRollType.simple1d6roll,
        diceCount: CharacterMana.diceCount,
        targetDieIndex: 0,
        modifier: CharacterLevelService.attributeValue(
          _character,
          CharacterMana.attributeName,
        ),
        modifierLabel: context.l10n.mana,
      ),
    );

    if (result == null) return;

    setState(() => _manaRoll = result.diceSum);
  }

  Character _raised() {
    return CharacterLevelService.levelUp(
      _character,
      attributeName: _attributeName,
      focusId: _focusId,
      powerChoices: _powerChoices,
      languages: _languages,
      talentFocuses: _talentFocuses,
      healthRoll: _healthRoll,
      manaRoll: _manaRoll,
    );
  }

  void _levelUp() {
    if (!_canSave) return;

    final raised = _raised();
    if (_healthKept case final kept? when _pendingLevels.isNotEmpty) {
      final now = widget.character.combat;
      raised.combat
        ..currentHealth += now.currentHealth - kept.current
        ..bonusHealth += now.bonusHealth - kept.bonus;
    }

    Navigator.of(context).pop(raised);
  }

  void _levelUpOnceMore() {
    if (!_canLevelUpOnceMore) return;

    final character = _raised();
    if (_pendingLevels.isEmpty) {
      final combat = _character.combat;
      _healthKept = (current: combat.currentHealth, bonus: combat.bonusHealth);
    }

    setState(() {
      _pendingLevels.add(
        _PendingLevel(
          character: _character,
          attributeName: _attributeName,
          focusId: _focusId,
          powerChoices: _powerChoices,
          languages: _languages,
          talentFocuses: _talentFocuses,
          healthRoll: _healthRoll,
          manaRoll: _manaRoll,
        ),
      );
      _character = character;
      _attributeName = null;
      _focusId = null;
      _powerChoices = const {};
      _languages = const [];
      _talentFocuses = const {};
      _focusTabs.index = _newFocusTab;
      _healthRoll = null;
      _manaRoll = null;
    });

    _attributeAnimations.reset();
  }

  // Returns to the previous level with its choices and rolls. The rolls
  // stay done, so going back cannot reroll them.
  void _goBack() {
    if (_dice.isRolling) return;

    if (_pendingLevels.isEmpty) {
      Navigator.of(context).pop();
      return;
    }

    final previous = _pendingLevels.removeLast();
    final before = _shownAttributes;

    setState(() {
      _character = previous.character;
      _attributeName = previous.attributeName;
      _focusId = previous.focusId;
      _powerChoices = previous.powerChoices;
      _languages = previous.languages;
      _talentFocuses = previous.talentFocuses;
      _showChosenFocusTab();
      _healthRoll = previous.healthRoll;
      _manaRoll = previous.manaRoll;
    });

    // An attribute raised by the advance of the left level blinks red, as
    // when the point is returned. So does the focus of the left level.
    _attributeAnimations.update(before, _shownAttributes);
  }

  Future<void> _openSkinSelection() async {
    if (_dice.isRolling) return;

    final skin = await SkinSelectionScreen.pick(context, _dice.skin);

    if (skin != null) _dice.changeSkin(skin);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    // The system back goes through Back too.
    return PopScope<Character>(
      canPop: _pendingLevels.isEmpty && !_dice.isRolling,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final content = Column(
                      children: [
                        Expanded(child: _buildContent(l10n)),
                        _buildActions(l10n),
                      ],
                    );

                    if (constraints.maxWidth >= 800) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(width: 280, child: _buildAttributesPanel()),
                          const SizedBox(width: 16),
                          Expanded(child: content),
                        ],
                      );
                    }

                    return Column(
                      children: [
                        SizedBox(height: 220, child: _buildAttributesPanel()),
                        const Divider(),
                        Expanded(child: content),
                      ],
                    );
                  },
                ),
              ),
              DicePanel(
                controller: _dice,
                onOpenSkinSelection: _openSkinSelection,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // The attributes as on the creation wizard: read-only and animated when
  // an advance raises one.
  Widget _buildAttributesPanel() {
    return AttributesSection(
      attributes: _shownAttributes,
      readOnly: true,
      animationController: _attributeAnimations,
      info: _character.info,
      onChanged: (_) {},
      onRoll: (_) {},
    );
  }

  Widget _buildContent(AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(l10n),
              const SizedBox(height: 24),
              _buildAdvance(l10n),
              const SizedBox(height: 12),
              _buildFocus(l10n),
              const SizedBox(height: 12),
              ..._buildPowers(l10n),
              CreationBlockPair(
                first: _buildHealth(l10n),
                second: CharacterLevelService.hasMana(_character)
                    ? _buildMana(l10n)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    final name = _character.info.name.trim();
    final theme = Theme.of(context);

    return Column(
      children: [
        const Icon(Icons.emoji_events, size: 48, color: AppColors.celebration),
        const SizedBox(height: 12),
        Text(
          name.isEmpty
              ? l10n.levelUpTitleUnnamed(_level)
              : l10n.levelUpTitle(name, _level),
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.levelUpSubtitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.secondary,
          ),
        ),
      ],
    );
  }

  Widget _buildAdvance(AppLocalizations l10n) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final attributeNames = CharacterLevelService.advanceAttributes(
      _character,
      _level,
    );
    final hasClass = _character.info.characterClassId.isNotEmpty;

    final rule = !hasClass
        ? l10n.levelUpAnyAdvance
        : CharacterLevelService.isPrimaryAdvance(_level)
        ? l10n.levelUpPrimaryAdvance
        : l10n.levelUpSecondaryAdvance;

    final spent = _attributeName;
    final hasTarget = attributeNames.any(
      (name) => CharacterLevelService.canSpendAdvance(_character, _level, name),
    );

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.levelUpAdvanceTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                _AdvancePointsBox(
                  points: spent == null && hasTarget ? 1 : 0,
                  tooltip: l10n.levelUpAdvancePointsTooltip,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(rule),
            const SizedBox(height: 12),
            CreationChoiceStatus(
              isSelected: spent != null || !hasTarget,
              pendingMessage: l10n.levelUpChooseAttribute,
              selectedMessage: spent == null
                  ? l10n.levelUpNoAdvanceTarget
                  : _advanceSpentMessage(l10n, spent, languageCode),
            ),
            const SizedBox(height: 8),
            ...attributeNames.map(
              (name) => _buildAdvanceRow(l10n, name, languageCode),
            ),
          ],
        ),
      ),
    );
  }

  String _advanceSpentMessage(
    AppLocalizations l10n,
    String name,
    String languageCode,
  ) {
    final attribute = getAttributeName(name, languageCode);
    final cost = CharacterLevelService.advanceCost(_character, name);
    final progress =
        CharacterLevelService.advanceProgress(_character, name) + 1;

    if (cost != null && progress >= cost) {
      return l10n.levelUpAttributeChosen(
        attribute,
        CharacterLevelService.attributeValue(_character, name) + 1,
      );
    }

    return l10n.levelUpAdvanceSpent(attribute);
  }

  // The attribute with its progress toward the next rating and the button
  // that spends the point on it, or returns the point spent on it.
  Widget _buildAdvanceRow(
    AppLocalizations l10n,
    String name,
    String languageCode,
  ) {
    final attribute = getAttributeName(name, languageCode);
    final value = CharacterLevelService.attributeValue(_character, name);
    final cost = CharacterLevelService.advanceCost(_character, name);
    final isSpentHere = _attributeName == name;
    final progress =
        CharacterLevelService.advanceProgress(_character, name) +
        (isSpentHere ? 1 : 0);

    final text = cost == null
        ? l10n.levelUpAdvanceMaxRating(attribute, value)
        : l10n.levelUpAdvanceProgress(
            attribute,
            value,
            progress,
            cost,
            value + 1,
          );

    final spentName = _attributeName;

    // Why the button is disabled, or null while it works.
    final String? reason;

    if (_dice.isRolling) {
      reason = l10n.levelUpDiceRollingTooltip;
    } else if (isSpentHere) {
      reason = null;
    } else if (spentName != null) {
      reason = l10n.levelUpAdvanceAlreadySpentTooltip(
        getAttributeName(spentName, languageCode),
      );
    } else if (cost == null) {
      reason = l10n.levelUpAdvanceMaxRatingTooltip(attribute);
    } else {
      reason = null;
    }

    final Widget button = _withReason(
      reason,
      isSpentHere
          ? OutlinedButton(
              key: ValueKey('level-up-unspend-$name'),
              onPressed: reason == null ? _unspendAdvance : null,
              child: Text(l10n.levelUpUnspend),
            )
          : ElevatedButton(
              key: ValueKey('level-up-spend-$name'),
              onPressed: reason == null ? () => _spendAdvance(name) : null,
              child: Text(l10n.levelUpSpend),
            ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontWeight: isSpentHere ? FontWeight.bold : null,
              ),
            ),
          ),
          const SizedBox(width: 12),
          button,
        ],
      ),
    );
  }

  // The level focus: a table of new focuses. From level 11 a tab shows
  // the focuses to improve instead. The status above tells the rule until
  // a focus is chosen in either tab.
  Widget _buildFocus(AppLocalizations l10n) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final hasClass = _character.info.characterClassId.isNotEmpty;
    final isPrimary = CharacterLevelService.isPrimaryAdvance(_level);
    final options = _focusOptions;
    final newOptions = options.where((option) => !option.isImprovement);
    final upgradeOptions = options.where((option) => option.isImprovement);
    final focusId = _focusId;
    final chosen = focusId == null
        ? null
        : CharacterLevelService.focusOption(_character, _level, focusId);

    if (options.isEmpty) {
      return CreationBlockCard(
        title: l10n.levelUpFocusTitle,
        children: [CreationDoneStatus(l10n.levelUpNoFocusTarget)],
      );
    }

    // With both kinds of options the tabs choose the table; otherwise the
    // only kind there is shows without tabs.
    final hasTabs = newOptions.isNotEmpty && upgradeOptions.isNotEmpty;
    final showsUpgrades = hasTabs
        ? _focusTabs.index == _improveFocusTab
        : newOptions.isEmpty;

    final String rule;

    if (hasTabs) {
      rule = !hasClass
          ? l10n.levelUpAnyFocusOrImprove
          : isPrimary
          ? l10n.levelUpPrimaryFocusOrImprove
          : l10n.levelUpSecondaryFocusOrImprove;
    } else if (showsUpgrades) {
      rule = !hasClass
          ? l10n.levelUpUpgradeAnyFocus
          : isPrimary
          ? l10n.levelUpUpgradePrimaryFocus
          : l10n.levelUpUpgradeSecondaryFocus;
    } else {
      rule = !hasClass
          ? l10n.levelUpAnyFocus
          : isPrimary
          ? l10n.levelUpPrimaryFocus
          : l10n.levelUpSecondaryFocus;
    }

    String chosenMessage(LevelUpFocusOption option) {
      final attribute = getAttributeName(option.attributeName, languageCode);
      final focus = getCharacterFocusName(option.focusId, languageCode);

      return option.isImprovement
          ? l10n.levelUpFocusImproved(attribute, focus)
          : l10n.levelUpFocusTaken(attribute, focus);
    }

    return CreationBlockCard(
      title: l10n.levelUpFocusTitle,
      children: [
        CreationChoiceStatus(
          isSelected: chosen != null,
          pendingMessage: rule,
          // The hidden line keeps a text: an empty one is a little taller,
          // so the table would move up once a focus is chosen.
          selectedMessage: chosen == null ? rule : chosenMessage(chosen),
        ),
        const SizedBox(height: 8),
        if (hasTabs) ...[
          TabBar(
            controller: _focusTabs,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: l10n.levelUpNewFocusTab),
              Tab(text: l10n.levelUpImproveFocusTab),
            ],
          ),
          const SizedBox(height: 8),
        ],
        LevelUpFocusTable(
          attributeNames: CharacterLevelService.advanceAttributes(
            _character,
            _level,
          ),
          options: (showsUpgrades ? upgradeOptions : newOptions).toList(),
          selectedFocusId: focusId,
          onChanged: _dice.isRolling ? null : _setFocus,
          disabledTooltip: l10n.levelUpDiceRollingTooltip,
        ),
      ],
    );
  }

  // A card for each class power of the level, with its choice when it has
  // one.
  List<Widget> _buildPowers(AppLocalizations l10n) {
    final powers = _powers;

    if (powers.isEmpty) return const [];

    return [
      Text(
        l10n.levelUpClassPowers,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      const SizedBox(height: 8),
      for (final power in powers) ...[
        _buildPower(l10n, power),
        const SizedBox(height: 12),
      ],
    ];
  }

  Widget _buildPower(AppLocalizations l10n, ClassPower power) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final rank = power.rank;
    final choice = _powerChoices[power.id];
    final base = _preview(beforePowerId: power.id);
    final hasChoice = ClassLevelPowerService.hasChoice(power);
    final hasOptions =
        hasChoice && ClassLevelPowerService.options(base, power).isNotEmpty;

    return Card(
      key: ValueKey('level-up-power-${power.id}'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    getClassPowerName(power.textId, languageCode),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                if (rank != null)
                  Chip(label: Text(getTalentLevelName(rank, languageCode))),
              ],
            ),
            const SizedBox(height: 8),
            Text(getClassPowerDescription(power.textId, languageCode)),
            if (power.type == ClassPowerType.specialization) ...[
              const SizedBox(height: 8),
              Text(
                l10n.levelUpSpecializationPlaceholder,
                style: const TextStyle(color: AppColors.secondary),
              ),
            ],
            if (hasChoice) ...[
              const SizedBox(height: 12),
              CreationChoiceStatus(
                isSelected: choice != null || !hasOptions,
                pendingMessage: l10n.levelUpChoosePowerOption,
                selectedMessage: choice == null
                    ? l10n.levelUpNoPowerOptions
                    : l10n.levelUpPowerOptionChosen(
                        _optionLabel(base, power, choice, languageCode),
                      ),
              ),
              if (_hasChips(power)) ...[
                const SizedBox(height: 12),
                _buildChips(power, base, choice, languageCode),
              ] else if (hasOptions || choice != null) ...[
                const SizedBox(height: 12),
                Center(
                  child: _withReason(
                    _dice.isRolling ? l10n.levelUpDiceRollingTooltip : null,
                    choice == null
                        ? ElevatedButton(
                            key: ValueKey('level-up-choose-${power.id}'),
                            onPressed: _dice.isRolling
                                ? null
                                : () => _pickPowerOption(power),
                            child: Text(
                              power.type == ClassPowerType.spell
                                  ? l10n.levelUpChooseSpell
                                  : l10n.levelUpChoosePower,
                            ),
                          )
                        : OutlinedButton(
                            key: ValueKey('level-up-return-${power.id}'),
                            onPressed: _dice.isRolling
                                ? null
                                : () => _returnPowerOption(power),
                            child: Text(l10n.levelUpUnspend),
                          ),
                  ),
                ),
              ],
              if (power.type == ClassPowerType.talent &&
                  choice == TalentLanguageService.linguisticsId &&
                  _requiredLanguageCount > 0) ...[
                const SizedBox(height: 16),
                TalentLanguagePicker(
                  count: _requiredLanguageCount,
                  knownLanguages: TalentLanguageService.knownLanguages(
                    _character,
                  ),
                  selectedLanguages: _languages,
                  onChanged: _dice.isRolling
                      ? null
                      : (languages) => setState(() => _languages = languages),
                  disabledTooltip: l10n.levelUpDiceRollingTooltip,
                ),
              ],
              if (power.type == ClassPowerType.talent &&
                  choice != null &&
                  TalentFocusService.missingCount(_preview(), choice) > 0) ...[
                const SizedBox(height: 16),
                TalentFocusPicker(
                  character: _preview(),
                  talentId: choice,
                  selectedFocusIds: _talentFocuses[choice] ?? const [],
                  onChanged: _dice.isRolling
                      ? null
                      : (focusIds) => setState(
                          () => _talentFocuses = {
                            ..._talentFocuses,
                            choice: focusIds,
                          },
                        ),
                  disabledTooltip: l10n.levelUpDiceRollingTooltip,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  // Focuses and weapon groups are chosen with chips, as on the Class step.
  static bool _hasChips(ClassPower power) {
    return power.type == ClassPowerType.focus ||
        power.type == ClassPowerType.weaponGroup;
  }

  // Every option of the power as a chip: all of its focuses or every
  // weapon group. One the character has, or the level focus took, is
  // disabled. A tap on the chosen chip returns it.
  Widget _buildChips(
    ClassPower power,
    Character base,
    String? choice,
    String languageCode,
  ) {
    final onChanged = _dice.isRolling
        ? null
        : (String option) =>
              _setPowerChoice(power, option == choice ? null : option);

    if (power.type == ClassPowerType.weaponGroup) {
      return WeaponGroupChips(
        groups: WeaponGroup.values,
        knownGroups: base.weaponGroups.toSet(),
        selectedGroups: {if (choice != null) WeaponGroup.values.byName(choice)},
        onToggle: onChanged == null ? null : (group) => onChanged(group.name),
        keyPrefix: 'level-up-option-',
        disabledTooltip: context.l10n.levelUpDiceRollingTooltip,
      );
    }

    final options = ClassLevelPowerService.options(base, power);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: power.selectionOptions.map((option) {
        final isSelected = option == choice;
        final isEnabled =
            onChanged != null && (isSelected || options.contains(option));

        // A focus the character has, or took as the focus of the level,
        // shows checked, as a known weapon group.
        final isOwned = !isSelected && !options.contains(option);
        final String? reason;

        if (_dice.isRolling) {
          reason = context.l10n.levelUpDiceRollingTooltip;
        } else if (!isOwned) {
          reason = null;
        } else if (_focusId == option) {
          reason = context.l10n.levelUpFocusTakenAsLevelFocusTooltip;
        } else {
          reason = context.l10n.levelUpFocusOwnedTooltip;
        }

        return _withReason(
          reason,
          FilterChip(
            key: ValueKey('level-up-option-$option'),
            label: Text(_optionLabel(base, power, option, languageCode)),
            selected: isSelected || isOwned,
            onSelected: isEnabled ? (_) => onChanged(option) : null,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildHealth(AppLocalizations l10n) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final attribute = getAttributeName(
      CharacterHealth.attributeName,
      languageCode,
    );
    final constitution = CharacterLevelService.attributeValue(
      _character,
      CharacterHealth.attributeName,
    );

    final currentHealth = _character.combat.maxHealth;

    if (!CharacterLevelService.hasHealthRoll(_level)) {
      return CreationBlockCard(
        title: l10n.health,
        children: [
          Text('$attribute ($constitution)'),
          const SizedBox(height: 8),
          _TotalFormula(
            l10n.levelUpHealthTotal(
              '$currentHealth',
              '$constitution',
              '${currentHealth + constitution}',
            ),
          ),
          const SizedBox(height: 12),
          CreationDoneStatus(
            '${l10n.levelUpHealthNoRoll} '
            '${l10n.levelUpHealthGained(constitution)}',
          ),
        ],
      );
    }

    final roll = _healthRoll;
    final gain = roll == null
        ? null
        : CharacterLevelService.healthGain(_character, _level, roll);

    return _buildRolledBlock(
      title: l10n.health,
      formula: roll == null
          ? '$attribute ($constitution) + $_diceLabel'
          : '$attribute ($constitution) + $_diceLabel ($roll)',
      total: l10n.levelUpHealthTotal(
        '$currentHealth',
        gain?.toString() ?? _unknown,
        gain == null ? _unknown : '${currentHealth + gain}',
      ),
      subject: l10n.levelUpHealthSubject,
      isRolled: roll != null,
      onRoll: _rollHealth,
      pendingMessage: l10n.levelUpRollHealth(_diceLabel),
      selectedMessage: l10n.levelUpHealthGained(
        CharacterLevelService.healthGain(_character, _level, roll),
      ),
    );
  }

  Widget _buildMana(AppLocalizations l10n) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final attribute = getAttributeName(
      CharacterMana.attributeName,
      languageCode,
    );
    final magic = CharacterLevelService.attributeValue(
      _character,
      CharacterMana.attributeName,
    );
    final roll = _manaRoll;
    final gain = roll == null
        ? null
        : CharacterLevelService.manaGain(_character, roll);
    final currentMana = _character.combat.maxMana;

    return _buildRolledBlock(
      title: l10n.mana,
      formula: roll == null
          ? '$attribute ($magic) + $_diceLabel'
          : '$attribute ($magic) + $_diceLabel ($roll)',
      total: currentMana == null
          ? null
          : l10n.levelUpManaTotal(
              '$currentMana',
              gain?.toString() ?? _unknown,
              gain == null ? _unknown : '${currentMana + gain}',
            ),
      subject: l10n.levelUpManaSubject,
      isRolled: roll != null,
      onRoll: _rollMana,
      pendingMessage: l10n.levelUpRollMana(_diceLabel),
      selectedMessage: l10n.levelUpManaGained(
        roll == null ? 0 : CharacterLevelService.manaGain(_character, roll),
      ),
    );
  }

  Widget _buildRolledBlock({
    required String title,
    required String formula,
    String? total,
    required String subject,
    required bool isRolled,
    required VoidCallback onRoll,
    required String pendingMessage,
    required String selectedMessage,
  }) {
    return CreationBlockCard(
      title: title,
      children: [
        Text(formula),
        if (total != null) ...[const SizedBox(height: 8), _TotalFormula(total)],
        const SizedBox(height: 12),
        CreationChoiceStatus(
          isSelected: isRolled,
          pendingMessage: pendingMessage,
          selectedMessage: selectedMessage,
        ),
        const SizedBox(height: 12),
        Center(
          child: DiceRollButton(
            diceCount: 1,
            subject: subject,
            isRolling: _dice.isRolling,
            isRolled: isRolled,
            onPressed: onRoll,
          ),
        ),
      ],
    );
  }

  // What the level still needs, as the player reads it, in the order of
  // the screen. Empty once every choice is made.
  List<String> _missingChoices(AppLocalizations l10n) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final missing = <String>[];

    final canSpend = CharacterLevelService.advanceAttributes(_character, _level)
        .any(
          (name) =>
              CharacterLevelService.canSpendAdvance(_character, _level, name),
        );

    if (_attributeName == null && canSpend) {
      missing.add(l10n.levelUpTodoAdvance);
    }

    if (_focusId == null && _focusOptions.isNotEmpty) {
      missing.add(l10n.levelUpTodoFocus);
    }

    for (final power in _powers) {
      final base = _preview(beforePowerId: power.id);

      if (!ClassLevelPowerService.isChoiceValid(
        base,
        power,
        _powerChoices[power.id],
      )) {
        missing.add(
          l10n.levelUpTodoPower(getClassPowerName(power.textId, languageCode)),
        );
      }
    }

    final languageCount = _requiredLanguageCount;

    if (_languages.length < languageCount) {
      missing.add(l10n.levelUpTodoLanguages(languageCount));
    }

    final preview = _preview();

    for (final talentId in CharacterLevelService.chosenTalents(
      _character,
      _level,
      _powerChoices,
    )) {
      final count = TalentFocusService.missingCount(preview, talentId);

      if ((_talentFocuses[talentId]?.length ?? 0) < count) {
        missing.add(
          l10n.talentFocusesMissing(
            count,
            getTalentName('talent.$talentId.name', languageCode),
          ),
        );
      }
    }

    if (CharacterLevelService.hasHealthRoll(_level) && _healthRoll == null) {
      missing.add(l10n.levelUpTodoHealth);
    }

    if (CharacterLevelService.hasMana(_character) && _manaRoll == null) {
      missing.add(l10n.levelUpTodoMana);
    }

    return missing;
  }

  Widget _buildActions(AppLocalizations l10n) {
    final missing = _missingChoices(l10n);
    final stillToDo = missing.isEmpty
        ? null
        : l10n.levelUpStillToDo(missing.join(', '));

    // Why Level up is disabled, or null while it works.
    final saveReason = _dice.isRolling
        ? l10n.levelUpDiceRollingTooltip
        : _isInFight
        ? l10n.levelUpInFightTooltip
        : stillToDo;

    final buttons = Row(
      children: [
        _withReason(
          _dice.isRolling ? l10n.levelUpDiceRollingTooltip : null,
          OutlinedButton(
            onPressed: _dice.isRolling ? null : _goBack,
            child: Text(l10n.back),
          ),
        ),
        const Spacer(),
        if (_level < CharacterLevelService.maxLevel) ...[
          _withReason(
            saveReason,
            OutlinedButton(
              onPressed: _canLevelUpOnceMore ? _levelUpOnceMore : null,
              child: Text(l10n.levelUpOnceMore),
            ),
          ),
          const SizedBox(width: 12),
        ],
        _withReason(
          saveReason,
          ElevatedButton(
            onPressed: _canSave ? _levelUp : null,
            child: Text(l10n.levelUpConfirm),
          ),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // The label tells what blocks Level up, even when the card with
          // the missing choice is scrolled out of sight.
          if (stillToDo != null) ...[
            Text(
              stillToDo,
              key: const ValueKey('level-up-still-to-do'),
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: AppColors.warning,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
          ],
          buttons,
        ],
      ),
    );
  }

  // Shows why the control is disabled on hover. A null reason leaves the
  // control as it is.
  Widget _withReason(String? reason, Widget child) {
    if (reason == null) return child;

    return Tooltip(message: reason, child: child);
  }
}

// Options of a class power. A tap returns the option.
class _OptionDialog extends StatelessWidget {
  final String title;

  // Labels by option.
  final Map<String, String> options;

  // With a character the options are talents and show as chips, along with
  // the talents whose requirements the character does not meet. Each shows
  // the rank it gains.
  final Character? character;
  final List<String> unavailableTalentIds;
  final Map<String, TalentLevel> gainableLevels;

  const _OptionDialog({
    required this.title,
    required this.options,
    this.character,
    this.unavailableTalentIds = const [],
    this.gainableLevels = const {},
  });

  @override
  Widget build(BuildContext context) {
    final character = this.character;

    return AlertDialog(
      title: Text(title),
      contentPadding: character == null
          ? const EdgeInsets.symmetric(vertical: 8)
          : const EdgeInsets.fromLTRB(24, 16, 24, 8),
      content: SizedBox(
        width: 420,
        child: character == null
            ? ListView(
                shrinkWrap: true,
                children: [
                  for (final entry in options.entries)
                    ListTile(
                      key: ValueKey('level-up-option-${entry.key}'),
                      dense: true,
                      title: Text(entry.value),
                      onTap: () => Navigator.of(context).pop(entry.key),
                    ),
                ],
              )
            : SingleChildScrollView(
                child: TalentChips(
                  character: character,
                  talents: character.talents,
                  talentIds: [...options.keys, ...unavailableTalentIds],
                  unavailableIds: unavailableTalentIds.toSet(),
                  gainableLevels: gainableLevels,
                  onSelected: (talentId) => Navigator.of(context).pop(talentId),
                  keyPrefix: 'level-up-option-',
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
      ],
    );
  }
}

// Spells a spell power can take: the spell tree with the details of the
// viewed spell. Spells in the grimoire and the ones the character cannot
// learn yet are shown greyed out; the branches of the spells in the
// grimoire open unfolded. Choose returns the
// viewed spell.
class _SpellChoiceDialog extends StatefulWidget {
  final String title;

  // The character the power chooses for.
  final Character character;
  final Set<String> learnableSpellIds;

  const _SpellChoiceDialog({
    required this.title,
    required this.character,
    required this.learnableSpellIds,
  });

  @override
  State<_SpellChoiceDialog> createState() => _SpellChoiceDialogState();
}

class _SpellChoiceDialogState extends State<_SpellChoiceDialog> {
  String? _viewedSpellId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewedSpellId = _viewedSpellId;
    final canChoose =
        viewedSpellId != null &&
        widget.learnableSpellIds.contains(viewedSpellId);

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SpellListDetails.tree(
                  character: widget.character,
                  dimKnownSpells: true,
                  expandKnownSpells: true,
                  viewedSpellId: viewedSpellId,
                  onViewSpell: (spellId) {
                    setState(() => _viewedSpellId = spellId);
                  },
                  actionBuilder: (spell) =>
                      widget.learnableSpellIds.contains(spell.id)
                      ? const SizedBox.shrink()
                      : Text(
                          l10n.spellInGrimoire,
                          style: const TextStyle(color: AppColors.secondary),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    key: const ValueKey('level-up-spell-choose'),
                    onPressed: canChoose
                        ? () => Navigator.of(context).pop(viewedSpellId)
                        : null,
                    child: Text(l10n.levelUpChoosePower),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
