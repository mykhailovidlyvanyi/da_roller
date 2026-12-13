//lib/widgets/character/creation/steps/creation_status.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

// Status lines of the creation steps: an orange line tells what has to
// be done next, a green check tells that it is done.

// Icon and message of a status line. The icon is as tall as a line of
// text, so the line keeps its height whatever the icon.
class _CreationStatusLine extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String message;
  final Color? textColor;

  const _CreationStatusLine({
    required this.icon,
    required this.iconColor,
    required this.message,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            message,
            style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

// Orange icon with a message: tells what has to be done next.
class CreationPendingStatus extends StatelessWidget {
  final String message;

  const CreationPendingStatus(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return _CreationStatusLine(
      icon: Icons.error_outline,
      iconColor: AppColors.warning,
      textColor: AppColors.warning,
      message: message,
    );
  }
}

// Green check with a message, shown once a required step is done.
class CreationDoneStatus extends StatelessWidget {
  final String message;

  const CreationDoneStatus(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return _CreationStatusLine(
      icon: Icons.check_circle,
      iconColor: AppColors.success,
      message: message,
    );
  }
}

// Shows one of the status lines. All lines are laid out one over the
// other and only one is visible, so the status always takes the height
// of the tallest line and the content below does not jump when the
// status changes.
class CreationStatusStack extends StatelessWidget {
  final List<Widget> lines;
  final int shownIndex;

  const CreationStatusStack({
    super.key,
    required this.lines,
    required this.shownIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        for (var i = 0; i < lines.length; i++)
          Visibility(
            visible: i == shownIndex,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: lines[i],
          ),
      ],
    );
  }
}

// Status of a required choice, shown above its control: an orange call
// to choose until a value is selected, then a green check.
class CreationChoiceStatus extends StatelessWidget {
  final bool isSelected;
  final String pendingMessage;
  final String selectedMessage;

  const CreationChoiceStatus({
    super.key,
    required this.isSelected,
    required this.pendingMessage,
    required this.selectedMessage,
  });

  @override
  Widget build(BuildContext context) {
    return CreationStatusStack(
      lines: [
        CreationPendingStatus(pendingMessage),
        CreationDoneStatus(selectedMessage),
      ],
      shownIndex: isSelected ? 1 : 0,
    );
  }
}
