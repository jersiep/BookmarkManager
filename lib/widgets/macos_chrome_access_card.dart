import 'package:material_ui/material_ui.dart';

import '../generated/l10n.dart';
import '../services/macos_access_service.dart';

class MacOSChromeAccessCard extends StatelessWidget {
  const MacOSChromeAccessCard({
    super.key,
    this.accessService = const MacOSAccessService(),
    this.onChooseFolder,
    this.onRescan,
    this.compact = false,
    this.busy = false,
  });

  final MacOSAccessService accessService;
  final VoidCallback? onChooseFolder;
  final VoidCallback? onRescan;
  final bool compact;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: colorScheme.primaryContainer.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(compact ? 12 : 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: compact
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: <Widget>[
            Text(
              l10n.chromeMacPermissionHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onPrimaryContainer,
              ),
              textAlign: compact ? TextAlign.start : TextAlign.center,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: compact ? WrapAlignment.start : WrapAlignment.center,
              children: <Widget>[
                OutlinedButton.icon(
                  onPressed: busy
                      ? null
                      : () => accessService.openFilesAndFoldersSettings(),
                  icon: const Icon(Icons.folder_outlined, size: 16),
                  label: Text(l10n.openMacFilesAndFoldersSettings),
                ),
                FilledButton.tonalIcon(
                  onPressed: busy
                      ? null
                      : () => accessService.openFullDiskAccessSettings(),
                  icon: const Icon(
                    Icons.admin_panel_settings_outlined,
                    size: 16,
                  ),
                  label: Text(l10n.openMacFullDiskAccessSettings),
                ),
                OutlinedButton.icon(
                  onPressed: busy
                      ? null
                      : () => accessService.revealAppInFinder(),
                  icon: const Icon(Icons.find_in_page_outlined, size: 16),
                  label: Text(l10n.revealAppInFinder),
                ),
                if (onChooseFolder != null)
                  FilledButton.icon(
                    onPressed: busy ? null : onChooseFolder,
                    icon: const Icon(Icons.folder_open, size: 16),
                    label: Text(l10n.chooseChromeFolderAction),
                  ),
                if (onRescan != null)
                  TextButton.icon(
                    onPressed: busy ? null : onRescan,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: Text(l10n.rescanProfilesAction),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
