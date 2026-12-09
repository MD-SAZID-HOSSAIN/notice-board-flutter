import 'package:go_router/go_router.dart';
import 'package:notice_board/features/notices/presentation/notices_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

/// Route paths. The app has a single screen.
abstract final class AppRoutes {
  static const String notices = '/';
}

/// The app router, kept alive for the whole run.
@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.notices,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.notices,
        builder: (context, state) => const NoticesScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
