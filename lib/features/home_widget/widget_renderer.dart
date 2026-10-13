import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../../design/design.dart';
import '../../l10n/generated/app_localizations.dart';

/// Draws [child] off screen, in the app's theme and language, and returns
/// it as a PNG: the home-screen widget shows the same components the app
/// does.
///
/// An off-screen tree paints once (its layers belong to no scene), so the
/// face is laid out twice: a first tree only to find every picture it asks
/// for (art, faces), which are then resolved through the app's image cache
/// at the same keys and held there; then a fresh tree, whose pictures are
/// already decoded, is drawn and captured in its first frame. No
/// half-loaded art reaches the home screen.
Future<Uint8List?> renderWidgetFace(
  Widget child, {
  required Size size,
  required AtchaThemeVariant variant,
  required Locale locale,
  double pixelRatio = 2.5,
}) async {
  final view = ui.PlatformDispatcher.instance.implicitView;
  if (view == null) return null;
  // The reader's date symbols, as the app's MaterialApp loads them (no
  // extra data: flutter_localizations already carries them).
  await GlobalMaterialLocalizations.delegate.load(locale);

  final held = <(ImageStream, ImageStreamListener)>[];
  try {
    // Pass 1: discover and warm the pictures.
    final waits = <Future<void>>[];
    await _offscreen<Object>(
      _scope(child, size, variant, locale, pixelRatio),
      size,
      pixelRatio,
      view,
      (root) async {
        void visit(Element e) {
          final provider = switch (e.widget) {
            Image(:final image) => image,
            DecoratedBox(decoration: BoxDecoration(image: final d?)) => d.image,
            _ => null,
          };
          if (provider != null) {
            final done = Completer<void>();
            void finish() => done.isCompleted ? null : done.complete();
            final stream = provider.resolve(createLocalImageConfiguration(e));
            final listener = ImageStreamListener(
              (_, _) => finish(),
              onError: (_, _) => finish(),
            );
            stream.addListener(listener);
            held.add((stream, listener));
            waits.add(done.future);
          }
          e.visitChildren(visit);
        }

        root.visitChildren(visit);
        return null;
      },
    );
    await Future.wait(waits)
        .timeout(const Duration(seconds: 4), onTimeout: () => const []);

    // Pass 2: a fresh tree, every picture ready, captured in one frame.
    return await _offscreen<Uint8List>(
      _scope(child, size, variant, locale, pixelRatio),
      size,
      pixelRatio,
      view,
      (root) async {
        final boundary = root.renderObject as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: pixelRatio);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        return bytes?.buffer.asUint8List();
      },
    );
  } finally {
    for (final (stream, listener) in held) {
      stream.removeListener(listener);
    }
  }
}

/// The app's surroundings for a face: size, theme, language, no motion.
Widget _scope(
  Widget child,
  Size size,
  AtchaThemeVariant variant,
  Locale locale,
  double pixelRatio,
) => MediaQuery(
  data: MediaQueryData(
    size: size,
    devicePixelRatio: pixelRatio,
    // No fades: the capture is a single still frame.
    disableAnimations: true,
  ),
  child: Localizations(
    locale: locale,
    delegates: const [
      AppLocalizations.delegate,
      DefaultWidgetsLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
    ],
    child: Theme(
      data: buildAtchaTheme(variant),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: DefaultTextStyle(
          style: AtchaType.standard.body,
          child: SizedBox.fromSize(size: size, child: child),
        ),
      ),
    ),
  ),
);

/// Builds [tree] into a detached render tree of [size], lays it out and
/// paints it once, hands its root element to [use], then tears it down.
Future<T?> _offscreen<T>(
  Widget tree,
  Size size,
  double pixelRatio,
  ui.FlutterView view,
  Future<T?> Function(RenderObjectToWidgetElement<RenderBox> root) use,
) async {
  final boundary = RenderRepaintBoundary();
  final renderView = RenderView(
    view: view,
    child: RenderPositionedBox(child: boundary),
    configuration: ViewConfiguration(
      logicalConstraints: BoxConstraints.tight(size),
      devicePixelRatio: pixelRatio,
    ),
  );
  final pipeline = PipelineOwner()..rootNode = renderView;
  renderView.prepareInitialFrame();
  final focus = FocusManager();
  final owner = BuildOwner(focusManager: focus);
  final root = RenderObjectToWidgetAdapter<RenderBox>(
    container: boundary,
    child: tree,
  ).attachToRenderTree(owner);
  try {
    owner.buildScope(root);
    pipeline
      ..flushLayout()
      ..flushCompositingBits()
      ..flushPaint();
    return await use(root);
  } finally {
    RenderObjectToWidgetAdapter<RenderBox>(container: boundary)
        .attachToRenderTree(owner, root);
    owner.finalizeTree();
    focus.dispose();
  }
}
