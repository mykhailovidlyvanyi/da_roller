//lib/widgets/character/character_info/character_name_title.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/widgets/character/common/section_title.dart';

// The character name as the title of the hero block. The pencil next to it
// opens the field that changes the name.
class CharacterNameTitle extends StatefulWidget {
  final String name;
  final ValueChanged<String> onChanged;

  const CharacterNameTitle({
    super.key,
    required this.name,
    required this.onChanged,
  });

  @override
  State<CharacterNameTitle> createState() => _CharacterNameTitleState();
}

class _CharacterNameTitleState extends State<CharacterNameTitle> {
  final _controller = TextEditingController();

  bool _isEditing = false;

  void _startEditing() {
    _controller.text = widget.name;
    setState(() => _isEditing = true);
  }

  void _stopEditing() => setState(() => _isEditing = false);

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  Widget _button({
    required Key key,
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      key: key,
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, color: AppColors.muted, size: 16),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (_isEditing) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: TextField(
                key: const ValueKey('character-name-field'),
                controller: _controller,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: l10n.nameHint,
                  hintStyle: const TextStyle(color: AppColors.disabled),
                  contentPadding: const EdgeInsets.symmetric(vertical: 6),
                ),
                onChanged: widget.onChanged,
                onSubmitted: (_) => _stopEditing(),
                onTapOutside: (_) => _stopEditing(),
              ),
            ),
          ),
          const SizedBox(width: 4),
          // In the tap region of the field, so the tap reaches the button
          // before the field closes.
          TextFieldTapRegion(
            child: _button(
              key: const ValueKey('character-name-done'),
              icon: Icons.check,
              tooltip: l10n.finishEditingName,
              onPressed: _stopEditing,
            ),
          ),
        ],
      );
    }

    final name = widget.name.trim();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: SectionTitle(
            title: (name.isEmpty ? l10n.hero : name).toUpperCase(),
          ),
        ),
        const SizedBox(width: 4),
        _button(
          key: const ValueKey('character-name-edit'),
          icon: Icons.edit_outlined,
          tooltip: l10n.editName,
          onPressed: _startEditing,
        ),
      ],
    );
  }
}
