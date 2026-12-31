import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class LocaleController {
  LocaleController._();

  static final LocaleController instance = LocaleController._();

  final ValueNotifier<Locale?> locale = ValueNotifier<Locale?>(null);

  Future<File> _settingsFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, 'settings.json'));
  }

  Future<void> load() async {
    try {
      final file = await _settingsFile();
      if (!await file.exists()) return;

      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;

      final code = decoded['locale'] as String?;
      if (code != null && code.isNotEmpty) {
        locale.value = Locale(code);
      } else {
        locale.value = null;
      }
    } catch (_) {
      // Si el archivo está corrupto o no existe, caemos al idioma del sistema.
    }
  }

  Future<void> setLocale(Locale? next) async {
    locale.value = next;
    try {
      final file = await _settingsFile();
      await file.parent.create(recursive: true);
      await file.writeAsString(
        jsonEncode({'locale': next?.languageCode}),
      );
    } catch (_) {
      // Ignorado para no bloquear la UI si falla la escritura.
    }
  }
}
