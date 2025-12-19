import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../data/models/post_model.dart';
import '../../data/repositories/post_repository.dart';

class PostDetailController extends GetxController {
  final PostRepository _postRepository = PostRepository();

  final post = Rxn<Post>();
  final isLoading = false.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();

    // Check if post was passed as argument
    if (Get.arguments is Post) {
      post.value = Get.arguments as Post;
      // Optionally reload for fresh data
      _loadFullPost();
    } else {
      // Load from ID in route
      final id = int.tryParse(Get.parameters['id'] ?? '');
      if (id != null) {
        loadPost(id);
      }
    }
  }

  Future<void> _loadFullPost() async {
    if (post.value == null) return;

    try {
      final fullPost = await _postRepository.getPost(post.value!.id);
      post.value = fullPost;
    } catch (e) {
      // Silent fail - we already have data
      debugPrint('Failed to reload post: $e');
    }
  }

  Future<void> loadPost(int id) async {
    isLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';

    try {
      final result = await _postRepository.getPost(id);
      post.value = result;
    } catch (e) {
      hasError.value = true;
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void reloadPost() {
    if (post.value != null) {
      loadPost(post.value!.id);
    }
  }
}
