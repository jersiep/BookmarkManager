import 'package:material_ui/material_ui.dart';

import '../generated/l10n.dart';
import '../models/workspace_diff.dart';

class PendingChangesBar extends StatelessWidget {
  const PendingChangesBar({
    super.key,
    required this.diff,
    required this.isSyncing,
    required this.syncError,
    required this.onSaveAndSync,
    required this.onCancel,
  });

  final WorkspaceDiff diff;
  final bool isSyncing;
  final String? syncError;
  final VoidCallback onSaveAndSync;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Material(
        color: colorScheme.secondaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.65),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                spacing: 12,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: <Widget>[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Material(
                        color: colorScheme.primary.withValues(alpha: 0.14),
                        shape: const CircleBorder(),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Icon(
                            Icons.sync_problem_outlined,
                            color: colorScheme.onSecondaryContainer,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.pendingChangesTitle(diff.totalChanges),
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.pendingChangesSummary(
                                diff.addedCount,
                                diff.updatedCount,
                                diff.movedCount,
                                diff.reorderedCount,
                                diff.deletedCount,
                              ),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSecondaryContainer
                                    .withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: <Widget>[
                      OutlinedButton.icon(
                        onPressed: isSyncing ? null : onCancel,
                        icon: const Icon(Icons.undo, size: 18),
                        label: Text(l10n.cancelChanges),
                      ),
                      FilledButton.icon(
                        onPressed: isSyncing ? null : onSaveAndSync,
                        icon: isSyncing
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colorScheme.onPrimary,
                                ),
                              )
                            : const Icon(Icons.cloud_done_outlined, size: 18),
                        label: Text(l10n.saveAndSync),
                      ),
                    ],
                  ),
                ],
              ),
              if (syncError != null && syncError!.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  l10n.syncFailedError(syncError!),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
