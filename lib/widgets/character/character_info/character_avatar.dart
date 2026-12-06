//lib/widgets/character/character_info/character_avatar.dart

import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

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
        height: 116,
        width: 116,
        decoration: BoxDecoration(
          color: const Color(0xFF242424),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white24),
        ),
        clipBehavior: Clip.antiAlias,
        child: avatarBytes == null || avatarBytes.isEmpty
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_a_photo_outlined,
                    color: Colors.white54,
                    size: 28,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isPickingImage
                        ? context.l10n.loadingUpper
                        : context.l10n.addPhoto,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 10,
                      letterSpacing: 1,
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
                        color: Colors.white54,
                      );
                    },
                  ),
                  Positioned(
                    right: 6,
                    bottom: 6,
                    child: GestureDetector(
                      onTap: _removeAvatar,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                          size: 18,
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
