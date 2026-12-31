import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'l10n/app_localizations.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:share_plus/share_plus.dart';

import 'locale_controller.dart';
import 'pages/about_page.dart';
import 'pages/settings_page.dart';
import 'vault_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocaleController.instance.load();
  runApp(const LocalScannerApp());
}

class LocalScannerApp extends StatelessWidget {
  const LocalScannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: LocaleController.instance.locale,
      builder: (context, locale, _) {
        return MaterialApp(
          title: 'ScanOnly',
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: ThemeData(
            colorSchemeSeed: Colors.teal,
            useMaterial3: true,
          ),
          home: const VaultHomePage(),
        );
      },
    );
  }
}

class VaultHomePage extends StatefulWidget {
  const VaultHomePage({super.key});

  @override
  State<VaultHomePage> createState() => _VaultHomePageState();
}

class _VaultHomePageState extends State<VaultHomePage> {
  static const _scannerChannel =
      MethodChannel('es.lpgaratzen.docvault/scanner');

  final _vault = VaultService();
  final _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  List<ScannedDoc> _docs = [];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _recognizer.close();
    super.dispose();
  }

  Future<void> _reload() async {
    final docs = await _vault.listDocs();
    if (!mounted) return;
    setState(() => _docs = docs);
  }

  Future<void> _captureAndOcr() async {
    setState(() => _busy = true);
    try {
      final raw = await _scannerChannel
          .invokeMapMethod<String, dynamic>('scanDocument');
      if (raw == null) return;

      final pdfPath = raw['pdfPath'] as String?;
      final pagePaths =
          (raw['pagePaths'] as List<dynamic>? ?? []).cast<String>();

      final buffer = StringBuffer();
      for (final path in pagePaths) {
        final pageFile = File(path);
        if (!await pageFile.exists()) continue;

        final recognized =
            await _recognizer.processImage(InputImage.fromFile(pageFile));
        if (recognized.text.trim().isNotEmpty) {
          if (buffer.isNotEmpty) buffer.writeln('\n---\n');
          buffer.write(recognized.text.trim());
        }

        try {
          await pageFile.delete();
        } catch (_) {}
      }

      if (pdfPath != null) {
        final tempPdf = File(pdfPath);
        if (await tempPdf.exists()) {
          await _vault.savePdfScan(
            tempPdf: tempPdf,
            ocrText: buffer.toString(),
          );
          await _reload();
          return;
        }
      }

      // Respaldo por si el escáner devolvió páginas JPG sin PDF
      if (pagePaths.isNotEmpty) {
        final firstPage = File(pagePaths.first);
        if (await firstPage.exists()) {
          await _vault.saveScan(
            tempImage: firstPage,
            ocrText: buffer.toString(),
          );
          await _reload();
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al escanear: $e')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _shareDoc(ScannedDoc doc) async {
    final file = await _vault.resolveFile(doc);
    if (!await file.exists()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se encuentra el archivo en la bóveda.')),
      );
      return;
    }

    final isPdf = doc.fileName.toLowerCase().endsWith('.pdf');
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(
            file.path,
            mimeType: isPdf ? 'application/pdf' : 'image/jpeg',
          ),
        ],
        text: doc.ocrText.isNotEmpty ? doc.ocrText : doc.title,
        subject: doc.title,
      ),
    );
  }

  Future<void> _openPreview(ScannedDoc doc) async {
    final file = await _vault.resolveFile(doc);
    if (!mounted) return;

    final exists = file.existsSync();
    final isPdf = doc.fileName.toLowerCase().endsWith('.pdf');

    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(doc.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (exists && !isPdf) Image.file(file),
              if (exists && isPdf)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.picture_as_pdf),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          doc.fileName,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              SelectableText(
                doc.ocrText.isEmpty ? '(Sin texto OCR)' : doc.ocrText,
              ),
            ],
          ),
        ),
        actions: [
          if (exists && isPdf)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _shareDoc(doc);
              },
              child: const Text('Abrir / Compartir PDF'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settingsTitle,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SettingsPage(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: l10n.aboutTitle,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AboutPage(),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busy ? null : _captureAndOcr,
        icon: _busy
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.document_scanner),
        label: Text(_busy ? 'Procesando...' : 'Escanear'),
      ),
      body: _docs.isEmpty
          ? const Center(child: Text('Sin documentos guardados en local.'))
          : ListView.builder(
              itemCount: _docs.length,
              itemBuilder: (context, i) {
                final doc = _docs[i];
                final isPdf = doc.fileName.toLowerCase().endsWith('.pdf');
                return ListTile(
                  leading: Icon(
                    isPdf
                        ? Icons.picture_as_pdf_outlined
                        : Icons.description_outlined,
                  ),
                  title: Text(doc.title),
                  subtitle: Text(
                    doc.ocrText.isEmpty
                        ? 'Sin texto OCR'
                        : doc.ocrText.replaceAll('\n', ' '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.share),
                        tooltip: 'Compartir',
                        onPressed: () => _shareDoc(doc),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Borrar',
                        onPressed: () async {
                          await _vault.deleteDoc(doc);
                          await _reload();
                        },
                      ),
                    ],
                  ),
                  onTap: () => _openPreview(doc),
                );
              },
            ),
    );
  }
}
