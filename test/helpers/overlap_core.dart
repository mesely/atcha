import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Finds the places where the pictures of the two characters and a line of
/// text land on each other: the failure the owner sees as "an avatar sits on
/// a line and the words are gone". It walks the mounted tree at the moment a
/// golden is compared, so every golden test audits its screen for free when
/// `ATOLYE_AUDIT=1`.
///
///   ATOLYE_AUDIT=1 flutter test FILE        # findings go to /tmp/atolye_audit.log
///   ATOLYE_AUDIT=fail flutter test FILE     # and the test fails on any finding
///   ATOLYE_AUDIT=verbose flutter test FILE  # and /tmp/atolye_audit_seen.log
///                                           # says how much each screen held
///
/// What counts as art: an image from `assets/atcha/cast/` (scenes, busts,
/// faces, avatars, medallions). What counts as a finding is either way round:
/// art painted **over** text (the words are hidden) or text painted **on**
/// art (the words sit on a face and are hard to read), each covering at least
/// 8 % of one of its lines. A finding is confirmed on the pixels: the screen is
/// painted twice, with and without the art, and only a line whose pixels
/// differ (the art really shows there, not behind a card painted over it)
/// is reported. Only what can be seen counts: text and art that are
/// offstage, fully transparent, clipped away, in another page of the
/// navigator (a sheet over a screen) or in another tab of an indexed stack are
/// left out, and the text is measured by its glyph boxes, not by the box of its
/// paragraph. Text inside an avatar widget (an initial) is its own label and
/// is left alone; user photos are not art here.
class OverlapFinding {
  const OverlapFinding(
    this.text,
    this.art,
    this.coverage, {
    this.onArt = false,
  });

  final String text;
  final String art;
  final double coverage;

  /// The text is painted on top of the art (otherwise the art covers it).
  final bool onArt;

  @override
  String toString() =>
      '"$text" is ${(coverage * 100).round()} % ${onArt ? 'on' : 'under'} $art';
}

const _avatarWidgets = {
  'Avatar',
  'AtAvPair',
  'AtFace',
  'PairChip',
  'PairFace',
  'PairBust',
  'PairedAvatars',
};

bool _isCastAsset(ImageProvider provider) {
  var p = provider;
  while (p is ResizeImage) {
    p = p.imageProvider;
  }
  if (p is AssetImage) {
    final n = p.assetName;
    return n.contains('atcha/cast/') || n.contains('atcha/avatars/');
  }
  return false;
}

/// The part of [rect] (in screen coordinates, of [box]) that is really
/// painted, or null when none of it is: offstage, transparent, in an unshown
/// tab of an indexed stack, or clipped away by an ancestor.
Rect? _seen(RenderObject box, Rect rect) {
  var visible = rect;
  RenderObject child = box;
  RenderObject? parent = box.parent;
  while (parent != null) {
    if (parent is RenderOffstage && parent.offstage) return null;
    if (parent is RenderOpacity && parent.opacity == 0) return null;
    if (parent is RenderAnimatedOpacity && parent.opacity.value < .02) {
      return null;
    }
    if (parent is RenderIndexedStack) {
      final shown = parent.index;
      if (shown == null) return null;
      var i = 0;
      RenderBox? c = parent.firstChild;
      while (c != null && c != child) {
        c = (c.parentData! as StackParentData).nextSibling;
        i++;
      }
      if (c == null || i != shown) return null;
    }
    final clip = parent.describeApproximatePaintClip(child);
    if (clip != null) {
      try {
        visible = visible.intersect(
          MatrixUtils.transformRect(parent.getTransformTo(null), clip),
        );
      } on Object {
        // A parent that cannot say where it is clips nothing we can use.
      }
      if (visible.isEmpty) return null;
    }
    child = parent;
    parent = parent.parent;
  }
  return visible;
}

/// How many pieces of text and of art the last [auditArtOverText] looked at:
/// a probe that the walk is not blind (`ATOLYE_AUDIT=verbose`).
({int texts, int arts}) lastAuditSeen = (texts: 0, arts: 0);

class _Text {
  _Text(this.text, this.boxes, this.order, this.route);
  final String text;
  final List<Rect> boxes;
  final int order;
  final Object? route;
}

class _Art {
  _Art(this.name, this.rect, this.order, this.route, this.image);
  final String name;
  final Rect rect;
  final int order;
  final Object? route;
  final RenderImage? image;
}

RenderImage? _firstImage(RenderObject? r) {
  if (r == null) return null;
  if (r is RenderImage) return r;
  RenderImage? found;
  r.visitChildren((c) => found ??= _firstImage(c));
  return found;
}

Future<List<OverlapFinding>> auditArtOverText({double threshold = .08}) async {
  final root = WidgetsBinding.instance.rootElement;
  if (root == null) return const <OverlapFinding>[];
  final order = <RenderObject, int>{};
  var counter = 0;
  void number(RenderObject r) {
    order[r] = counter++;
    r.visitChildren(number);
  }

  final view = WidgetsBinding.instance.renderViews.first;
  number(view);
  final viewport = Offset.zero & view.size;

  Rect? globalRect(RenderObject r) {
    if (r is! RenderBox || !r.attached || !r.hasSize) return null;
    try {
      final rect = MatrixUtils.transformRect(
        r.getTransformTo(null),
        Offset.zero & r.size,
      );
      return rect.overlaps(viewport) ? rect : null;
    } on Object {
      return null;
    }
  }

  final texts = <_Text>[];
  final arts = <_Art>[];

  void visit(Element e, {required bool avatar, required Object? route}) {
    final w = e.widget;
    final name = w.runtimeType.toString();
    final inAvatar = avatar || _avatarWidgets.contains(name);
    // A page of the navigator is one place: what a sheet covers is not shown.
    final here = name.startsWith('_ModalScope') ? e : route;
    // A component element answers with the render object of its first
    // descendant, so only the element that owns one is asked.
    final r = e is RenderObjectElement ? e.renderObject : null;
    if (w is Image && _isCastAsset(w.image)) {
      final box = e.findRenderObject();
      final rect = box == null ? null : globalRect(box);
      final seen = rect == null ? null : _seen(box!, rect);
      if (box != null && seen != null && order[box] != null) {
        final image = w.image;
        arts.add(
          _Art(
            image is AssetImage ? image.assetName.split('/').last : 'cast art',
            seen,
            order[box]!,
            here,
            _firstImage(box),
          ),
        );
      }
    }
    if (r is RenderParagraph && !inAvatar) {
      final text = r.text.toPlainText().trim();
      final rect = globalRect(r);
      if (text.isNotEmpty && rect != null && order[r] != null) {
        final boxes = <Rect>[];
        try {
          final to = r.getTransformTo(null);
          for (final b in r.getBoxesForSelection(
            TextSelection(
              baseOffset: 0,
              extentOffset: r.text.toPlainText().length,
            ),
          )) {
            final glyph = MatrixUtils.transformRect(to, b.toRect());
            final seen = _seen(r, glyph);
            if (seen != null && glyph.width > 0 && glyph.height > 0) {
              boxes.add(seen);
            }
          }
        } on Object {
          final seen = _seen(r, rect);
          if (seen != null) boxes.add(seen);
        }
        if (boxes.isNotEmpty) texts.add(_Text(text, boxes, order[r]!, here));
      }
    }
    e.visitChildren((c) => visit(c, avatar: inAvatar, route: here));
  }

  visit(root, avatar: false, route: null);
  lastAuditSeen = (texts: texts.length, arts: arts.length);

  // Geometry first: a line is a candidate when the seen art and its glyph
  // boxes share some area at all.
  final candidates = <(_Text, _Art)>[];
  for (final t in texts) {
    for (final a in arts) {
      if (!identical(a.route, t.route)) continue;
      if (t.boxes.any((b) => !b.intersect(a.rect).isEmpty)) {
        candidates.add((t, a));
      }
    }
  }
  if (candidates.isEmpty) return const <OverlapFinding>[];

  // Then the pixels: the screen with the art and the screen without it.
  final withArt = await _snapshot(view);
  final hidden = <RenderImage, Animation<double>?>{};
  for (final a in {for (final c in candidates) c.$2}) {
    final img = a.image;
    if (img == null) continue;
    hidden[img] = img.opacity;
    // (The setter does not ask for a repaint by itself.)
    img
      ..opacity = const AlwaysStoppedAnimation<double>(0)
      ..markNeedsPaint();
  }
  view.owner?.flushPaint();
  final withoutArt = await _snapshot(view);
  hidden.forEach(
    (img, was) => img
      ..opacity = was
      ..markNeedsPaint(),
  );
  view.owner?.flushPaint();
  if (withArt == null || withoutArt == null) return const <OverlapFinding>[];

  final out = <OverlapFinding>[];
  for (final (t, a) in candidates) {
    // Each line of the paragraph on its own: two words of a three-line title
    // under the art are a finding, however much of the title is clear.
    var worst = 0.0;
    for (final b in t.boxes) {
      final area = b.width * b.height * withArt.scale * withArt.scale;
      if (area <= 0) continue;
      final share = _changedPixels(withArt, withoutArt, b) / area;
      if (share > worst) worst = share;
    }
    if (worst >= threshold) {
      out.add(OverlapFinding(t.text, a.name, worst, onArt: t.order > a.order));
    }
  }
  return out;
}

class _Pixels {
  _Pixels(this.width, this.height, this.rgba, this.scale);
  final int width;
  final int height;
  final Uint8List rgba;

  /// Pixels per logical unit.
  final double scale;
}

Future<_Pixels?> _snapshot(RenderView view) async {
  // ignore: invalid_use_of_protected_member
  final layer = view.layer;
  if (layer is! OffsetLayer) return null;
  // The layer is painted in physical pixels (its root carries the device
  // pixel ratio), so the whole screen is that much bigger than [view.size].
  final scale = view.configuration.devicePixelRatio;
  final image = await layer.toImage(Offset.zero & (view.size * scale));
  final bytes = await image.toByteData();
  final px = bytes == null
      ? null
      : _Pixels(image.width, image.height, bytes.buffer.asUint8List(), scale);
  image.dispose();
  return px;
}

/// How many logical units of [box] hold a pixel that is different between
/// the two paintings (counted in pixels, so [box]'s area is scaled to match).
int _changedPixels(_Pixels a, _Pixels b, Rect box) {
  final x0 = (box.left * a.scale).floor().clamp(0, a.width);
  final x1 = (box.right * a.scale).ceil().clamp(0, a.width);
  final y0 = (box.top * a.scale).floor().clamp(0, a.height);
  final y1 = (box.bottom * a.scale).ceil().clamp(0, a.height);
  var changed = 0;
  for (var y = y0; y < y1; y++) {
    for (var x = x0; x < x1; x++) {
      final i = (y * a.width + x) * 4;
      final d =
          (a.rgba[i] - b.rgba[i]).abs() +
          (a.rgba[i + 1] - b.rgba[i + 1]).abs() +
          (a.rgba[i + 2] - b.rgba[i + 2]).abs();
      if (d > 24) changed++;
    }
  }
  return changed;
}
