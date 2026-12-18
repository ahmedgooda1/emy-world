import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/game_state.dart';

/// One versioned JSON file, written to a temp file and renamed into place so a
/// kill mid-write can never leave a half save behind.
class SaveRepository {
  static String? _webMemory;

  String get _fileName => 'save.json';

  Future<File> _file() async {
    final Directory base = await getApplicationSupportDirectory();
    final Directory dir = Directory('${base.path}/emy_world');
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return File('${dir.path}/$_fileName');
  }

  Future<void> write(GameState state) async {
    final String payload = jsonEncode(state.toJson());
    if (kIsWeb) {
      _webMemory = payload;
      return;
    }
    final File file = await _file();
    final File temp = File('${file.path}.tmp');
    await temp.writeAsString(payload, flush: true);
    await temp.rename(file.path);
  }

  Future<GameState?> read() async {
    try {
      String? payload;
      if (kIsWeb) {
        payload = _webMemory;
      } else {
        final File file = await _file();
        if (await file.exists()) payload = await file.readAsString();
      }
      if (payload == null || payload.isEmpty) return null;
      final Object? decoded = jsonDecode(payload);
      if (decoded is! Map<String, dynamic>) return null;
      return GameState.fromJson(decoded);
    } on Object catch (error, stack) {
      debugPrint('save read failed: $error\n$stack');
      return null;
    }
  }

  Future<void> clear() async {
    if (kIsWeb) {
      _webMemory = null;
      return;
    }
    final File file = await _file();
    if (await file.exists()) await file.delete();
  }
}

final Provider<SaveRepository> saveRepositoryProvider =
    Provider<SaveRepository>((Ref ref) => SaveRepository());
