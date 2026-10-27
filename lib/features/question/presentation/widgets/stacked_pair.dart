import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Two papers one after the other, the second tucked [overlap] under the
/// first's lower edge (the board's `reveal`: two taped, tilted answers).
/// The height is exactly the two papers less the overlap, whatever their
/// text; the papers themselves decide their width and side (wrap each in an
/// [Align]).
class StackedPair extends MultiChildRenderObjectWidget {
  StackedPair({
    super.key,
    required Widget first,
    required Widget second,
    this.overlap = 12,
  }) : super(children: [first, second]);

  final double overlap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStackedPair(overlap);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderStackedPair).overlap = overlap;
}

class _PairParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderStackedPair extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PairParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PairParentData> {
  _RenderStackedPair(this._overlap);

  double _overlap;
  double get overlap => _overlap;
  set overlap(double value) {
    if (_overlap == value) return;
    _overlap = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PairParentData) {
      child.parentData = _PairParentData();
    }
  }

  List<RenderBox> get _kids {
    final out = <RenderBox>[];
    var child = firstChild;
    while (child != null) {
      out.add(child);
      child = childAfter(child);
    }
    return out;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _kids.fold(0.0, (w, c) => math.max(w, c.getMinIntrinsicWidth(height)));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _kids.fold(0.0, (w, c) => math.max(w, c.getMaxIntrinsicWidth(height)));

  double _heightFor(double width) {
    final kids = _kids;
    if (kids.isEmpty) return 0;
    final sum = kids.fold(0.0, (h, c) => h + c.getMinIntrinsicHeight(width));
    return math.max(0, sum - _overlap * (kids.length - 1));
  }

  @override
  double computeMinIntrinsicHeight(double width) => _heightFor(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightFor(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final loose = BoxConstraints(maxWidth: constraints.maxWidth);
    var h = 0.0;
    var w = 0.0;
    final kids = _kids;
    for (final (i, c) in kids.indexed) {
      final s = c.getDryLayout(loose);
      h += s.height - (i == 0 ? 0 : _overlap);
      w = math.max(w, s.width);
    }
    return constraints.constrain(Size(w, h));
  }

  @override
  void performLayout() {
    final loose = BoxConstraints(maxWidth: constraints.maxWidth);
    var y = 0.0;
    var w = 0.0;
    for (final (i, c) in _kids.indexed) {
      c.layout(loose, parentUsesSize: true);
      if (i > 0) y -= _overlap;
      (c.parentData! as _PairParentData).offset = Offset(0, y);
      y += c.size.height;
      w = math.max(w, c.size.width);
    }
    size = constraints.constrain(Size(w, y));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
