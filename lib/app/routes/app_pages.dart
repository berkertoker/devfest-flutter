import 'package:get/get.dart';
import 'app_routes.dart';
import '../modules/home/home_binding.dart';
import '../modules/home/home_view.dart';
import '../modules/post_detail/post_detail_binding.dart';
import '../modules/post_detail/post_detail_view.dart';

class AppPages {
  static const initial = AppRoutes.home;

  static final routes = [
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.postDetail,
      page: () => const PostDetailView(),
      binding: PostDetailBinding(),
    ),
  ];
}
