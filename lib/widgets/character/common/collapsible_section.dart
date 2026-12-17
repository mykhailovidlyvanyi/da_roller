//lib/widgets/character/common/collapsible_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/character/common/section_title.dart';

// A sheet section whose title folds and unfolds the content under it.
// Folded content keeps its state, so text being typed is not lost.
class CollapsibleSection extends StatefulWidget {
  final String title;
  final String? subtitle;

  // Space between the title and the content.
  final double gap;
  final bool initiallyExpanded;
  final Widget child;

  const CollapsibleSection({
    super.key,
    required this.title,
    this.subtitle,
    this.gap = 12,
    this.initiallyExpanded = true,
    required this.child,
  });

  @override
  State<CollapsibleSection> createState() => _CollapsibleSectionState();
}

class _CollapsibleSectionState extends State<CollapsibleSection> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: widget.title,
          subtitle: widget.subtitle,
          expanded: _expanded,
          onToggle: () => setState(() => _expanded = !_expanded),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topLeft,
          child: Visibility(
            visible: _expanded,
            maintainState: true,
            child: Padding(
              padding: EdgeInsets.only(top: widget.gap),
              child: widget.child,
            ),
          ),
        ),
      ],
    );
  }
}
