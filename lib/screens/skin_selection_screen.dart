//lib/screens/skin_selection_screen.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/dice/dice_set_skin.dart';

class SkinSelectionScreen extends StatefulWidget {
  final DiceSetSkin selectedSkinSet;

  const SkinSelectionScreen({super.key, required this.selectedSkinSet});

  // Opens the screen and returns the chosen skin, or null when closed
  // without a choice.
  static Future<DiceSetSkin?> pick(BuildContext context, DiceSetSkin current) {
    return Navigator.push<DiceSetSkin>(
      context,
      MaterialPageRoute(
        builder: (_) => SkinSelectionScreen(selectedSkinSet: current),
      ),
    );
  }

  @override
  State<SkinSelectionScreen> createState() => _SkinSelectionScreenState();
}

class _SkinSelectionScreenState extends State<SkinSelectionScreen> {
  late DiceSetSkin _selectedSkinSet;

  final List<DiceSetSkin> _skinSets = [
    DiceSetSkin.classic,
    DiceSetSkin.dragon,
    DiceSetSkin.symbol,
  ];

  @override
  void initState() {
    super.initState();
    _selectedSkinSet = widget.selectedSkinSet;
  }

  String _skinSetName(AppLocalizations l10n, DiceSetSkin skinSet) {
    switch (skinSet.id) {
      case 'classic':
        return l10n.skinClassic;
      case 'dragon':
        return l10n.dragonDie;
      case 'symbol':
        return l10n.skinSymbolDie;
      default:
        return skinSet.name;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.foreground,
        title: Text(context.l10n.diceSkins.toUpperCase()),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Expanded(
                child: ListView.separated(
                  itemCount: _skinSets.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final skinSet = _skinSets[index];
                    final isSelected = skinSet.id == _selectedSkinSet.id;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedSkinSet = skinSet;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.skinAccent
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _skinSetName(context.l10n, skinSet),
                                  style: const TextStyle(
                                    color: AppColors.foreground,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(
                                    Icons.check_circle,
                                    color: AppColors.skinAccent,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                skinSet.diceSkins.length,
                                (diceIndex) {
                                  final skin = skinSet.diceSkins[diceIndex];

                                  return Container(
                                    width: 55,
                                    height: 55,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: skin.faceColor,
                                      borderRadius: BorderRadius.circular(
                                        skin.cornerRadius,
                                      ),
                                      border: Border.all(
                                        color: skin.edgeColor,
                                        width: 2,
                                      ),
                                    ),
                                    child: Center(
                                      child: skin.oneFaceImage != null
                                          ? Image.asset(
                                              skin.oneFaceImage!,
                                              width: 30,
                                              height: 30,
                                              fit: BoxFit.contain,
                                            )
                                          : Icon(
                                              Icons.casino,
                                              color: skin.pipColor,
                                              size: 30,
                                            ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, _selectedSkinSet);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.skinAccent,
                    foregroundColor: AppColors.background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    context.l10n.apply.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
