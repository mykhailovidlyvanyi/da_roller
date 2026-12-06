//lib/widgets/character/creation/steps/creation_blocks.dart

import 'package:material_ui/material_ui.dart';

// Card of one block of a creation step, titled in bold 16.
// CreationBlockPair sets the gaps, so the card has no margin of its own.
class CreationBlockCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const CreationBlockCard({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}

// Two blocks side by side in equal columns of the same height.
// A missing block leaves the other one the full width, and on narrow
// widths the blocks are stacked one under the other.
class CreationBlockPair extends StatelessWidget {
  static const double spacing = 12;
  static const double twoColumnMinWidth = 480;

  final Widget? first;
  final Widget? second;

  const CreationBlockPair({super.key, this.first, this.second});

  @override
  Widget build(BuildContext context) {
    final blocks = [?first, ?second];

    if (blocks.isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (blocks.length == 1 || constraints.maxWidth < twoColumnMinWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < blocks.length; i++) ...[
                if (i > 0) const SizedBox(height: spacing),
                blocks[i],
              ],
            ],
          );
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: blocks[0]),
              const SizedBox(width: spacing),
              Expanded(child: blocks[1]),
            ],
          ),
        );
      },
    );
  }
}
