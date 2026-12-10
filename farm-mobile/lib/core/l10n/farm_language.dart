import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'khmer_strings.dart';

final _placeholder = RegExp(r'\{(\w+)\}');

enum FarmLocale {
  khmer('km', 'ខ្មែរ'),
  english('en', 'English');

  const FarmLocale(this.code, this.label);
  final String code;
  final String label;
}

class FarmLanguageController extends ChangeNotifier {
  static const _key = 'farmz.language';
  static const _storage = FlutterSecureStorage();
  FarmLocale _selected = FarmLocale.khmer;
  bool _changed = false;
  bool _disposed = false;
  Future<void> _pendingWrite = Future<void>.value();

  FarmLocale get selected => _selected;
  Locale get locale => Locale(selected.code);

  Future<void> load() async {
    try {
      final value = await _storage.read(key: _key);
      if (_disposed || _changed || value != FarmLocale.english.code) return;
      _selected = FarmLocale.english;
      notifyListeners();
    } on PlatformException {
      // The in-memory locale remains available if storage is unavailable.
    } on MissingPluginException {
      // The host may not provide secure storage.
    }
  }

  void select(FarmLocale value) {
    _changed = true;
    _selected = value;
    notifyListeners();
    _pendingWrite = _pendingWrite.then((_) => _save(value));
  }

  Future<void> _save(FarmLocale value) async {
    try {
      await _storage.write(key: _key, value: value.code);
    } on PlatformException {
      // Keep the selected locale for this session.
    } on MissingPluginException {
      // The host may not provide secure storage.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class FarmLanguage extends InheritedWidget {
  FarmLanguage({super.key, required this.controller, required super.child})
    : selected = controller.selected;

  final FarmLanguageController controller;
  final FarmLocale selected;

  static FarmLanguage of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FarmLanguage>()!;

  @override
  bool updateShouldNotify(FarmLanguage oldWidget) =>
      selected != oldWidget.selected;
}

extension FarmTranslation on BuildContext {
  String demoText(String text) {
    final khmer = Localizations.localeOf(this).languageCode == 'km';
    return khmer ? khmerDemoUnits[text] ?? text : englishDemoText[text] ?? text;
  }

  String statusLabel(String code) {
    if (!statusCodes.contains(code)) return code;
    final label = code.toLowerCase().replaceAll('_', ' ');
    final english = label[0].toUpperCase() + label.substring(1);
    return Localizations.localeOf(this).languageCode == 'km'
        ? khmerStrings[code] ?? english
        : english;
  }

  String tr(String message, [Map<String, Object> values = const {}]) {
    final translation = Localizations.localeOf(this).languageCode == 'km'
        ? khmerStrings[message] ?? message
        : message;
    return translation.replaceAllMapped(
      _placeholder,
      (match) => values[match[1]]?.toString() ?? match[0]!,
    );
  }
}

class FarmLanguageButton extends StatelessWidget {
  const FarmLanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = FarmLanguage.of(context).selected;
    return Tooltip(
      message: context.tr('Language'),
      child: FilledButton.tonalIcon(
        onPressed: () => _chooseLanguage(context),
        icon: const Icon(CupertinoIcons.globe, size: 18),
        label: Text(locale.code.toUpperCase()),
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          visualDensity: VisualDensity.standard,
        ),
      ),
    );
  }

  static Future<void> _chooseLanguage(BuildContext context) async {
    final language = FarmLanguage.of(context);
    final selected = await showModalBottomSheet<FarmLocale>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 480),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  sheetContext.tr('Language'),
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 8),
              for (final locale in FarmLocale.values)
                ListTile(
                  title: Text(locale.label),
                  selected: language.selected == locale,
                  trailing: language.selected == locale
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () => Navigator.pop(sheetContext, locale),
                ),
            ],
          ),
        ),
      ),
    );
    if (context.mounted && selected != null && selected != language.selected) {
      language.controller.select(selected);
    }
  }
}

class FarmLanguageTile extends StatelessWidget {
  const FarmLanguageTile({super.key});

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(CupertinoIcons.globe),
    title: Text(context.tr('Language')),
    subtitle: Text(FarmLanguage.of(context).selected.label),
    trailing: const Icon(CupertinoIcons.chevron_forward, size: 16),
    onTap: () => FarmLanguageButton._chooseLanguage(context),
  );
}
