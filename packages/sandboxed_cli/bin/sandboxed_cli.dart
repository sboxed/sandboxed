import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:sandboxed_cli/src/cli.dart';

Future<void> main(List<String> arguments) async {
  try {
    exitCode = await SandboxedCli().run(arguments) ?? 0;
  } on UsageException catch (error) {
    stderr.writeln(error);
    exitCode = 64;
  } catch (error) {
    stderr.writeln(error);
    exitCode = 1;
  }
}
