import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

import '../locale_controller.dart';
import 'about_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = LocaleController.instance;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ValueListenableBuilder<Locale?>(
        valueListenable: controller.locale,
        builder: (context, current, _) {
          final currentCode = current?.languageCode;

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text(
                  l10n.languageLabel,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ),
              RadioGroup<String?>(
                groupValue: currentCode,
                onChanged: (value) {
                  controller.setLocale(value == null ? null : Locale(value));
                },
                child: Column(
                  children: [
                    RadioListTile<String?>(
                      title: Text(l10n.languageSystem),
                      value: null,
                    ),
                    RadioListTile<String?>(
                      title: Text(l10n.languageEs),
                      value: 'es',
                    ),
                    RadioListTile<String?>(
                      title: Text(l10n.languageEn),
                      value: 'en',
                    ),
                    RadioListTile<String?>(
                      title: Text(l10n.languageEu),
                      value: 'eu',
                    ),
                  ],
                ),
              ),
              const Divider(height: 24),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(l10n.aboutTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AboutPage(),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
