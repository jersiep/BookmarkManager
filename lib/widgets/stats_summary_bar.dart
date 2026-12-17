import 'package:material_ui/material_ui.dart';

import '../generated/l10n.dart';
import '../models/workspace_stats.dart';
import '../utils/date_format_utils.dart';

class StatsSummaryBar extends StatelessWidget {
  const StatsSummaryBar({super.key, required this.stats});

  final WorkspaceStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final colorScheme = Theme.of(context).colorScheme;

    final oldest = stats.oldestDate;
    final newest = stats.newestDate;
    final dateSpanLabel = (oldest != null && newest != null)
        ? l10n.statsDateSpan(
            DateFormatUtils.formatShortDate(oldest, locale),
            DateFormatUtils.formatShortDate(newest, locale),
          )
        : null;

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: <Widget>[
        _StatChip(
          icon: Icons.folder_outlined,
          label: l10n.statsCollections(stats.collectionCount),
          colorScheme: colorScheme,
        ),
        _StatChip(
          icon: Icons.bookmark_border,
          label: stats.visibleItemCount == stats.totalItemCount
              ? l10n.statsItems(stats.totalItemCount)
              : l10n.statsFiltered(
                  stats.visibleItemCount,
                  stats.totalItemCount,
                ),
          colorScheme: colorScheme,
        ),
        if (dateSpanLabel != null)
          _StatChip(
            icon: Icons.date_range_outlined,
            label: dateSpanLabel,
            colorScheme: colorScheme,
          ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.colorScheme,
  });

  final IconData icon;
  final String label;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 15, color: colorScheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
