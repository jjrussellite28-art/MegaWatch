import 'dart:io';

import 'package:flutter/foundation.dart';

/// Windows only: NVIDIA RTX video upscaling through mpv's d3d11vpp filter.
/// The on/off choice is remembered by a marker file in %APPDATA%.
class RtxUpscale {
  RtxUpscale._();

  static bool get available => !kIsWeb && Platform.isWindows;

  static File? _marker() {
    try {
      final appData = Platform.environment['APPDATA'];
      if (appData == null || appData.isEmpty) return null;
      return File('$appData\\megawatch-rtx.txt');
    } catch (_) {
      return null;
    }
  }

  static bool _read() {
    if (!available) return false;
    try {
      return _marker()?.existsSync() ?? false;
    } catch (_) {
      return false;
    }
  }

  static final ValueNotifier<bool> enabled = ValueNotifier<bool>(_read());

  static void toggle() {
    final next = !enabled.value;
    try {
      final f = _marker();
      if (f != null) {
        if (next) {
          f.writeAsStringSync('');
        } else if (f.existsSync()) {
          f.deleteSync();
        }
      }
    } catch (_) {}
    enabled.value = next;
  }
}
