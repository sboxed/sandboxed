import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sandboxed/sandboxed.dart';

void main() {
  testWidgets('explains how to mount Sandboxed outside a ProviderScope', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: Sandboxed(components: []),
      ),
    );

    expect(
      tester.takeException(),
      isA<AssertionError>().having(
        (error) => error.message,
        'message',
        'Sandboxed creates its own ProviderScope. '
            'Mount Sandboxed outside any existing ProviderScope.',
      ),
    );
  });
}
