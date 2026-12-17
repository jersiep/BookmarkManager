import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/bookmark_section.dart';
import '../providers/bookmark_provider.dart';
import '../providers/user_session_provider.dart';
import '../theme/app_theme.dart';

class AppShellScreen extends StatelessWidget {
  const AppShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final session = context.watch<UserSessionProvider>();
    final bookmarks = context.watch<BookmarkProvider>();
    final user = session.user;

    final ytEnabled = user?.youtubeEnabled ?? false;
    final chromeEnabled = user?.chromeEnabled ?? false;
    final ytPending = bookmarks.hasPendingChangesFor(BookmarkSection.youtube);
    final chromePending = bookmarks.hasPendingChangesFor(
      BookmarkSection.chrome,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= AppTheme.wideLayoutBreakpoint;

        if (isWide) {
          return Scaffold(
            resizeToAvoidBottomInset: false,
            body: SafeArea(
              top: false,
              bottom: false,
              child: Row(
                children: <Widget>[
                  NavigationRail(
                    selectedIndex: navigationShell.currentIndex,
                    labelType: NavigationRailLabelType.all,
                    leading: Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/images/app_icon.png',
                          width: 38,
                          height: 38,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    onDestinationSelected: (index) =>
                        navigationShell.goBranch(index),
                    destinations: <NavigationRailDestination>[
                      NavigationRailDestination(
                        icon: _DestinationIcon(
                          icon: Icons.play_circle_outline,
                          enabled: ytEnabled,
                          hasPending: ytPending,
                        ),
                        selectedIcon: _DestinationIcon(
                          icon: Icons.play_circle_filled,
                          enabled: ytEnabled,
                          hasPending: ytPending,
                        ),
                        label: Text(l10n.navYouTube),
                      ),
                      NavigationRailDestination(
                        icon: _DestinationIcon(
                          icon: Icons.bookmarks_outlined,
                          enabled: chromeEnabled,
                          hasPending: chromePending,
                        ),
                        selectedIcon: _DestinationIcon(
                          icon: Icons.bookmarks,
                          enabled: chromeEnabled,
                          hasPending: chromePending,
                        ),
                        label: Text(l10n.navChrome),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.settings_outlined),
                        selectedIcon: const Icon(Icons.settings),
                        label: Text(l10n.navSettings),
                      ),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: navigationShell),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          resizeToAvoidBottomInset: false,
          body: navigationShell,
          bottomNavigationBar: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) => navigationShell.goBranch(index),
            destinations: <NavigationDestination>[
              NavigationDestination(
                icon: _DestinationIcon(
                  icon: Icons.play_circle_outline,
                  enabled: ytEnabled,
                  hasPending: ytPending,
                ),
                selectedIcon: _DestinationIcon(
                  icon: Icons.play_circle_filled,
                  enabled: ytEnabled,
                  hasPending: ytPending,
                ),
                label: l10n.navYouTube,
              ),
              NavigationDestination(
                icon: _DestinationIcon(
                  icon: Icons.bookmarks_outlined,
                  enabled: chromeEnabled,
                  hasPending: chromePending,
                ),
                selectedIcon: _DestinationIcon(
                  icon: Icons.bookmarks,
                  enabled: chromeEnabled,
                  hasPending: chromePending,
                ),
                label: l10n.navChrome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings),
                label: l10n.navSettings,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DestinationIcon extends StatelessWidget {
  const _DestinationIcon({
    required this.icon,
    required this.enabled,
    required this.hasPending,
  });

  final IconData icon;
  final bool enabled;
  final bool hasPending;

  @override
  Widget build(BuildContext context) {
    final baseIcon = enabled
        ? Icon(icon)
        : Opacity(opacity: 0.45, child: Icon(icon));

    if (!enabled) {
      return Badge(
        smallSize: 8,
        backgroundColor: Theme.of(context).colorScheme.outline,
        child: baseIcon,
      );
    }

    if (hasPending) {
      return Badge(
        smallSize: 8,
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: baseIcon,
      );
    }

    return baseIcon;
  }
}
