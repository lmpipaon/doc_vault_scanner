// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ScanOnly';

  @override
  String get appTagline => 'Just a scanner. Local and discreet.';

  @override
  String get aboutSummary =>
      'No accounts, no cloud, no ads. Your documents never leave this device.';

  @override
  String get aboutSimplicity =>
      'Built to open, scan, and save in seconds, with no unnecessary menus.';

  @override
  String get aboutPrivacyNote =>
      'Scanning and OCR run on-device (via Google Play Services). No documents are uploaded to any server.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'System language';

  @override
  String get languageEs => 'Español';

  @override
  String get languageEn => 'English';

  @override
  String get languageEu => 'Euskara';

  @override
  String get futureSettingsHint =>
      'Future local options (export, OCR, etc.) will go here.';

  @override
  String get aboutTitle => 'About';

  @override
  String get viewLicenses => 'Open-source licenses';

  @override
  String get aboutDeveloper => 'Developer: Luis Pipaon (LPGaratzen)';

  @override
  String get aboutAiDisclosure =>
      'AI-assisted development. All processing runs locally.';
}
