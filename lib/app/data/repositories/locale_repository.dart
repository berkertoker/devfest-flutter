import '../models/locale_model.dart';
import '../providers/strapi_provider.dart';
import '../../core/config/api_config.dart';

class LocaleRepository {
  final StrapiProvider _provider = StrapiProvider();

  Future<List<LocaleModel>> getLocales() async {
    final response = await _provider.get(ApiConfig.locales);

    // /api/i18n/locales returns a direct array, not wrapped in data
    if (response is List) {
      return response
          .map((json) => LocaleModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    // Handle if response is wrapped in data key
    final data = response['data'] ?? response;
    if (data is List) {
      return data
          .map((json) => LocaleModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    return [];
  }

  LocaleModel? getDefaultLocale(List<LocaleModel> locales) {
    try {
      return locales.firstWhere((locale) => locale.isDefault);
    } catch (e) {
      return locales.isNotEmpty ? locales.first : null;
    }
  }
}
