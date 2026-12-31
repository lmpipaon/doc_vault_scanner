import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ScannedDoc {
  final String id;
  final String title;
  final String fileName;
  final String ocrText;
  final DateTime createdAt;

  ScannedDoc({
    required this.id,
    required this.title,
    required this.fileName,
    required this.ocrText,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'fileName': fileName,
        'ocrText': ocrText,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ScannedDoc.fromJson(Map<String, dynamic> json) => ScannedDoc(
        id: json['id'] as String,
        title: json['title'] as String,
        fileName: json['fileName'] as String,
        ocrText: json['ocrText'] as String? ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class VaultService {
  Future<Directory> _vaultDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'doc_vault'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<File> _indexFile() async {
    final dir = await _vaultDir();
    return File(p.join(dir.path, 'index.json'));
  }

  Future<List<ScannedDoc>> listDocs() async {
    final index = await _indexFile();
    if (!await index.exists()) return [];
    try {
      final raw = await index.readAsString();
      if (raw.trim().isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => ScannedDoc.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (_) {
      return [];
    }
  }

  Future<ScannedDoc> saveScan({
    required File tempImage,
    required String ocrText,
    String? title,
  }) async {
    final dir = await _vaultDir();
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final ext = p.extension(tempImage.path).isEmpty
        ? '.jpg'
        : p.extension(tempImage.path);
    final fileName = 'scan_$id$ext';
    final destFile = File(p.join(dir.path, fileName));

    await tempImage.copy(destFile.path);
    try {
      if (await tempImage.exists()) {
        await tempImage.delete();
      }
    } catch (_) {}

    final doc = ScannedDoc(
      id: id,
      title: (title == null || title.trim().isEmpty)
          ? 'Documento $id'
          : title.trim(),
      fileName: fileName,
      ocrText: ocrText,
      createdAt: DateTime.now(),
    );

    final docs = await listDocs();
    docs.insert(0, doc);
    await _writeIndex(docs);
    return doc;
  }

  Future<ScannedDoc> savePdfScan({
    required File tempPdf,
    required String ocrText,
    String? title,
  }) async {
    final dir = await _vaultDir();
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final fileName = 'scan_$id.pdf';
    final destFile = File(p.join(dir.path, fileName));

    await tempPdf.copy(destFile.path);
    try {
      if (await tempPdf.exists()) {
        await tempPdf.delete();
      }
    } catch (_) {}

    final doc = ScannedDoc(
      id: id,
      title: (title == null || title.trim().isEmpty)
          ? 'PDF $id'
          : title.trim(),
      fileName: fileName,
      ocrText: ocrText,
      createdAt: DateTime.now(),
    );

    final docs = await listDocs();
    docs.insert(0, doc);
    await _writeIndex(docs);
    return doc;
  }

  Future<File> resolveFile(ScannedDoc doc) async {
    final dir = await _vaultDir();
    return File(p.join(dir.path, doc.fileName));
  }

  Future<void> deleteDoc(ScannedDoc doc) async {
    final file = await resolveFile(doc);
    if (await file.exists()) {
      await file.delete();
    }
    final docs = await listDocs();
    docs.removeWhere((d) => d.id == doc.id);
    await _writeIndex(docs);
  }

  Future<void> _writeIndex(List<ScannedDoc> docs) async {
    final index = await _indexFile();
    await index.writeAsString(jsonEncode(docs.map((d) => d.toJson()).toList()));
  }
}
