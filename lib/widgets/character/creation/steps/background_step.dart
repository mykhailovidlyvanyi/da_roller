//lib/widgets/character/creation/steps/background_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/backgrounds.dart';
import 'package:da_roller/models/character/character_background.dart';

class BackgroundStep extends StatelessWidget {
  final String selectedRace;
  final String selectedBackground;
  final String selectedAdditionalBenefit;

  final ValueChanged<String> onSelectBackground;
  final ValueChanged<String> onSelectAdditionalBenefit;

  const BackgroundStep({
    super.key,
    required this.selectedRace,
    required this.selectedBackground,
    required this.selectedAdditionalBenefit,
    required this.onSelectBackground,
    required this.onSelectAdditionalBenefit,
  });

  List<CharacterBackground> get _availableBackgrounds {
    return backgrounds
        .where((background) => background.isAvailableForRace(selectedRace))
        .toList();
  }

  CharacterBackground? get _currentBackground {
    for (final background in _availableBackgrounds) {
      if (background.name == selectedBackground) {
        return background;
      }
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final availableBackgrounds = _availableBackgrounds;
    final currentBackground = _currentBackground;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 700;

        final backgroundList = _buildBackgroundList(availableBackgrounds);

        final details = currentBackground == null
            ? _buildPlaceholder()
            : _buildBackgroundDetails(currentBackground);

        if (isNarrow) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [backgroundList, const Divider(), details],
            ),
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 2,
              child: SingleChildScrollView(
                child: backgroundList,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 7,
              child: SingleChildScrollView(
                child: details,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBackgroundList(List<CharacterBackground> availableBackgrounds) {
    if (availableBackgrounds.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No backgrounds available for this race.'),
        ),
      );
    }

    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: availableBackgrounds.map((background) {
        final isSelected = selectedBackground == background.name;

        return ListTile(
          title: Text(background.name),
          selected: isSelected,
          trailing: isSelected ? const Icon(Icons.check) : null,
          onTap: () => onSelectBackground(background.name),
        );
      }).toList(),
    );
  }

  Widget _buildPlaceholder() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book_outlined, size: 48),
            SizedBox(height: 16),
            Text('Choose a background', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text(
              'Select a background from the list to see '
              'its description and benefits.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundDetails(CharacterBackground background) {
    final benefits = background.getBenefitsForRace(selectedRace);

    final additionalBenefits = background.getPossibleAdditionalBenefitsForRace(
      selectedRace,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          background.name,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        const Text(
          'Description',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(background.description),

        const SizedBox(height: 24),

        const Text('Benefits', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),

        if (benefits.isEmpty)
          const Text('No guaranteed benefits.')
        else
          ...benefits.map(
            (benefit) => ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: const Icon(Icons.check_circle_outline),
              title: Text(benefit),
            ),
          ),

        const SizedBox(height: 24),

        const Text(
          'Possible additional benefits',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text('Choose one benefit.'),

        const SizedBox(height: 8),

        if (additionalBenefits.isEmpty)
          const Text('No additional benefits available.')
        else
          ...additionalBenefits.map((benefit) {
            final isSelected = selectedAdditionalBenefit == benefit;

            return ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(benefit),
              selected: isSelected,
              leading: Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
              ),
              onTap: () => onSelectAdditionalBenefit(benefit),
            );
          }),
      ],
    );
  }
}
