// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Basque (`eu`).
class AppLocalizationsEu extends AppLocalizations {
  AppLocalizationsEu([String locale = 'eu']) : super(locale);

  @override
  String get appTitle => 'ScanOnly';

  @override
  String get appTagline => 'Eskanerra besterik ez. Lokala eta diskretua.';

  @override
  String get aboutSummary =>
      'Konturik gabe, hodeirik gabe eta iragarkirik gabe. Zure dokumentuak ez dira gailu honetatik ateratzen.';

  @override
  String get aboutSimplicity =>
      'Segundotan ireki, eskaneatu eta gordetzeko egina, alferrikako menurik gabe.';

  @override
  String get aboutPrivacyNote =>
      'Eskanerra eta OCRa gailuan bertan egiten dira (Google Play Services bidez). Ez da dokumenturik zerbitzarira igotzen.';

  @override
  String get settingsTitle => 'Ezarpenak';

  @override
  String get languageLabel => 'Hizkuntza';

  @override
  String get languageSystem => 'Sistemaren hizkuntza';

  @override
  String get languageEs => 'Español';

  @override
  String get languageEn => 'English';

  @override
  String get languageEu => 'Euskara';

  @override
  String get futureSettingsHint =>
      'Etorkizuneko aukera lokalak (esportazioa, OCRa, etab.) hemen joango dira.';

  @override
  String get aboutTitle => 'Honi buruz';

  @override
  String get viewLicenses => 'Kode irekiko lizentziak';

  @override
  String get aboutDeveloper => 'Garatzailea: Luis Pipaon (LPGaratzen)';

  @override
  String get aboutAiDisclosure =>
      'AA bidez lagundutako garapena. Prozesamendu guztia lokalean egiten da.';
}
