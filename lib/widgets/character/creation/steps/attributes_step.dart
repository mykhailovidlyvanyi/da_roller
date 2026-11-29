//lib/widgets/character/creation/steps/attributes_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character.dart';

class AttributesStep extends StatelessWidget {
  final Character character;
  final bool isRolling;
  final ValueChanged<int> onRollAttribute;

  const AttributesStep({
    super.key,
    required this.character,
    required this.isRolling,
    required this.onRollAttribute,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: character.attributes.length,
      itemBuilder: (context, index) {
        final attribute = character.attributes[index];

        return ListTile(
          title: Text(attribute.name),
          subtitle: attribute.focus.isEmpty ? null : Text(attribute.focus),
          trailing: attribute.isRolled
              ? Text(
                  attribute.value.toString(),
                  style: Theme.of(context).textTheme.titleLarge,
                )
              : IconButton(
                  onPressed: isRolling ? null : () => onRollAttribute(index),
                  icon: const Text('🎲'),
                  tooltip: 'Roll ${attribute.name}',
                ),
        );
      },
    );
  }
}
