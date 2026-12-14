//lib/widgets/character/common/described_chip.dart

import 'package:material_ui/material_ui.dart';

// A chip whose tooltip shows a title and a description: a hover, or a long
// press on touch screens, opens it. Styled like the talent chips.
class DescribedChip extends StatelessWidget {
  final String label;
  final String title;
  final String description;

  const DescribedChip({
    super.key,
    required this.label,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Tooltip(
      richMessage: TextSpan(
        children: [
          TextSpan(
            text: title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          if (description.isNotEmpty) TextSpan(text: '\n$description'),
        ],
      ),
      constraints: const BoxConstraints(maxWidth: 420),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.outlineVariant),
      ),
      textStyle: TextStyle(color: colors.onSurface, fontSize: 13),
      waitDuration: const Duration(milliseconds: 300),
      child: Chip(label: Text(label)),
    );
  }
}
