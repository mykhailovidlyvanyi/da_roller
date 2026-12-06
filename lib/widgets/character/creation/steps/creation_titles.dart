//lib/widgets/character/creation/steps/creation_titles.dart

import 'package:material_ui/material_ui.dart';

// Heading levels of the creation steps:
// CreationDetailsTitle (22) names the selected option,
// CreationSectionTitle (18) heads a section of a step.
// Cards inside a section use bold 16 for their own titles.

// Name of the selected option at the top of the details column.
class CreationDetailsTitle extends StatelessWidget {
  final String text;

  const CreationDetailsTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
    );
  }
}

// Heading of a section within a creation step.
class CreationSectionTitle extends StatelessWidget {
  final String text;

  const CreationSectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }
}
