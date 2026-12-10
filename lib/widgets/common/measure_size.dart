//lib/widgets/common/measure_size.dart

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

// Reports the laid out size of its child after each layout that changes it.
class MeasureSize extends SingleChildRenderObjectWidget {
  final ValueChanged<Size> onChange;

  const MeasureSize({super.key, required this.onChange, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) {
    return RenderMeasureSize(onChange);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderMeasureSize renderObject,
  ) {
    renderObject.onChange = onChange;
  }
}

class RenderMeasureSize extends RenderProxyBox {
  ValueChanged<Size> onChange;
  Size? _lastSize;

  RenderMeasureSize(this.onChange);

  @override
  void performLayout() {
    super.performLayout();

    final newSize = size;
    if (newSize == _lastSize) return;

    _lastSize = newSize;
    WidgetsBinding.instance.addPostFrameCallback((_) => onChange(newSize));
  }
}
