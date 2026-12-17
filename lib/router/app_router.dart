import 'package:go_router/go_router.dart';

import '../models/bookmark_section.dart';
import '../providers/user_session_provider.dart';
import '../screens/app_shell_screen.dart';
import '../screens/login_screen.dart';
import '../screens/section_screen.dart';
import '../screens/settings_screen.dart';

GoRouter createAppRouter(UserSessionProvider sessionProvider) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: sessionProvider,
    redirect: (context, state) {
      if (sessionProvider.isInitializing) {
        return null;
      }

      final isLoggedIn = sessionProvider.isAuthenticated;
      final onLoginRoute = state.matchedLocation == '/login';

      if (!isLoggedIn && !onLoginRoute) {
        return '/login';
      }
      if (isLoggedIn && onLoginRoute) {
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
