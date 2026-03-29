import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/localization_service.dart';
import '../../core/constants/app_constants.dart';
import 'repository_providers.dart';

/// Provider for the currently selected language code
final selectedLanguageProvider = StateNotifierProvider<LanguageNotifier, String>((ref) {
  return LanguageNotifier(ref);
});

/// Notifier to manage language selection and persistence
class LanguageNotifier extends StateNotifier<String> {
  final Ref _ref;

  LanguageNotifier(this._ref) : super('en') {
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    final storage = _ref.read(secureStorageProvider);
    final savedLang = await storage.read(key: AppConstants.languageKey);
    if (savedLang != null && AppConstants.supportedLanguages.contains(savedLang)) {
      state = savedLang;
    }
  }

  Future<void> setLanguage(String langCode) async {
    if (AppConstants.supportedLanguages.contains(langCode)) {
      state = langCode;
      final storage = _ref.read(secureStorageProvider);
      await storage.write(key: AppConstants.languageKey, value: langCode);
    }
  }
}

/// A helper class that provides a translation function
class Translator {
  final String langCode;
  Translator(this.langCode);

  /// Translate a key using the LocalizationService
  String t(String key) => LocalizationService.translate(key, langCode);
}

/// Provider that exposes a Translator instance
final translatorProvider = Provider<Translator>((ref) {
  final langCode = ref.watch(selectedLanguageProvider);
  return Translator(langCode);
});
