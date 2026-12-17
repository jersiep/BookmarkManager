import 'package:go_router/go_router.dart';

import '../models/bookmark_section.dart';
import '../providers/user_session_provider.dart';
import '../screens/app_shell_screen.dart';
import '../screens/graph_screen.dart';
import '../screens/login_screen.dart';
import '../screens/section_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/startup_loading_screen.dart';

GoRouter createAppRouter(UserSessionProvider sessionProvider) {
  return GoRouter(
    initialLocation: sessionProvider.isInitializing ? '/loading' : '/login',
    refreshListenable: sessionProvider,
    redirect: (context, state) {
      final onLoadingRoute = state.matchedLocation == '/loading';
      if (sessionProvider.isInitializing) {
        return onLoadingRoute ? null : '/loading';
      }

      final isLoggedIn = sessionProvider.isAuthenticated;
      final onLoginRoute = state.matchedLocation == '/login';

      if (!isLoggedIn && !onLoginRoute) {
        return '/login';
      }
      if (isLoggedIn && (onLoginRoute || onLoadingRoute)) {
        final first = sessionProvider.user?.firstEnabledSection;
        return switch (first) {
          BookmarkSection.youtube => '/youtube',
          BookmarkSection.chrome => '/chrome',
          null => '/settings',
        };
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/loading',
        builder: (context, state) => const StartupLoadingScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShellScreen(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/youtube',
                builder: (context, state) =>
                    const SectionScreen(section: BookmarkSection.youtube),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/chrome',
                builder: (context, state) =>
                    const SectionScreen(section: BookmarkSection.chrome),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/graph',
                builder: (context, state) => const GraphScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
