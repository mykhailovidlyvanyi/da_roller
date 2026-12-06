//lib/widgets/character/creation/steps/name_and_appearance_step.dart

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import 'package:da_roller/data/character_name_suggestions.dart';
import 'package:da_roller/data/genders.dart';
import 'package:da_roller/data/l10n/character_gender/character_gender_translations.dart';
import 'package:da_roller/models/character/character_info.dart';

class NameAndAppearanceStep extends StatefulWidget {
  final CharacterInfo info;
  final ValueChanged<CharacterInfo> onChanged;

  const NameAndAppearanceStep({
    super.key,
    required this.info,
    required this.onChanged,
  });

  @override
  State<NameAndAppearanceStep> createState() => _NameAndAppearanceStepState();
}

class _NameAndAppearanceStepState extends State<NameAndAppearanceStep> {
  final ImagePicker _imagePicker = ImagePicker();

  bool _isPickingImage = false;

  CharacterInfo get info => widget.info;

  List<CharacterNameSuggestionGroup> get _suggestions {
    return getCharacterNameSuggestions(
      race: info.race,
      backgroundId: info.backgroundId,
    );
  }

  Future<void> _pickImage() async {
    if (_isPickingImage) return;

    setState(() {
      _isPickingImage = true;
    });

    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (!mounted || image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      widget.onChanged(info.copyWith(avatarBytes: bytes));
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to select character image.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  void _removeImage() {
    widget.onChanged(info.copyWith(clearAvatar: true));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildNameAndAvatarSection(),
          const SizedBox(height: 24),
          _buildAgeField(),
          const SizedBox(height: 16),
          _buildGenderField(),
          const SizedBox(height: 16),
          _buildHeightField(),
          const SizedBox(height: 16),
          _buildWeightField(),
          const SizedBox(height: 16),
          _buildAppearanceField(),
        ],
      ),
    );
  }

  Widget _buildNameAndAvatarSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildNameField(),
              const SizedBox(height: 16),
              _buildNameSuggestions(),
              const SizedBox(height: 16),
              _buildAvatarSection(),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildNameField(),
                  const SizedBox(height: 16),
                  _buildNameSuggestions(),
                ],
              ),
            ),
            const SizedBox(width: 24),
            SizedBox(width: 240, child: _buildAvatarSection()),
          ],
        );
      },
    );
  }

  Widget _buildAvatarSection() {
    final hasAvatar = info.avatarBytes != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Character Portrait',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: hasAvatar
                    ? Image.memory(
                        info.avatarBytes!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildAvatarPlaceholder();
                        },
                      )
                    : _buildAvatarPlaceholder(),
              ),
            ),
            const SizedBox(height: 16),
            if (_isPickingImage)
              const CircularProgressIndicator()
            else ...[
              OutlinedButton.icon(
                onPressed: _pickImage,
                icon: Icon(
                  hasAvatar ? Icons.edit : Icons.add_photo_alternate_outlined,
                ),
                label: Text(hasAvatar ? 'Change Image' : 'Add Image'),
              ),
              if (hasAvatar) ...[
                const SizedBox(height: 4),
                TextButton.icon(
                  onPressed: _removeImage,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Remove Image'),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                ),
              ],
            ],
            const SizedBox(height: 4),
            Text(
              'Optional. Choose an image for your character.',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarPlaceholder() {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.person_outline,
          size: 80,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      key: const ValueKey('character-name'),
      initialValue: info.name,
      decoration: const InputDecoration(
        labelText: 'Name *',
        hintText: 'Enter character name',
        border: OutlineInputBorder(),
      ),
      textCapitalization: TextCapitalization.words,
      onChanged: (value) {
        widget.onChanged(info.copyWith(name: value));
      },
    );
  }

  Widget _buildAgeField() {
    return TextFormField(
      key: const ValueKey('character-age'),
      initialValue: info.age,
      decoration: const InputDecoration(
        labelText: 'Age',
        hintText: 'Enter character age',
        border: OutlineInputBorder(),
      ),
      onChanged: (value) {
        widget.onChanged(info.copyWith(age: value));
      },
    );
  }

  Widget _buildGenderField() {
    final languageCode = Localizations.localeOf(context).languageCode;

    return InputDecorator(
      decoration: const InputDecoration(
        labelText: 'Gender',
        border: OutlineInputBorder(),
      ),
      child: Text(
        info.gender.isEmpty
            ? 'Not selected'
            : getCharacterGenderName(info.gender, languageCode),
      ),
    );
  }

  Widget _buildHeightField() {
    return TextFormField(
      key: const ValueKey('character-height'),
      initialValue: info.height,
      decoration: const InputDecoration(
        labelText: 'Height',
        hintText: 'Enter character height',
        border: OutlineInputBorder(),
      ),
      onChanged: (value) {
        widget.onChanged(info.copyWith(height: value));
      },
    );
  }

  Widget _buildWeightField() {
    return TextFormField(
      key: const ValueKey('character-weight'),
      initialValue: info.weight,
      decoration: const InputDecoration(
        labelText: 'Weight',
        hintText: 'Enter character weight',
        border: OutlineInputBorder(),
      ),
      onChanged: (value) {
        widget.onChanged(info.copyWith(weight: value));
      },
    );
  }

  Widget _buildAppearanceField() {
    return TextFormField(
      key: const ValueKey('character-appearance'),
      initialValue: info.appearance,
      decoration: const InputDecoration(
        labelText: 'Appearance',
        hintText: 'Describe your character',
        border: OutlineInputBorder(),
        alignLabelWithHint: true,
      ),
      minLines: 3,
      maxLines: 6,
      onChanged: (value) {
        widget.onChanged(info.copyWith(appearance: value));
      },
    );
  }

  Widget _buildNameSuggestions() {
    final suggestions = _suggestions;

    if (suggestions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.lightbulb_outline),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Name suggestions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Examples based on your race and background. '
              'Use them as inspiration when creating your character name.',
            ),
            const SizedBox(height: 16),
            ...suggestions.map(_buildSuggestionGroup),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionGroup(CharacterNameSuggestionGroup group) {
    // Both lists are shown until a gender is chosen and for non-binary.
    final showFemale = info.gender != maleGenderId;
    final showMale = info.gender != femaleGenderId;

    final visibleFemaleNames = showFemale ? group.femaleNames : <String>[];
    final visibleMaleNames = showMale ? group.maleNames : <String>[];

    final hasNames =
        visibleFemaleNames.isNotEmpty || visibleMaleNames.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            group.title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          if (visibleFemaleNames.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'Female names',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(visibleFemaleNames.join(', ')),
          ],
          if (visibleMaleNames.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'Male names',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(visibleMaleNames.join(', ')),
          ],
          if (hasNames && group.additionalExamples.isNotEmpty)
            const SizedBox(height: 12),
          ...group.additionalExamples.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.key,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(entry.value.join(', ')),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
