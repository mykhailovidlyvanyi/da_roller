//lib/widgets/character/creation/steps/gender_step.dart

import 'package:material_ui/material_ui.dart';

class GenderStep extends StatelessWidget {
  final String selectedGender;
  final ValueChanged<String> onSelectGender;

  const GenderStep({
    super.key,
    required this.selectedGender,
    required this.onSelectGender,
  });

  static const List<String> _genders = ['Male', 'Female'];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Choose your character\'s gender.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ..._genders.map((gender) {
              final isSelected = selectedGender == gender;

              return ListTile(
                title: Text(gender),
                selected: isSelected,
                leading: Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                onTap: () => onSelectGender(gender),
              );
            }),
          ],
        ),
      ),
    );
  }
}
