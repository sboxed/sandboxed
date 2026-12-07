import 'dart:typed_data';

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
