//lib/widgets/battle_map/battle_map_switcher.dart

import 'package:material_ui/material_ui.dart';

// Shows either the sheet or the battle map in the same place. The hidden one
// stays as it was, so the scroll of the sheet and the zoom of the map are
// not lost on the way.
class BattleMapSwitcher extends StatefulWidget {
  final bool showsMap;
  final Widget sheet;

  // Not called before the map is opened for the first time.
  final WidgetBuilder mapBuilder;

  // Back, such as the gesture of the system, returns from the map.
  final VoidCallback onCloseMap;

  // Whether something open over the map closes on Back instead of the map.
  final bool isMapCovered;

  const BattleMapSwitcher({
    super.key,
    required this.showsMap,
    required this.sheet,
    required this.mapBuilder,
    required this.onCloseMap,
    this.isMapCovered = false,
  });

  @override
  State<BattleMapSwitcher> createState() => _BattleMapSwitcherState();
}

class _BattleMapSwitcherState extends State<BattleMapSwitcher> {
  late bool _wasMapOpened = widget.showsMap;

  @override
  void didUpdateWidget(covariant BattleMapSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showsMap) _wasMapOpened = true;
  }

  @override
  Widget build(BuildContext context) {
    final showsMap = widget.showsMap;

    return PopScope(
      canPop: !showsMap,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !widget.isMapCovered) widget.onCloseMap();
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildSide(isShown: !showsMap, child: widget.sheet),
          if (_wasMapOpened)
            _buildSide(
              isShown: showsMap,
              // Nothing moves on a map nobody sees.
              child: TickerMode(
                enabled: showsMap,
                child: widget.mapBuilder(context),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSide({required bool isShown, required Widget child}) {
    return Offstage(
      offstage: !isShown,
      child: ExcludeFocus(excluding: !isShown, child: child),
    );
  }
}
