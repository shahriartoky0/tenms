import 'dart:developer' as developer;

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:logger/logger.dart';

/// The app's one logger. Release builds emit nothing: request dumps carry
/// tokens and user data that must never sit in the device console.
///
/// Output goes through `dart:developer` `log()` rather than `print()`, which
/// Android logcat truncates on long lines (a full response body, say).
Logger createAppLogger({required bool enabled}) => Logger(
  level: (kReleaseMode || !enabled) ? Level.off : Level.trace,
  printer: PrettyPrinter(methodCount: 0, errorMethodCount: 8, lineLength: 120),
  output: DeveloperLogOutput(),
);

class DeveloperLogOutput extends LogOutput {
  @override
  void output(OutputEvent event) {
    for (final line in event.lines) {
      developer.log(line, name: 'App');
    }
  }
}
