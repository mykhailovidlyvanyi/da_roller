//lib/widgets/character/creation/steps/creation_list_details_layout.dart

import 'package:material_ui/material_ui.dart';

// Layout of the creation steps that pick one option from a list:
// the list on the left and details of the selection on the right.
// On narrow screens the details are shown below the list.
class CreationListDetailsLayout extends StatelessWidget {
  static const double narrowBreakpoint = 700;

  final Widget list;
  final Widget details;

  const CreationListDetailsLayout({
    super.key,
    required this.list,
    required this.details,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < narrowBreakpoint) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                list,
                const Divider(),
                Padding(padding: const EdgeInsets.all(16), child: details),
              ],
            ),
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 2, child: SingleChildScrollView(child: list)),
            const SizedBox(width: 16),
            Expanded(
              flex: 7,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(0, 16, 16, 16),
                child: details,
              ),
            ),
          ],
        );
      },
    );
  }
}

// Shown in the details column while nothing is selected.
class CreationSelectionPlaceholder extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const CreationSelectionPlaceholder({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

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
