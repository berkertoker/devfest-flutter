import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../data/models/locale_model.dart';
import '../../data/repositories/locale_repository.dart';

class LocaleService extends GetxService {
  final LocaleRepository _repository = LocaleRepository();

  final locales = <LocaleModel>[].obs;
  final selectedLocale = Rxn<LocaleModel>();
  final isLoading = false.obs;
  final hasError = false.obs;

  String? get currentLocaleCode => selectedLocale.value?.code;

  Future<LocaleService> init() async {
    await loadLocales();
    return this;
  }

  Future<void> loadLocales() async {
    isLoading.value = true;
    hasError.value = false;

    try {
      final result = await _repository.getLocales();
      locales.value = result;

      // Set default locale if not already selected
      if (selectedLocale.value == null && result.isNotEmpty) {
        final defaultLocale = _repository.getDefaultLocale(result);
        selectedLocale.value = defaultLocale ?? result.first;
      }
    } catch (e) {
      hasError.value = true;
      debugPrint('Failed to load locales: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void changeLocale(LocaleModel locale) {
    if (selectedLocale.value?.code != locale.code) {
      selectedLocale.value = locale;
    }
  }

  void changeLocaleByCode(String code) {
    try {
      final locale = locales.firstWhere((l) => l.code == code);
      changeLocale(locale);
    } catch (e) {
      debugPrint('Locale not found: $code');
    }
  }
}
