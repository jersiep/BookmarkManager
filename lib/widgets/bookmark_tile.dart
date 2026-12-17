import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../generated/l10n.dart';
import '../models/bookmark_drag_payload.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import '../theme/app_theme.dart';
import '../utils/date_format_utils.dart';

class BookmarkTile extends StatelessWidget {
  const BookmarkTile({
    super.key,
    required this.item,
    this.collectionLabel,
    this.onSelectCollection,
    required this.isSelected,
    required this.selectedIdsForDrag,
    required this.compact,
    required this.canReorder,
    required this.reorderIndex,
    required this.onToggleSelect,
    required this.onEdit,
    required this.onMove,
    required this.onDelete,
  });

  final BookmarkItem item;
  final String? collectionLabel;
  final VoidCallback? onSelectCollection;
  final bool isSelected;
  final List<String> selectedIdsForDrag;
  final bool compact;
  final bool canReorder;
  final int reorderIndex;
  final VoidCallback onToggleSelect;
  final VoidCallback onEdit;
  final VoidCallback onMove;
  final VoidCallback onDelete;

  BookmarkDragPayload get _dragPayload {
    final ids = (isSelected && selectedIdsForDrag.length > 1)
        ? selectedIdsForDrag
        : <String>[item.id];
    return BookmarkDragPayload(section: item.section, itemIds: ids);
  }

  Future<void> _openUrl() async {
    final uri = Uri.tryParse(item.url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _copyUrl(BuildContext context) async {
    final l10n = S.of(context);
    await Clipboard.setData(ClipboardData(text: item.url));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.urlCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();

    final cardContent = Material(
      color: isSelected
          ? colorScheme.primaryContainer.withValues(alpha: 0.48)
          : (theme.brightness == Brightness.dark
                ? colorScheme.surfaceContainer
                : colorScheme.surfaceContainerLowest),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isSelected
              ? colorScheme.primary
              : colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: _openUrl,
        onLongPress: onToggleSelect,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            8,
            compact ? 8 : 12,
            10,
            compact ? 8 : 12,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Checkbox(
                value: isSelected,
                onChanged: (_) => onToggleSelect(),
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: 4),
              _BookmarkLeadingThumb(item: item, compact: compact),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      item.title,
                      maxLines: compact ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (collectionLabel != null && collectionLabel!.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          _CollectionBadge(
                            section: item.section,
                            label: collectionLabel!,
                            onTap: onSelectCollection,
                          ),
                          _MetadataLine(
                            item: item,
                            locale: locale,
                            compact: compact,
                          ),
                        ],
                      )
                    else
                      _MetadataLine(
                        item: item,
                        locale: locale,
                        compact: compact,
                      ),
                    if (!compact && item.tags.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: item.tags
                            .take(4)
                            .map(
                              (tag) => Material(
                                color: colorScheme.surfaceContainerHighest,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  child: Text(
                                    '#$tag',
                                    style: theme.textTheme.labelSmall,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                iconSize: 18,
                onSelected: (value) {
                  switch (value) {
                    case 'open':
                      _openUrl();
                    case 'copy':
                      _copyUrl(context);
                    case 'edit':
                      onEdit();
                    case 'move':
                      onMove();
                    case 'delete':
                      onDelete();
                  }
                },
                itemBuilder: (context) => <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'open',
                    child: Text(l10n.openAction),
                  ),
                  PopupMenuItem<String>(
                    value: 'copy',
                    child: Text(l10n.copyUrlAction),
                  ),
                  PopupMenuItem<String>(
                    value: 'edit',
                    child: Text(l10n.editAction),
                  ),
                  PopupMenuItem<String>(
                    value: 'move',
                    child: Text(l10n.moveToAction),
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
                    child: Padding(
                      padding: const EdgeInsets.only(left: 2),
                      child: Icon(
                        Icons.drag_handle,
                        size: 18,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                Draggable<BookmarkDragPayload>(
                  data: _dragPayload,
                  feedback: _DragFeedbackBadge(
                    count: _dragPayload.itemIds.length,
                    title: item.title,
                  ),
                  child: Tooltip(
                    message: l10n.dragToFolderTooltip,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 2),
                      child: Icon(
                        Icons.drag_handle,
                        size: 18,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: LongPressDraggable<BookmarkDragPayload>(
        data: _dragPayload,
        feedback: _DragFeedbackBadge(
          count: _dragPayload.itemIds.length,
          title: item.title,
        ),
        child: cardContent,
      ),
    );
  }
}

class _BookmarkLeadingThumb extends StatelessWidget {
  const _BookmarkLeadingThumb({required this.item, required this.compact});

  final BookmarkItem item;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isYouTube = item.section == BookmarkSection.youtube;
    final size = compact ? 36.0 : 52.0;
    final width = isYouTube ? (compact ? 56.0 : 80.0) : size;

    if (isYouTube &&
        item.thumbnailUrl != null &&
        item.thumbnailUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: width,
          height: size,
          child: Image.network(
            item.thumbnailUrl!,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _FallbackIconBox(
              section: item.section,
              width: width,
              height: size,
              colorScheme: colorScheme,
            ),
          ),
        ),
      );
    }

    return _FallbackIconBox(
      section: item.section,
      width: width,
      height: size,
      colorScheme: colorScheme,
    );
  }
}

class _FallbackIconBox extends StatelessWidget {
  const _FallbackIconBox({
    required this.section,
    required this.width,
    required this.height,
    required this.colorScheme,
  });

  final BookmarkSection section;
  final double width;
  final double height;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final accent = AppTheme.accentFor(section);
    return Material(
      color: accent.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: SizedBox(
        width: width,
        height: height,
        child: Icon(
          section == BookmarkSection.youtube
              ? Icons.play_arrow_rounded
              : Icons.public,
          color: accent,
        ),
      ),
    );
  }
}

class _CollectionBadge extends StatelessWidget {
  const _CollectionBadge({
    required this.section,
    required this.label,
    required this.onTap,
  });

  final BookmarkSection section;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final badgeColor = colorScheme.secondaryContainer.withValues(alpha: 0.72);
    final fgColor = colorScheme.onSecondaryContainer;

    return Material(
      color: badgeColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 200),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  section == BookmarkSection.youtube
                      ? Icons.playlist_play_rounded
                      : Icons.folder_outlined,
                  size: 14,
                  color: fgColor,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: fgColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetadataLine extends StatelessWidget {
  const _MetadataLine({
    required this.item,
    required this.locale,
    required this.compact,
  });

  final BookmarkItem item;
  final String locale;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final parts = <String>[];

    if (item.subtitle.isNotEmpty) {
      parts.add(item.subtitle);
    }
    final addedText = DateFormatUtils.formatShortDate(item.addedAt, locale);
    parts.add('${l10n.addedPrefix}: $addedText');

    final dur = DateFormatUtils.formatDuration(item.durationSeconds);
    if (dur.isNotEmpty) {
      parts.add(dur);
    }
    if (!compact && item.updatedAt.isAfter(item.addedAt)) {
      parts.add(
        '${l10n.updatedPrefix}: ${DateFormatUtils.formatShortDate(item.updatedAt, locale)}',
      );
    }

    return Text(
      parts.join(' • '),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _DragFeedbackBadge extends StatelessWidget {
  const _DragFeedbackBadge({required this.count, required this.title});

  final int count;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Material(
      elevation: 6,
      color: colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 260),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.drive_file_move,
                size: 18,
                color: colorScheme.onPrimaryContainer,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  count > 1 ? '$count items' : title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
