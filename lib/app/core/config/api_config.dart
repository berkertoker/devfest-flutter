class ApiConfig {
  static const String baseUrl = 'http://192.168.1.102:1337';
  static const String apiUrl = '$baseUrl/api';

  // Endpoints
  static const String posts = '/posts';
  static const String categories = '/categories';
  static const String authors = '/authors';
  static const String locales = '/i18n/locales';

  // Query params for pagination
  static const int pageSize = 10;
}
