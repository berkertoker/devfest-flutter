import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'post_detail_controller.dart';
import '../../core/config/api_config.dart';
import '../../core/widgets/loading_widget.dart' as widgets;

class PostDetailView extends GetView<PostDetailController> {
  const PostDetailView({super.key});

  String _getImageUrl(String? url) {
    if (url == null) return '';
    if (url.startsWith('http')) return url;
    return '${ApiConfig.baseUrl}$url';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        // Loading state
        if (controller.isLoading.value && controller.post.value == null) {
          return const widgets.LoadingWidget(message: 'Loading post...');
        }

        // Error state
        if (controller.hasError.value && controller.post.value == null) {
          return Scaffold(
            appBar: AppBar(),
            body: widgets.ErrorWidget(
              message: controller.errorMessage.value,
              onRetry: controller.reloadPost,
            ),
          );
        }

        final post = controller.post.value;
        if (post == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const widgets.EmptyWidget(message: 'Post not found'),
          );
        }

        return CustomScrollView(
          slivers: [
            // App bar with cover image
            SliverAppBar(
              expandedHeight: post.coverUrl != null ? 250 : 0,
              pinned: true,
              flexibleSpace: post.coverUrl != null
                  ? FlexibleSpaceBar(
                      background: CachedNetworkImage(
                        imageUrl: _getImageUrl(post.coverUrl),
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceVariant,
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceVariant,
                          child: const Icon(Icons.image_not_supported),
                        ),
                      ),
                    )
                  : null,
            ),

            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category
                    if (post.category != null)
                      Chip(
                        label: Text(post.category!.name),
                        backgroundColor:
                            Theme.of(context).colorScheme.primaryContainer,
                      ),

                    const SizedBox(height: 16),

                    // Title
                    Text(
                      post.title,
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    ),

                    const SizedBox(height: 16),

                    // Author and date row
                    Row(
                      children: [
                        if (post.author != null) ...[
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .primaryContainer,
                            backgroundImage: post.author!.avatarUrl != null
                                ? CachedNetworkImageProvider(
                                    _getImageUrl(post.author!.avatarUrl),
                                  )
                                : null,
                            child: post.author!.avatarUrl == null
                                ? Text(
                                    post.author!.name[0].toUpperCase(),
                                    style: const TextStyle(fontSize: 16),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                post.author!.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              if (post.publishedAt != null)
                                Text(
                                  DateFormat.yMMMMd().format(post.publishedAt!),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withOpacity(0.6),
                                      ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 24),

                    // Content
                    if (post.content != null)
                      SelectableText(
                        post.content!,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              height: 1.7,
                            ),
                      ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
