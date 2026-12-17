import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../api/youtube_api.dart';
import '../generated/l10n.dart';
import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import '../utils/date_format_utils.dart';
import '../utils/url_utils.dart';

class BookmarkEditorResult {
  const BookmarkEditorResult({
    required this.collectionId,
    required this.title,
    required this.url,
    required this.subtitle,
    required this.notes,
    required this.tags,
    required this.addedAt,
    this.thumbnailUrl,
  });

  final String collectionId;
  final String title;
  final String url;
  final String subtitle;
  final String notes;
  final List<String> tags;
  final DateTime addedAt;
  final String? thumbnailUrl;
}

class BookmarkEditorDialog extends StatefulWidget {
  const BookmarkEditorDialog({
    super.key,
    required this.section,
    required this.collections,
    this.initialCollectionId,
    this.existing,
  });

  final BookmarkSection section;
  final List<BookmarkCollection> collections;
  final String? initialCollectionId;
  final BookmarkItem? existing;

  static Future<BookmarkEditorResult?> show(
    BuildContext context, {
    required BookmarkSection section,
    required List<BookmarkCollection> collections,
    String? initialCollectionId,
    BookmarkItem? existing,
  }) {
    return showDialog<BookmarkEditorResult>(
      context: context,
      builder: (context) => BookmarkEditorDialog(
        section: section,
        collections: collections,
        initialCollectionId: initialCollectionId,
        existing: existing,
      ),
    );
  }

  @override
  State<BookmarkEditorDialog> createState() => _BookmarkEditorDialogState();
}

class _BookmarkEditorDialogState extends State<BookmarkEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _urlController;
  late final TextEditingController _titleController;
  late final TextEditingController _subtitleController;
  late final TextEditingController _notesController;
  late final TextEditingController _tagsController;
  late String _collectionId;
  late DateTime _addedAt;
  String? _thumbnailUrl;
  bool _fetchingMeta = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _urlController = TextEditingController(text: existing?.url ?? '');
    _titleController = TextEditingController(text: existing?.title ?? '');
    _subtitleController = TextEditingController(text: existing?.subtitle ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _tagsController = TextEditingController(
      text: existing?.tags.join(', ') ?? '',
    );
    _thumbnailUrl = existing?.thumbnailUrl;
    _addedAt = existing?.addedAt ?? DateTime.now().toUtc();

    final preferredId = existing?.collectionId ?? widget.initialCollectionId;
    if (preferredId != null &&
        widget.collections.any((c) => c.id == preferredId)) {
      _collectionId = preferredId;
    } else {
      _collectionId = widget.collections.first.id;
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    _titleController.dispose();
    _subtitleController.dispose();
    _notesController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _fetchYouTubeMeta() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;
    setState(() => _fetchingMeta = true);
    try {
      final api = context.read<YouTubeApi>();
      final meta = await api.fetchOEmbedMeta(UrlUtils.normalizeUrl(url));
      if (!mounted || url != _urlController.text.trim()) return;
      if (meta != null) {
        if (_titleController.text.trim().isEmpty) {
          _titleController.text = meta.title;
        }
        if (_subtitleController.text.trim().isEmpty) {
          _subtitleController.text = meta.authorName;
        }
        setState(() => _thumbnailUrl = meta.thumbnailUrl);
      }
    } finally {
      if (mounted) {
        setState(() => _fetchingMeta = false);
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _addedAt.toLocal(),
      firstDate: DateTime(2005),
      lastDate: DateTime(2100),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _addedAt = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _addedAt.toLocal().hour,
        _addedAt.toLocal().minute,
      ).toUtc();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final isYouTube = widget.section == BookmarkSection.youtube;

    return AlertDialog(
      title: Text(widget.existing != null ? l10n.editAction : l10n.addBookmark),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: TextFormField(
                        controller: _urlController,
                        autofocus: widget.existing == null,
                        decoration: InputDecoration(labelText: l10n.urlLabel),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return l10n.validationRequired;
                          }
                          if (!UrlUtils.isValidHttpUrl(value) ||
                              (isYouTube &&
                                  UrlUtils.extractYouTubeVideoId(
                                        UrlUtils.normalizeUrl(value),
                                      ) ==
                                      null)) {
                            return l10n.validationInvalidUrl;
                          }
                          return null;
                        },
                      ),
                    ),
                    if (isYouTube) ...<Widget>[
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: IconButton.filledTonal(
                          tooltip: l10n.fetchYouTubeMeta,
                          onPressed: _fetchingMeta ? null : _fetchYouTubeMeta,
                          icon: _fetchingMeta
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.auto_fix_high),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(labelText: l10n.titleLabel),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.validationRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _collectionId,
                  decoration: InputDecoration(labelText: l10n.collectionLabel),
                  items: widget.collections
                      .map(
                        (col) => DropdownMenuItem<String>(
                          value: col.id,
                          child: Text(col.title),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _collectionId = value);
                    }
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _subtitleController,
                  decoration: InputDecoration(
                    labelText: isYouTube
                        ? l10n.subtitleChannelLabel
                        : l10n.subtitleDomainLabel,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _tagsController,
                  decoration: InputDecoration(labelText: l10n.tagsLabel),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: l10n.notesLabel),
                ),
                const SizedBox(height: 12),
                Material(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.45),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    dense: true,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    leading: const Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                    ),
                    title: Text(l10n.addedDateLabel),
                    subtitle: Text(
                      DateFormatUtils.formatShortDate(_addedAt, locale),
                    ),
                    onTap: _pickDate,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() != true) return;
            final tags = _tagsController.text
                .split(',')
                .map((s) => s.trim())
                .where((s) => s.isNotEmpty)
                .toList();
            Navigator.of(context).pop(
              BookmarkEditorResult(
                collectionId: _collectionId,
                title: _titleController.text.trim(),
                url: _urlController.text.trim(),
                subtitle: _subtitleController.text.trim(),
                notes: _notesController.text.trim(),
                tags: tags,
                addedAt: _addedAt,
                thumbnailUrl: _thumbnailUrl,
              ),
            );
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
