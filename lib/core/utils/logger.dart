import 'package:flutter/foundation.dart';

void dLog(String message, [Object? data]) {
  if (kDebugMode) {
    // ignore: avoid_print
    print('[DEBUG] $message${data != null ? ' -> $data' : ''}');
  }
}

