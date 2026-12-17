//lib/widgets/character/character_info/biography_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_info.dart';

import 'package:da_roller/widgets/character/character_info/character_field.dart';
import 'package:da_roller/widgets/character/character_info/character_toggle_field.dart';

// What the player rarely needs in play: the looks, goals and relationships
// of the character, and the switches for Grey Warden and Tranquil.
class BiographySection extends StatefulWidget {
  final CharacterInfo info;
  final ValueChanged<CharacterInfo> onChanged;

  const BiographySection({
    super.key,
    required this.info,
    required this.onChanged,
  });

  @override
  State<BiographySection> createState() => _BiographySectionState();
}

class _BiographySectionState extends State<BiographySection> {
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _appearanceController = TextEditingController();
  final _goalsController = TextEditingController();
  final _relationshipsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _syncControllers();
  }

  @override
  void didUpdateWidget(covariant BiographySection oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncControllers();
  }

  void _syncControllers() {
    final info = widget.info;

    for (final (controller, text) in [
      (_ageController, info.age),
      (_weightController, info.weight),
      (_heightController, info.height),
      (_appearanceController, info.appearance),
      (_goalsController, info.goals),
      (_relationshipsController, info.relationships),
    ]) {
      // Setting the same text would move the cursor.
      if (controller.text != text) controller.text = text;
    }
  }

  @override
  void dispose() {
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _appearanceController.dispose();
    _goalsController.dispose();
    _relationshipsController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    final onChanged = widget.onChanged;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: CharacterField(
                label: l10n.ageLabel.toUpperCase(),
                controller: _ageController,
                hint: l10n.ageLabel,
                keyboardType: TextInputType.number,
                onChanged: (value) => onChanged(info.copyWith(age: value)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CharacterField(
                label: l10n.weightLabel.toUpperCase(),
                controller: _weightController,
                hint: l10n.weightLabel,
                keyboardType: TextInputType.number,
                onChanged: (value) => onChanged(info.copyWith(weight: value)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CharacterField(
                label: l10n.heightLabel.toUpperCase(),
                controller: _heightController,
                hint: l10n.heightLabel,
                keyboardType: TextInputType.number,
                onChanged: (value) => onChanged(info.copyWith(height: value)),
              ),
            ),
            const SizedBox(width: 12),
            // Grey Warden and Tranquil happen in play, so the player switches
            // them.
            CharacterToggleField(
              key: const ValueKey('character-grey-warden'),
              label: l10n.greyWarden.toUpperCase(),
              value: info.isGreyWarden,
              onChanged: (value) =>
                  onChanged(info.copyWith(isGreyWarden: value)),
            ),
            const SizedBox(width: 12),
            CharacterToggleField(
              key: const ValueKey('character-tranquil'),
              label: l10n.tranquil.toUpperCase(),
              value: info.isTranquil,
              onChanged: (value) => onChanged(info.copyWith(isTranquil: value)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        CharacterField(
          key: const ValueKey('character-appearance'),
          label: l10n.appearanceLabel.toUpperCase(),
          controller: _appearanceController,
          hint: l10n.characterAppearanceHint,
          maxLines: null,
          onChanged: (value) => onChanged(info.copyWith(appearance: value)),
        ),
        const SizedBox(height: 16),
        CharacterField(
          key: const ValueKey('character-goals'),
          label: l10n.goalsLabel.toUpperCase(),
          controller: _goalsController,
          hint: l10n.goalsHint,
          maxLines: null,
          onChanged: (value) => onChanged(info.copyWith(goals: value)),
        ),
        const SizedBox(height: 16),
        CharacterField(
          key: const ValueKey('character-relationships'),
          label: l10n.relationshipsLabel.toUpperCase(),
          controller: _relationshipsController,
          hint: l10n.relationshipsHint,
          maxLines: null,
          onChanged: (value) => onChanged(info.copyWith(relationships: value)),
        ),
      ],
    );
  }
}
