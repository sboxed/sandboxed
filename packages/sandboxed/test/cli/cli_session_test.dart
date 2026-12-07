import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandboxed/addons/alignment/alignment_addon.dart';
import 'package:sandboxed/addons/interactive_viewer/interactive_viewer_addon.dart';
import 'package:sandboxed/addons/theme/theme_addon.dart';
import 'package:sandboxed/routing/state_query.dart';
import 'package:sandboxed/sandboxed.dart';
import 'package:sandboxed/src/cli/cli_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('decodes both JSON and legacy viewer query values', () {
    expect(
      decodeStateQuery(
        '{"label":"A:B;C","count":-2,"items":[1,2],"empty":null}',
      ),
      {
        'label': 'A:B;C',
        'count': -2,
        'items': [1, 2],
        'empty': null,
      },
    );
    expect(
      decodeStateQuery('label:"Old link";alignment.x:-1;alignment.y:0.5'),
      {
        'label': 'Old link',
        'alignment': {'x': -1, 'y': 0.5},
      },
    );
  });

  testWidgets('viewer CLI uses the catalog and round-trips story state', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final fetching = GoogleFonts.config.allowRuntimeFetching;
    GoogleFonts.config.allowRuntimeFetching = false;
    addTearDown(() => GoogleFonts.config.allowRuntimeFetching = fetching);

    final alignment = AlignmentAddon();
    final interactiveViewer = InteractiveViewerAddon();
    final theme = ThemeAddon({
      'Light': Brightness.light,
      'Dark': Brightness.dark,
    }, (context, theme, child) => child);

    await tester.pumpWidget(
      Sandboxed(
        components: [
          Component(
            meta: const Meta<Text>(
              name: '01. Sample',
              module: 'Demo',
              tags: ['component', 'hidden'],
              documentation: [
                DocumentEntry(name: 'Usage notes', content: '# Example'),
              ],
            ),
            stories: [
              Story(
                name: 'Default',
                tags: const ['!hidden', 'ready'],
                builder: (context, params) {
                  final label = params.string('label').required('Initial');
                  final count = params.integer('count').required(1);

                  return Text('$label $count');
                },
              ),
            ],
          ),
        ],
        addons: [alignment, theme, interactiveViewer],
      ),
    );
    await tester.pumpAndSettle();

    const story = '[Demo]/01-Sample/Default';
    const document = '[Demo]/01. Sample/Usage notes';
    final rows = (await viewerCommand('search', {
      'query': 'Sample',
      'tags': ['component', 'ready'],
      'type': 'story',
    })) as List;
    expect(rows.single, containsPair('id', story));

    final details = (await viewerCommand('show', {'id': document})) as Map;
    expect(details['content'], '# Example');

    await viewerCommand('open', {'id': story});
    await tester.pumpAndSettle();
    expect(find.text('Initial 1'), findsOneWidget);

    await viewerCommand('params', {
      'values': {'label': 'Changed: value; sure', 'count': -2},
    });
    await viewerCommand('addons', {
      'values': {
        'alignment': {'x': -1},
        'theme': 'Dark',
      },
      'reset': [],
    });
    await tester.pumpAndSettle();
    expect(find.text('Changed: value; sure -2'), findsOneWidget);
    expect(alignment.value.x, -1);
    expect(theme.value, Brightness.dark);

    final link = Uri.parse(await viewerCommand('link', {}) as String);

    await viewerCommand('params', {
      'values': <String, dynamic>{},
      'reset': true,
    });
    await viewerCommand('addons', {
      'values': <String, dynamic>{},
      'reset': ['alignment', 'theme'],
    });
    await tester.pumpAndSettle();
    expect(find.text('Initial 1'), findsOneWidget);

    await viewerCommand('open', {'id': link.toString()});
    await tester.pumpAndSettle();
    expect(find.text('Changed: value; sure -2'), findsOneWidget);
    expect(alignment.value.x, -1);
    expect(theme.value, Brightness.dark);

    final pan = await viewerCommand('pan', {'x': 24, 'y': -12, 'zoom': 2});
    expect(pan, {'enabled': true, 'x': 24, 'y': -12, 'zoom': 2});
    await viewerCommand('pan', {'reset': true});

    final settings = await viewerCommand('settings', {
      'values': {'denseExplorer': true, 'themeMode': 'dark'},
    });
    expect(settings, containsPair('denseExplorer', true));
    expect(settings, containsPair('themeMode', 'dark'));

    await viewerCommand('open', {
      'id': story,
      'params': 'label:"Old link";count:3',
    });
    await tester.pumpAndSettle();
    expect(find.text('Old link 3'), findsOneWidget);
  }, skip: !cliEnabled);
}

Future<Object?> viewerCommand(String name, Map<String, dynamic> arguments) {
  return activeCliSession!.execute(name, arguments);
}
