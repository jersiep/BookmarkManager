import 'package:material_ui/material_ui.dart';

import '../generated/l10n.dart';
import '../models/bookmark_collection.dart';
import '../models/bookmark_section.dart';

class CollectionEditorResult {
  const CollectionEditorResult({
    required this.title,
    required this.description,
    this.parentId,
  });

  final String title;
  final String description;
  final String? parentId;
}

class CollectionEditorDialog extends StatefulWidget {
  const CollectionEditorDialog({
    super.key,
    required this.section,
    required this.availableParents,
    this.existing,
  });

  final BookmarkSection section;
  final List<BookmarkCollection> availableParents;
  final BookmarkCollection? existing;

  static Future<CollectionEditorResult?> show(
    BuildContext context, {
    required BookmarkSection section,
    required List<BookmarkCollection> availableParents,
    BookmarkCollection? existing,
  }) {
    return showDialog<CollectionEditorResult>(
      context: context,
      builder: (context) => CollectionEditorDialog(
        section: section,
        availableParents: availableParents,
        existing: existing,
      ),
    );
  }

  @override
  State<CollectionEditorDialog> createState() => _CollectionEditorDialogState();
}

class _CollectionEditorDialogState extends State<CollectionEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  String? _parentId;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.existing?.title ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.existing?.description ?? '',
    );
    _parentId = widget.existing?.parentId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final isYouTube = widget.section == BookmarkSection.youtube;
    final isEditing = widget.existing != null;
    final titleText = isYouTube
        ? (isEditing ? l10n.editPlaylistTitle : l10n.newPlaylistTitle)
        : (isEditing ? l10n.editFolderTitle : l10n.newFolderTitle);

    final validParents = widget.availableParents
        .where((c) => c.id != widget.existing?.id)
        .toList();

    return AlertDialog(
      title: Text(titleText),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextFormField(
                  controller: _titleController,
                  autofocus: true,
                  decoration: InputDecoration(labelText: l10n.titleLabel),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.validationRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: l10n.descriptionLabel),
                ),
                if (!isYouTube) ...<Widget>[
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String?>(
                    isExpanded: true,
                    initialValue: validParents.any((c) => c.id == _parentId)
                        ? _parentId
                        : null,
                    decoration: InputDecoration(
                      labelText: l10n.parentFolderLabel,
                    ),
                    items: <DropdownMenuItem<String?>>[
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(l10n.rootLevel),
                      ),
                      ...validParents.map(
                        (col) => DropdownMenuItem<String?>(
                          value: col.id,
                          child: Text(col.title),
                        ),
                      ),
                    ],
                    onChanged: (value) => setState(() => _parentId = value),
                  ),
                ],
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
            Navigator.of(context).pop(
              CollectionEditorResult(
                title: _titleController.text.trim(),
                description: _descriptionController.text.trim(),
                parentId: _parentId,
              ),
            );
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
