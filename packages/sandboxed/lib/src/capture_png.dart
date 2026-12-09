import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

Future<Uint8List> capturePng(
  RenderRepaintBoundary boundary,
  double ratio, {
  bool trimTransparent = false,
  bool composited = false,
}) async {
  final image = composited
      ? await _captureScene(boundary, ratio)
      : await boundary.toImage(pixelRatio: ratio);
  ui.Image? cropped;

  try {
    if (trimTransparent) {
      cropped = await _cropTransparentEdges(image);
    }

    final bytes = await (cropped ?? image).toByteData(
      format: ui.ImageByteFormat.png,
    );

    if (bytes == null) throw StateError('Could not encode the screenshot.');

    return bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);
  } finally {
    cropped?.dispose();
    image.dispose();
  }
}

Future<ui.Image> _captureScene(
  RenderRepaintBoundary boundary,
  double ratio,
) async {
  final view = boundary.owner?.rootNode;
  final layer = view?.debugLayer;

  if (view is! RenderView || layer == null) {
    throw StateError('The story has no painted Flutter view.');
  }

  // Rasterize the full layer tree in viewport coordinates so backdrop filters
  // can sample layers painted outside the story's repaint boundary.
  final toViewport = Matrix4.tryInvert(boundary.getTransformTo(view));

  if (toViewport == null) {
    throw StateError('The story viewport transform cannot be inverted.');
  }

  final transform = Matrix4.diagonal3Values(ratio, ratio, 1)
    ..multiply(toViewport);
  final builder = ui.SceneBuilder()..pushTransform(transform.storage);
  final scene = layer.buildScene(builder);

  try {
    return await scene.toImage(
      (boundary.size.width * ratio).ceil(),
      (boundary.size.height * ratio).ceil(),
    );
  } finally {
    scene.dispose();
  }
}

Future<ui.Image?> _cropTransparentEdges(ui.Image image) async {
  final data = await image.toByteData();

  if (data == null) throw StateError('Could not read the screenshot pixels.');

  final width = image.width;
  final height = image.height;
  var left = width;
  var top = height;
  var right = -1;
  var bottom = -1;

  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final alpha = data.getUint8((y * width + x) * 4 + 3);

      if (alpha == 0) continue;

      left = math.min(left, x);
      right = math.max(right, x);
      top = math.min(top, y);
      bottom = y;
    }
  }

  final blank = right == -1;
  final croppedWidth = blank ? 1 : right - left + 1;
  final croppedHeight = blank ? 1 : bottom - top + 1;

  if (croppedWidth == width && croppedHeight == height) return null;

  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);

  if (!blank) {
    canvas.drawImage(
      image,
      ui.Offset(-left.toDouble(), -top.toDouble()),
      ui.Paint(),
    );
  }

  final picture = recorder.endRecording();

  try {
    return await picture.toImage(croppedWidth, croppedHeight);
  } finally {
    picture.dispose();
  }
}
