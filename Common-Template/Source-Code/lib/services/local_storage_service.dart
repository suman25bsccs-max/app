import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

class LocalStorageService {
  static const _fileName = 'leak_alert_state.json';

  File _resolveFile() {
    return File('${Directory.systemTemp.path}${Platform.pathSeparator}$_fileName');
  }

  Future<Map<String, dynamic>> readState() async {
    if (kIsWeb) return {};
    try {
      final file = _resolveFile();
      if (!await file.exists()) return {};
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return {};
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // Fallback to defaults if storage is unavailable.
    }
    return {};
  }

  Future<void> writeState(Map<String, dynamic> state) async {
    if (kIsWeb) return;
    try {
      final file = _resolveFile();
      await file.writeAsString(jsonEncode(state));
    } catch (_) {
      // Ignore write failures in restricted environments.
    }
  }
}
