import 'dart:developer' as developer;

// Simple debug log helper
class Logger {
  static void log(String message, {String tag = 'APP'}) {
    developer.log(message, name: tag);
  }

  static void error(String message, {String tag = 'ERROR', Object? error}) {
    developer.log(message, name: tag, error: error);
  }

  static void info(String message) {
    log(message, tag: 'INFO');
  }

  static void debug(String message) {
    log(message, tag: 'DEBUG');
  }

  static void warning(String message) {
    log(message, tag: 'WARNING');
  }
}
