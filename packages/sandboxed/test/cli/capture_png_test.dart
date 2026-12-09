import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sandboxed/src/capture_png.dart';

void main() {
  testWidgets('crops transparent edges around partially opaque content', (
    tester,
  ) async {
    final boundary = await _paint(tester, const Color(0x80D02020));
    final full = await tester.runAsync(() => capturePng(boundary, 2));
    final cropped = await tester.runAsync(
      () => capturePng(boundary, 2, trimTransparent: true),
    );

    expect(_pngSize(full!), (200, 160));
    expect(_pngSize(cropped!), (40, 20));
  });

  testWidgets('reduces a transparent frame to one pixel', (tester) async {
    final boundary = await _paint(tester, const Color(0x00000000));
    final cropped = await tester.runAsync(
      () => capturePng(boundary, 1, trimTransparent: true),
    );

    expect(_pngSize(cropped!), (1, 1));
  });

  testWidgets('composites backdrop from outside a scaled capture boundary', (
    tester,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      Center(
        child: Transform.scale(
          scale: 1.5,
          child: SizedBox(
            width: 140,
            height: 100,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Row(
                  textDirection: TextDirection.ltr,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: ColoredBox(color: Color(0xff000000))),
                    Expanded(child: ColoredBox(color: Color(0xffffffff))),
                  ],
                ),
                RepaintBoundary(
                  key: key,
                  child: ClipRect(
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                      child: const SizedBox(width: 60, height: 40),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final pixels = await tester.runAsync(() async {
      final png = await capturePng(
        boundary,
        2,
        composited: true,
      );
      expect(_pngSize(png), (120, 80));
      final codec = await ui.instantiateImageCodec(png);
      final frame = await codec.getNextFrame();

      try {
        return await frame.image.toByteData(
          format: ui.ImageByteFormat.rawStraightRgba,
        );
      } finally {
        frame.image.dispose();
        codec.dispose();
      }
    });

    expect(pixels!.getUint8((40 * 120 + 20) * 4), lessThan(24));
    expect(pixels.getUint8((40 * 120 + 60) * 4), inInclusiveRange(100, 160));
    expect(pixels.getUint8((40 * 120 + 100) * 4), greaterThan(230));
    expect(pixels.getUint8((40 * 120 + 60) * 4 + 3), 255);
  });
}

Future<RenderRepaintBoundary> _paint(WidgetTester tester, Color color) async {
  final key = GlobalKey();

  await tester.pumpWidget(
    Center(
      child: RepaintBoundary(
        key: key,
        child: SizedBox(
          width: 100,
          height: 80,
          child: Center(
            child: ColoredBox(
              color: color,
              child: const SizedBox(width: 20, height: 10),
            ),
          ),
        ),
      ),
    ),
  );

  return key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
}

(int, int) _pngSize(Uint8List png) {
  final header = ByteData.sublistView(png);

  return (header.getUint32(16), header.getUint32(20));
}
