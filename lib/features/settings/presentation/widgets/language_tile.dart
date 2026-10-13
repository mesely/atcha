import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_locale.dart';
import '../../../../design/design.dart';
import '../../../../l10n/locale_registry.dart';

/// "Dil": the app language, or the phone's. Each language is listed in its
/// own name, so anyone can find theirs whatever the app shows right now.
class LanguageTile extends ConsumerWidget {
  const LanguageTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final chosen = ref.watch(appLocaleProvider);
    final shown = atchaLocaleFor(Localizations.localeOf(context));
    return AtchaListTile(
      key: const ValueKey('settings-language'),
      leading: AtchaIcons.language,
      title: l10n.settingsLanguage,
      value: chosen == null
          ? l10n.settingsLanguageSystem
          : shown?.nativeName ?? chosen.toLanguageTag(),
      onPressed: () => unawaited(
        showAtchaBottomSheet<void>(
          context,
          title: l10n.settingsLanguage,
          builder: (sheet) => _LanguageList(chosen: chosen),
        ),
      ),
    );
  }
}

class _LanguageList extends ConsumerWidget {
  const _LanguageList({required this.chosen});

  final Locale? chosen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    Future<void> pick(Locale? locale) async {
      Navigator.of(context).pop();
      await ref.read(appLocaleProvider.notifier).set(locale);
    }

    Widget row(String title, Locale? locale, {String? subtitle}) {
      final selected = chosen == locale;
      return AtchaListTile(
        key: ValueKey('language-${locale?.toLanguageTag() ?? 'system'}'),
        title: title,
        subtitle: subtitle,
        trailing: selected
            ? Icon(
                AtchaIcons.check,
                size: AtchaIcons.scaled(context, 20),
                color: context.colors.rose,
                semanticLabel: l10n.settingsLanguageSelected,
              )
            : null,
        onPressed: selected ? null : () => unawaited(pick(locale)),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row(l10n.settingsLanguageSystem, null),
        for (final l in atchaLocales)
          row(
            pickerLanguageName(l),
            l.locale,
            subtitle: l.content == ContentDepth.core
                ? l10n.settingsLanguageCoreContent
                : null,
          ),
      ],
    );
  }
}

/// A language's name in this picker only. Ukrainian carries its flag here, as
/// asked for the language choice; settings summaries and the rest of the app
/// show the plain name, and no other language gets a flag.
String pickerLanguageName(AtchaLocale l) =>
    l.locale.languageCode == 'uk' ? '🇺🇦 ${l.nativeName}' : l.nativeName;
