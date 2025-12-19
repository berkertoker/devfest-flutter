import 'package:flutter/foundation.dart' show debugPrint;
import 'package:get/get.dart';
import '../../core/services/locale_service.dart';
import '../../data/models/post_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/locale_model.dart';
import '../../data/repositories/post_repository.dart';
import '../../data/repositories/category_repository.dart';

class HomeController extends GetxController {
  final PostRepository _postRepository = PostRepository();
  final CategoryRepository _categoryRepository = CategoryRepository();
  final LocaleService _localeService = Get.find<LocaleService>();

  // Posts state
  final posts = <Post>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;

  // Pagination state
  final currentPage = 1.obs;
  final hasNextPage = true.obs;
  final totalPosts = 0.obs;

  // Categories for filtering
  final categories = <Category>[].obs;
  final selectedCategoryId = Rxn<int>();

  // Locale state (from service)
  List<LocaleModel> get locales => _localeService.locales;
  LocaleModel? get selectedLocale => _localeService.selectedLocale.value;
  String? get currentLocaleCode => _localeService.currentLocaleCode;

  @override
  void onInit() {
    super.onInit();

    // Listen to locale changes
    ever(_localeService.selectedLocale, (_) {
      _onLocaleChanged();
    });

    loadCategories();
    loadPosts();
  }

  void _onLocaleChanged() {
    // Reload data when locale changes
    loadCategories();
    loadPosts(refresh: true);
  }

  void changeLocale(LocaleModel locale) {
    _localeService.changeLocale(locale);
  }

  Future<void> loadCategories() async {
    try {
      final response = await _categoryRepository.getCategories(
        locale: currentLocaleCode,
      );
      categories.value = response.data;
    } catch (e) {
      // Silent fail for categories
      debugPrint('Failed to load categories: $e');
    }
  }

  Future<void> loadPosts({bool refresh = false}) async {
    if (refresh) {
      currentPage.value = 1;
      hasNextPage.value = true;
    }

    if (isLoading.value || isLoadingMore.value) return;

    if (refresh || currentPage.value == 1) {
      isLoading.value = true;
    } else {
      isLoadingMore.value = true;
    }

    hasError.value = false;
    errorMessage.value = '';

    try {
      final response = await _postRepository.getPosts(
        page: currentPage.value,
        categoryId: selectedCategoryId.value,
        locale: currentLocaleCode,
      );

      if (refresh || currentPage.value == 1) {
        posts.value = response.data;
      } else {
        posts.addAll(response.data);
      }

      hasNextPage.value = response.meta.pagination.hasNextPage;
      totalPosts.value = response.meta.pagination.total;
    } catch (e) {
      hasError.value = true;
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMorePosts() async {
    if (!hasNextPage.value || isLoadingMore.value) return;

    currentPage.value++;
    await loadPosts();
  }

  Future<void> refreshPosts() async {
    await loadPosts(refresh: true);
  }

  void filterByCategory(int? categoryId) {
    selectedCategoryId.value = categoryId;
    loadPosts(refresh: true);
  }

  void clearFilter() {
    selectedCategoryId.value = null;
    loadPosts(refresh: true);
  }
}
