import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/bookmark_section.dart';
import '../providers/bookmark_provider.dart';
import '../providers/user_session_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/background_sync_banner.dart';
import '../widgets/section_brand_icon.dart';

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
                          enabled: ytEnabled,
                          hasPending: ytPending,
                          child: const SectionBrandIcon(
                            section: BookmarkSection.youtube,
                            size: 22,
                          ),
                        ),
                        selectedIcon: _DestinationIcon(
                          enabled: ytEnabled,
                          hasPending: ytPending,
                          child: const SectionBrandIcon(
                            section: BookmarkSection.youtube,
                            size: 24,
                          ),
                        ),
                        label: Text(l10n.navYouTube),
                      ),
                      NavigationRailDestination(
                        icon: _DestinationIcon(
                          enabled: chromeEnabled,
                          hasPending: chromePending,
                          child: const SectionBrandIcon(
                            section: BookmarkSection.chrome,
                            size: 22,
                          ),
                        ),
                        selectedIcon: _DestinationIcon(
                          enabled: chromeEnabled,
                          hasPending: chromePending,
                          child: const SectionBrandIcon(
                            section: BookmarkSection.chrome,
                            size: 24,
                          ),
                        ),
                        label: Text(l10n.navChrome),
                      ),
                      NavigationRailDestination(
                        icon: _DestinationIcon(
                          enabled: ytEnabled || chromeEnabled,
                          hasPending: false,
                          child: const Icon(Icons.hub_outlined),
                        ),
                        selectedIcon: _DestinationIcon(
                          enabled: ytEnabled || chromeEnabled,
                          hasPending: false,
                          child: const Icon(Icons.hub),
                        ),
                        label: Text(l10n.navGraph),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.settings_outlined),
                        selectedIcon: const Icon(Icons.settings),
                        label: Text(l10n.navSettings),
                      ),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: Column(
                      children: <Widget>[
                        Expanded(child: navigationShell),
                        const BackgroundSyncBanner(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          resizeToAvoidBottomInset: false,
          body: Column(
            children: <Widget>[
              Expanded(child: navigationShell),
              const BackgroundSyncBanner(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) => navigationShell.goBranch(index),
            destinations: <NavigationDestination>[
              NavigationDestination(
                icon: _DestinationIcon(
                  enabled: ytEnabled,
                  hasPending: ytPending,
                  child: const SectionBrandIcon(
                    section: BookmarkSection.youtube,
                    size: 22,
                  ),
                ),
                selectedIcon: _DestinationIcon(
                  enabled: ytEnabled,
                  hasPending: ytPending,
                  child: const SectionBrandIcon(
                    section: BookmarkSection.youtube,
                    size: 24,
                  ),
                ),
                label: l10n.navYouTube,
              ),
              NavigationDestination(
                icon: _DestinationIcon(
                  enabled: chromeEnabled,
                  hasPending: chromePending,
                  child: const SectionBrandIcon(
                    section: BookmarkSection.chrome,
                    size: 22,
                  ),
                ),
                selectedIcon: _DestinationIcon(
                  enabled: chromeEnabled,
                  hasPending: chromePending,
                  child: const SectionBrandIcon(
                    section: BookmarkSection.chrome,
                    size: 24,
                  ),
                ),
                label: l10n.navChrome,
              ),
              NavigationDestination(
                icon: _DestinationIcon(
                  enabled: ytEnabled || chromeEnabled,
                  hasPending: false,
                  child: const Icon(Icons.hub_outlined),
                ),
                selectedIcon: _DestinationIcon(
                  enabled: ytEnabled || chromeEnabled,
                  hasPending: false,
                  child: const Icon(Icons.hub),
                ),
                label: l10n.navGraph,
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
    required this.child,
    required this.enabled,
    required this.hasPending,
  });

  final Widget child;
  final bool enabled;
  final bool hasPending;

  @override
  Widget build(BuildContext context) {
    final baseIcon = enabled ? child : Opacity(opacity: 0.45, child: child);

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
