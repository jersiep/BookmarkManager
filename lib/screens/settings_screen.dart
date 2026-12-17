import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/bookmark_section.dart';
import '../providers/bookmark_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/user_session_provider.dart';
import '../services/macos_access_service.dart';
import '../widgets/import_dialog.dart';
import '../widgets/macos_chrome_access_card.dart';
import '../widgets/section_brand_icon.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _recheck(BuildContext context) async {
    final session = context.read<UserSessionProvider>();
    final bookmarks = context.read<BookmarkProvider>();
    await session.recheckCapabilities(
      onFreshData: bookmarks.reconcileFreshSnapshot,
    );
  }

  Future<void> _switchAccount(BuildContext context) async {
    final session = context.read<UserSessionProvider>();
    final bookmarks = context.read<BookmarkProvider>();
    final result = await session.signInWithGoogle();
    if (!context.mounted || result == null) return;
    bookmarks.applyCapabilityResult(result);
  }

  Future<void> _signOut(BuildContext context) async {
    final session = context.read<UserSessionProvider>();
    final bookmarks = context.read<BookmarkProvider>();
    bookmarks.clearWorkspace();
    await session.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final session = context.watch<UserSessionProvider>();
    final settings = context.watch<SettingsProvider>();
    final user = session.user;
    final syncing = context.select<BookmarkProvider, bool>((p) => p.isSyncing);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (user != null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.accountSectionTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: <Widget>[
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: colorScheme.primaryContainer,
                                  child: Text(
                                    user.displayName.isNotEmpty
                                        ? user.displayName[0].toUpperCase()
                                        : '?',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Row(
                                        children: <Widget>[
                                          Flexible(
                                            child: Text(
                                              user.displayName,
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ),
                                          if (user.isDemo) ...<Widget>[
                                            const SizedBox(width: 8),
                                            Chip(
                                              label: Text(l10n.demoBadge),
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ),
                                          ],
                                        ],
                                      ),
                                      Text(
                                        user.email,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                _CapabilityChip(
                                  section: BookmarkSection.youtube,
                                  label:
                                      '${l10n.navYouTube}: ${user.youtubeEnabled ? l10n.activeStatus : l10n.disabledStatus}',
                                  active: user.youtubeEnabled,
                                ),
                                _CapabilityChip(
                                  section: BookmarkSection.chrome,
                                  label:
                                      '${l10n.navChrome}: ${user.chromeEnabled ? l10n.activeStatus : l10n.disabledStatus}',
                                  active: user.chromeEnabled,
                                ),
                              ],
                            ),
                            if (user.youtubeChannelTitle != null &&
                                user
                                    .youtubeChannelTitle!
                                    .isNotEmpty) ...<Widget>[
                              const SizedBox(height: 8),
                              Text(
                                l10n.youtubeChannelLabel(
                                  user.youtubeChannelTitle!,
                                ),
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                            if (user.chromeProfileLabel != null &&
                                user
                                    .chromeProfileLabel!
                                    .isNotEmpty) ...<Widget>[
                              const SizedBox(height: 4),
                              Text(
                                l10n.linkedChromeProfile(
                                  user.chromeProfileLabel!,
                                ),
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                            if (user.youtubeDiagnostic != null &&
                                user.youtubeDiagnostic!.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 6),
                              SelectableText(
                                user.youtubeDiagnostic!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.error,
                                ),
                              ),
                            ],
                            if (user.chromeDiagnostic != null &&
                                user.chromeDiagnostic!.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 6),
                              SelectableText(
                                user.chromeDiagnostic!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.error,
                                ),
                              ),
                            ],
                            if (!user.isDemo &&
                                !user.chromeEnabled &&
                                user.chromeAccessDenied &&
                                MacOSAccessService.isMacOS) ...<Widget>[
                              const SizedBox(height: 12),
                              MacOSChromeAccessCard(
                                compact: true,
                                busy: syncing || session.isCheckingCapabilities,
                                onChooseFolder: syncing
                                    ? null
                                    : () => ImportDialog.show(
                                        context,
                                        section: BookmarkSection.chrome,
                                        autoPickFolder: true,
                                      ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                if (!user.isDemo)
                                  OutlinedButton.icon(
                                    onPressed:
                                        syncing ||
                                            session.isCheckingCapabilities
                                        ? null
                                        : () => _recheck(context),
                                    icon: session.isCheckingCapabilities
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Icon(Icons.refresh),
                                    label: Text(l10n.recheckAccount),
                                  ),
                                if (!user.isDemo)
                                  OutlinedButton.icon(
                                    onPressed: syncing || session.isSigningIn
                                        ? null
                                        : () => _switchAccount(context),
                                    icon: const Icon(
                                      Icons.switch_account_outlined,
                                    ),
                                    label: Text(l10n.switchYouTubeAccount),
                                  ),
                                OutlinedButton.icon(
                                  onPressed: syncing
                                      ? null
                                      : () => ImportDialog.show(
                                          context,
                                          section: BookmarkSection.chrome,
                                        ),
                                  icon: const Icon(Icons.folder_open),
                                  label: Text(l10n.importChromeProfile),
                                ),
                                FilledButton.tonalIcon(
                                  onPressed: syncing || session.isSigningIn
                                      ? null
                                      : () => _signOut(context),
                                  icon: const Icon(Icons.logout),
                                  label: Text(l10n.signOut),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.appearanceSectionTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<ThemeMode>(
                            isExpanded: true,
                            initialValue: settings.themeMode,
                            decoration: InputDecoration(
                              labelText: l10n.themeLabel,
                            ),
                            items: <DropdownMenuItem<ThemeMode>>[
                              DropdownMenuItem<ThemeMode>(
                                value: ThemeMode.system,
                                child: Text(l10n.themeSystem),
                              ),
                              DropdownMenuItem<ThemeMode>(
                                value: ThemeMode.light,
                                child: Text(l10n.themeLight),
                              ),
                              DropdownMenuItem<ThemeMode>(
                                value: ThemeMode.dark,
                                child: Text(l10n.themeDark),
                              ),
                            ],
                            onChanged: (mode) {
                              if (mode != null) {
                                settings.setThemeMode(mode);
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String?>(
                            isExpanded: true,
                            initialValue: settings.locale?.languageCode,
                            decoration: InputDecoration(
                              labelText: l10n.languageLabel,
                            ),
                            items: <DropdownMenuItem<String?>>[
                              DropdownMenuItem<String?>(
                                value: null,
                                child: Text(l10n.languageSystem),
                              ),
                              DropdownMenuItem<String?>(
                                value: 'ru',
                                child: Text(l10n.languageRu),
                              ),
                              DropdownMenuItem<String?>(
                                value: 'en',
                                child: Text(l10n.languageEn),
                              ),
                            ],
                            onChanged: (code) {
                              settings.setLocale(
                                code == null ? null : Locale(code),
                              );
                            },
                          ),
                          const SizedBox(height: 8),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.compactViewSetting),
                            value: settings.compactView,
                            onChanged: settings.setCompactView,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CapabilityChip extends StatelessWidget {
  const _CapabilityChip({
    required this.label,
    required this.active,
    this.section,
  });

  final String label;
  final bool active;
  final BookmarkSection? section;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: active
          ? colorScheme.primaryContainer
          : colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (section != null)
              SectionBrandIcon(section: section!, size: 16, dimmed: !active)
            else
              Icon(
                active ? Icons.check_circle_outline : Icons.block,
                size: 16,
                color: active
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.onSurfaceVariant,
              ),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: active
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
