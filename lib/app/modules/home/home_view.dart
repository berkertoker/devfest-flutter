import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'home_controller.dart';
import '../../core/widgets/post_card.dart';
import '../../core/widgets/loading_widget.dart' as widgets;
import '../../routes/app_routes.dart';
import '../../data/models/locale_model.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DevFest Blog'),
        actions: [
          // Locale dropdown
          Obx(() {
            final locales = controller.locales;
            final selectedLocale = controller.selectedLocale;

            if (locales.isEmpty) return const SizedBox.shrink();

            return PopupMenuButton<LocaleModel>(
              icon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.language),
                  const SizedBox(width: 4),
                  Text(
                    selectedLocale?.code.toUpperCase() ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              tooltip: 'Change language',
              onSelected: controller.changeLocale,
              itemBuilder: (context) => locales
                  .map(
                    (locale) => PopupMenuItem<LocaleModel>(
                      value: locale,
                      child: Row(
                        children: [
                          if (selectedLocale?.code == locale.code)
                            const Icon(Icons.check, size: 18)
                          else
                            const SizedBox(width: 18),
                          const SizedBox(width: 8),
                          Text(locale.name),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            );
          }),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.refreshPosts,
          ),
        ],
      ),
      body: Column(
        children: [
          // Category filter chips
          Obx(() {
            if (controller.categories.isEmpty) return const SizedBox.shrink();

            return SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  // All posts chip
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('All'),
                      selected: controller.selectedCategoryId.value == null,
                      onSelected: (_) => controller.clearFilter(),
                    ),
                  ),
                  // Category chips
                  ...controller.categories.map((category) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(category.name),
                        selected:
                            controller.selectedCategoryId.value == category.id,
                        onSelected: (_) =>
                            controller.filterByCategory(category.id),
                      ),
                    );
                  }),
                ],
              ),
            );
          }),

          // Posts list
          Expanded(
            child: Obx(() {
              // Loading state
              if (controller.isLoading.value && controller.posts.isEmpty) {
                return const widgets.LoadingWidget(message: 'Loading posts...');
              }

              // Error state
              if (controller.hasError.value && controller.posts.isEmpty) {
                return widgets.ErrorWidget(
                  message: controller.errorMessage.value,
                  onRetry: controller.refreshPosts,
                );
              }

              // Empty state
              if (controller.posts.isEmpty) {
                return const widgets.EmptyWidget(
                  message: 'No posts found',
                  icon: Icons.article_outlined,
                );
              }

              // Posts list with pagination
              return RefreshIndicator(
                onRefresh: controller.refreshPosts,
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollEndNotification &&
                        notification.metrics.extentAfter < 200) {
                      controller.loadMorePosts();
                    }
                    return false;
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: controller.posts.length +
                        (controller.hasNextPage.value ? 1 : 0),
                    itemBuilder: (context, index) {
                      // Loading more indicator
                      if (index >= controller.posts.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      final post = controller.posts[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: PostCard(
                          post: post,
                          onTap: () => Get.toNamed(
                            AppRoutes.postDetail.replaceAll(':id', '${post.id}'),
                            arguments: post,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
