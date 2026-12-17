import 'package:material_ui/material_ui.dart';

import '../generated/l10n.dart';
import '../models/bookmark_collection.dart';
import '../models/bookmark_section.dart';

typedef MergeCollectionsResult = ({
  List<String> sourceIds,
  String targetId,
  bool deleteSources,
});

class MergeCollectionsDialog extends StatefulWidget {
  const MergeCollectionsDialog({
    super.key,
    required this.section,
    required this.collections,
    required this.itemCounts,
    this.initialTargetId,
  });

  final BookmarkSection section;
  final List<BookmarkCollection> collections;
  final Map<String, int> itemCounts;
  final String? initialTargetId;

  static Future<MergeCollectionsResult?> show(
    BuildContext context, {
    required BookmarkSection section,
    required List<BookmarkCollection> collections,
    required Map<String, int> itemCounts,
    String? initialTargetId,
  }) {
    return showDialog<MergeCollectionsResult>(
      context: context,
      builder: (context) => MergeCollectionsDialog(
        section: section,
        collections: collections,
        itemCounts: itemCounts,
        initialTargetId: initialTargetId,
      ),
    );
  }

  @override
  State<MergeCollectionsDialog> createState() => _MergeCollectionsDialogState();
}

class _MergeCollectionsDialogState extends State<MergeCollectionsDialog> {
  late String _targetId;
  final Set<String> _selectedSources = <String>{};
  bool _deleteSources = true;

  @override
  void initState() {
    super.initState();
    final hasInitial =
        widget.initialTargetId != null &&
        widget.collections.any((c) => c.id == widget.initialTargetId);
    _targetId = hasInitial
        ? widget.initialTargetId!
        : widget.collections.first.id;
  }

  void _submit() {
    if (_selectedSources.isEmpty) return;
    Navigator.of(context).pop((
      sourceIds: _selectedSources.toList(),
      targetId: _targetId,
      deleteSources: _deleteSources,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isYouTube = widget.section == BookmarkSection.youtube;

    final targetTitle =
        widget.collections.where((c) => c.id == _targetId).firstOrNull?.title ??
        '';
    final sourceCandidates = widget.collections
        .where((c) => c.id != _targetId)
        .toList();

    return AlertDialog(
      title: Text(
        isYouTube
            ? l10n.actionManualMergePlaylistsTitle
            : l10n.actionManualMergeFoldersTitle,
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              DropdownButtonFormField<String>(
                initialValue: _targetId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: isYouTube
                      ? l10n.mergeDialogTargetPlaylistLabel
                      : l10n.mergeDialogTargetFolderLabel,
                ),
                items: widget.collections
                    .map(
                      (c) => DropdownMenuItem<String>(
                        value: c.id,
                        child: Text(
                          '${c.title} (${widget.itemCounts[c.id] ?? 0})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _targetId = value;
                    _selectedSources.remove(value);
                  });
                },
              ),
              const SizedBox(height: 14),
              Text(
                isYouTube
                    ? l10n.mergeDialogSourcesPlaylistLabel
                    : l10n.mergeDialogSourcesFolderLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Container(
                constraints: const BoxConstraints(maxHeight: 220),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (final col in sourceCandidates)
                        CheckboxListTile(
                          dense: true,
                          value: _selectedSources.contains(col.id),
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            col.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          secondary: Text(
                            '${widget.itemCounts[col.id] ?? 0}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          onChanged: (next) {
                            setState(() {
                              if (next == true) {
                                _selectedSources.add(col.id);
                              } else {
                                _selectedSources.remove(col.id);
                              }
                            });
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                dense: true,
                value: _deleteSources,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.mergeDialogDeleteSources),
                onChanged: (next) {
                  if (next != null) {
                    setState(() => _deleteSources = next);
                  }
                },
              ),
              if (_selectedSources.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Material(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Text(
                      l10n.mergeDialogSummary(
                        _selectedSources.length,
                        targetTitle,
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _selectedSources.isNotEmpty ? _submit : null,
          child: Text(l10n.mergeDialogSubmit),
        ),
      ],
    );
  }
}
