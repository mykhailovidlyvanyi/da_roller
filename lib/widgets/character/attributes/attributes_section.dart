//lib/widgets/character/attributes/attributes_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/roll_effect.dart';
import 'package:da_roller/services/target_test_service.dart';
import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/widgets/character/attributes/attribute_animation_controller.dart';
import 'package:da_roller/widgets/character/attributes/attribute_card.dart';
import 'package:da_roller/widgets/character/common/section_title.dart';

class AttributesSection extends StatelessWidget {
  final List<CharacterAttribute> attributes;
  final ValueChanged<List<CharacterAttribute>> onChanged;
  final ValueChanged<DiceRoll> onRoll;
  final bool readOnly;

  /// Whether taps roll attribute and focus tests: a dying character cannot.
  final bool canRoll;
  final AttributeAnimationController? animationController;
  final CharacterInfo? info;

  /// Armour penalty taken off Dexterity tests (see ArmorPenaltyService).
  final int dexterityPenalty;

  /// What the effects of actions add to every test. Only shown here.
  final List<RollEffect> testEffects;

  // What the tests against the hero ask them to roll.
  final TestHighlight testHighlight;

  // Folds the column into the narrow attributes panel. Null hides the
  // arrow.
  final VoidCallback? onFold;

  const AttributesSection({
    super.key,
    required this.attributes,
    required this.onChanged,
    required this.onRoll,
    this.readOnly = false,
    this.canRoll = true,
    this.animationController,
    this.info,
    this.dexterityPenalty = 0,
    this.testEffects = const [],
    this.testHighlight = TestHighlight.none,
    this.onFold,
  });

  void _updateAttribute(int index, CharacterAttribute updatedAttribute) {
    final updatedAttributes = [...attributes];
    updatedAttributes[index] = updatedAttribute;

    onChanged(updatedAttributes);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 0, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SectionTitle(
                  title: context.l10n.attributes.toUpperCase(),
                  subtitle: context.l10n.characterAbilities,
                ),
              ),
              if (onFold != null)
                IconButton(
                  onPressed: onFold,
                  tooltip: context.l10n.collapse,
                  icon: const Icon(
                    Icons.keyboard_arrow_left,
                    color: AppColors.muted,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 180),
              itemCount: attributes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final attribute = attributes[index];

                return AttributeCard(
                  key: ValueKey(attribute.name),
                  attribute: attribute,
                  readOnly: readOnly,
                  canRoll: canRoll,
                  animationController: animationController,
                  info: info,
                  rollPenalty: attribute.name == 'DEXTERITY'
                      ? dexterityPenalty
                      : 0,
                  testEffects: testEffects,
                  testHighlight: testHighlight,
                  onChanged: readOnly
                      ? (_) {}
                      : (updatedAttribute) {
                          _updateAttribute(index, updatedAttribute);
                        },
                  onRoll: readOnly ? (_) {} : onRoll,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
