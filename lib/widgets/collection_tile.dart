import 'package:material_ui/material_ui.dart';

import '../generated/l10n.dart';
import '../models/bookmark_collection.dart';
import '../models/bookmark_drag_payload.dart';
import '../models/bookmark_section.dart';
import '../utils/date_format_utils.dart';

class CollectionTile extends StatelessWidget {
  static double itemExtentFor(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.5);
    return (70.0 * scale).ceilToDouble();
  }

  const CollectionTile({
    super.key,
    required this.collection,
    required this.depth,
    required this.itemCount,
    required this.latestDate,
    required this.isSelected,
    this.isHighlighted = false,
    required this.reorderIndex,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onDropItems,
    this.showTreeIndent = false,
    this.canReorder = true,
    this.hasChildren = false,
    this.isCollapsed = false,
    this.onToggleCollapse,
  });

  final BookmarkCollection collection;
  final int depth;
  final int itemCount;
  final DateTime? latestDate;
  final bool isSelected;
  final bool isHighlighted;
  final int reorderIndex;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<BookmarkDragPayload> onDropItems;
  final bool showTreeIndent;
  final bool canReorder;
  final bool hasChildren;
  final bool isCollapsed;
  final VoidCallback? onToggleCollapse;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();

    final IconData folderIcon;
    if (collection.section == BookmarkSection.youtube) {
      folderIcon = Icons.playlist_play_rounded;
    } else if (hasChildren) {
      folderIcon = isCollapsed ? Icons.folder : Icons.folder_open_outlined;
    } else {
      folderIcon = Icons.folder_outlined;
    }

    return DragTarget<BookmarkDragPayload>(
      onWillAcceptWithDetails: (details) =>
          details.data.section == collection.section,
      onAcceptWithDetails: (details) => onDropItems(details.data),
      builder: (context, candidateData, rejectedData) {
        final isDropHover = candidateData.isNotEmpty;
        final bgColor = isDropHover
            ? colorScheme.primaryContainer
            : (isHighlighted
                  ? colorScheme.primaryContainer.withValues(alpha: 0.72)
                  : (isSelected
                        ? colorScheme.secondaryContainer
                        : Colors.transparent));

        return Padding(
          padding: EdgeInsets.only(
            left: (depth * 16.0).clamp(0, 48),
            bottom: 4,
          ),
          child: Material(
            color: bgColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: isDropHover || isHighlighted
                  ? BorderSide(color: colorScheme.primary, width: 2)
                  : (isSelected
                        ? BorderSide(
                            color: colorScheme.primary.withValues(alpha: 0.3),
                          )
                        : BorderSide.none),
            ),
            child: ListTile(
              dense: true,
              contentPadding: const EdgeInsets.fromLTRB(12, 2, 6, 2),
              horizontalTitleGap: 10,
              minLeadingWidth: 24,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (hasChildren)
                    Tooltip(
                      message: isCollapsed
                          ? l10n.expandFolder
                          : l10n.collapseFolder,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: onToggleCollapse,
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: Icon(
                            isCollapsed
                                ? Icons.chevron_right
                                : Icons.expand_more,
                            size: 20,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  else if (showTreeIndent)
                    const SizedBox(width: 24),
                  Icon(
                    folderIcon,
                    size: 20,
                    color: isSelected
                        ? colorScheme.onSecondaryContainer
                        : colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              title: Text(
                collection.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              subtitle: latestDate != null
                  ? Text(
                      DateFormatUtils.formatShortDate(latestDate!, locale),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    )
                  : null,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Material(
                    color: colorScheme.surfaceContainerHighest,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      child: Text(
                        '$itemCount',
                        style: theme.textTheme.labelSmall,
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    style: IconButton.styleFrom(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    iconSize: 18,
                    onSelected: (value) {
                      if (value == 'edit') {
                        onEdit();
                      } else if (value == 'delete') {
                        onDelete();
                      }
                    },
                    itemBuilder: (context) => <PopupMenuEntry<String>>[
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: Text(l10n.editAction),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Text(l10n.deleteAction),
                      ),
                    ],
                  ),
                  if (canReorder)
                    ReorderableDragStartListener(
                      index: reorderIndex,
                      child: Tooltip(
                        message: l10n.reorderHandleTooltip,
                        child: const Padding(
                          padding: EdgeInsets.only(left: 2),
                          child: Icon(Icons.drag_handle, size: 18),
                        ),
                      ),
                    ),
                ],
              ),
              onTap: onTap,
            ),
          ),
        );
      },
    );
  }
}
