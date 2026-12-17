//lib/widgets/character/character_info/character_avatar.dart

import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:image_picker/image_picker.dart';

class CharacterAvatar extends StatefulWidget {
  final Uint8List? avatarBytes;
  final ValueChanged<Uint8List?> onChanged;

  const CharacterAvatar({
    super.key,
    required this.avatarBytes,
    required this.onChanged,
  });

  @override
  State<CharacterAvatar> createState() => _CharacterAvatarState();
}

class _CharacterAvatarState extends State<CharacterAvatar> {
  final ImagePicker _imagePicker = ImagePicker();

  bool _isPickingImage = false;

  Future<void> _pickAvatar() async {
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

      if (image == null || !mounted) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      widget.onChanged(bytes);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.failedToSelectImage)));
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  void _removeAvatar() {
    widget.onChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    final avatarBytes = widget.avatarBytes;

    return GestureDetector(
      onTap: _isPickingImage ? null : _pickAvatar,
      child: Container(
        height: 88,
        width: 88,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.disabled),
        ),
        clipBehavior: Clip.antiAlias,
        child: avatarBytes == null || avatarBytes.isEmpty
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_a_photo_outlined,
                    color: AppColors.muted,
                    size: 24,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isPickingImage
                        ? context.l10n.loadingUpper
                        : context.l10n.addPhoto,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 8,
                      letterSpacing: 0.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(
                    avatarBytes,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.muted,
                      );
                    },
                  ),
                  Positioned(
                    right: 6,
                    bottom: 6,
                    child: GestureDetector(
                      onTap: _removeAvatar,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: AppColors.overlay,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: AppColors.foreground,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
