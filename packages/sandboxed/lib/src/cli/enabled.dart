import 'package:flutter/foundation.dart';

const cliHeadless = bool.fromEnvironment('SANDBOXED_HEADLESS');
const cliRecording = cliHeadless && bool.fromEnvironment('SANDBOXED_RECORDING');
const cliEnabled =
    kDebugMode && (bool.fromEnvironment('SANDBOXED_CLI') || cliHeadless);
