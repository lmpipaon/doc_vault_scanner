// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'ScanOnly';

  @override
  String get appTagline => 'Solo escáner. Local y discreto.';

  @override
  String get aboutSummary =>
      'Sin cuentas, sin nube y sin anuncios. Tus documentos nunca salen de este dispositivo.';

  @override
  String get aboutSimplicity =>
      'Diseñada para abrir, escanear y guardar en segundos, sin menús innecesarios.';

  @override
  String get aboutPrivacyNote =>
      'El escáner y el OCR se ejecutan en el dispositivo (mediante Google Play Services). No se envían documentos a ningún servidor.';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get languageSystem => 'Idioma del sistema';

  @override
  String get languageEs => 'Español';

  @override
  String get languageEn => 'English';

  @override
  String get languageEu => 'Euskara';

  @override
  String get futureSettingsHint =>
      'Aquí irán futuras opciones locales (exportación, OCR, etc.).';

  @override
  String get aboutTitle => 'Acerca de';

  @override
  String get viewLicenses => 'Licencias de código abierto';

  @override
  String get aboutDeveloper => 'Desarrollador: Luis Pipaon (LPGaratzen)';

  @override
  String get aboutAiDisclosure =>
      'Desarrollo asistido por IA. Todo el procesamiento se realiza en local.';
}
