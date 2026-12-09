import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

Future<Uint8List> capturePng(
  RenderRepaintBoundary boundary,
  double ratio, {
  bool trimTransparent = false,
  ui.Color? background,
}) async {
  final image = await boundary.toImage(pixelRatio: ratio);
  ui.Image? cropped;
  ui.Image? composited;

  try {
    if (trimTransparent) {
      cropped = await _cropTransparentEdges(image);
    }

    final frame = cropped ?? image;

    if (background != null) {
      final recorder = ui.PictureRecorder();
      ui.Canvas(recorder)
        ..drawColor(background, ui.BlendMode.src)
        ..drawImage(frame, ui.Offset.zero, ui.Paint());
      final picture = recorder.endRecording();

      try {
        composited = await picture.toImage(frame.width, frame.height);
      } finally {
        picture.dispose();
      }
    }

    final bytes = await (composited ?? frame).toByteData(
      format: ui.ImageByteFormat.png,
    );

    if (bytes == null) throw StateError('Could not encode the screenshot.');

    return bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);
  } finally {
    composited?.dispose();
    cropped?.dispose();
    image.dispose();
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
