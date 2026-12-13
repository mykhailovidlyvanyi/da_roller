//lib/widgets/character/creation/character_creation_stepper.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/data/l10n/character_creation_step/character_creation_step_name_translations.dart';
import 'package:da_roller/models/character/character_creation_steps.dart';

class CharacterCreationStepper extends StatelessWidget {
  final List<CharacterCreationStep> steps;
  final CharacterCreationStep currentStep;
  final bool Function(CharacterCreationStep step) isStepCompleted;
  static const Color _completedColor = AppColors.success;

  const CharacterCreationStepper({
    super.key,
    required this.steps,
    required this.currentStep,
    required this.isStepCompleted,
  });

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) return const SizedBox.shrink();

    final currentIndex = steps.indexOf(currentStep);
    final languageCode = Localizations.localeOf(context).languageCode;

    return LayoutBuilder(
      builder: (context, constraints) {
        final stepWidth = constraints.maxWidth / steps.length;
        final isCompact = stepWidth < 65;

        final circleSize = isCompact ? 22.0 : 28.0;
        final lineHeight = 2.0;
        final spacing = isCompact ? 4.0 : 6.0;
        final fontSize = isCompact ? 8.0 : 11.0;

        return Column(
          children: [
            SizedBox(
              height: circleSize,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: stepWidth / 2,
                    right: stepWidth / 2,
                    child: Container(
                      height: lineHeight,
                      decoration: BoxDecoration(
                        color: AppColors.muted,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
                  Positioned(
                    left: stepWidth / 2,
                    right: stepWidth / 2,
                    child: FractionallySizedBox(
                      widthFactor: steps.length > 1
                          ? currentIndex / (steps.length - 1)
                          : 0,
                      alignment: Alignment.centerLeft,
                      child: Container(
                        height: lineHeight,
                        decoration: BoxDecoration(
                          color: _completedColor,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < steps.length; i++)
                        SizedBox(
                          width: stepWidth,
                          child: Center(
                            child: _buildCircle(
                              context,
                              i,
                              circleSize,
                              fontSize,
                              currentIndex,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: spacing),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < steps.length; i++)
                  SizedBox(
                    width: stepWidth,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1),
                      child: Text(
                        getCharacterCreationStepName(steps[i], languageCode),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: fontSize,
                          fontWeight: i == currentIndex
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: _getStepColor(context, i, currentIndex),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildCircle(
    BuildContext context,
    int index,
    double size,
    double fontSize,
    int currentIndex,
  ) {
    final color = _getStepColor(context, index, currentIndex);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      alignment: Alignment.center,
      child: Text(
        '${index + 1}',
        style: TextStyle(
          color: AppColors.foreground,
          fontWeight: FontWeight.bold,
          fontSize: fontSize,
        ),
      ),
    );
  }

  Color _getStepColor(BuildContext context, int index, int currentIndex) {
    if (index == currentIndex) {
      return Theme.of(context).colorScheme.primary;
    }

    if (isStepCompleted(steps[index])) {
      return _completedColor;
    }

    return AppColors.muted;
  }
}
