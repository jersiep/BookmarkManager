import 'package:material_ui/material_ui.dart';

import '../generated/l10n.dart';
import '../models/bookmark_collection.dart';

class MoveItemsDialog extends StatelessWidget {
  const MoveItemsDialog({
    super.key,
    required this.itemCount,
    required this.collections,
  });

  final int itemCount;
  final List<BookmarkCollection> collections;

  static Future<String?> show(
    BuildContext context, {
    required int itemCount,
    required List<BookmarkCollection> collections,
  }) {
    return showDialog<String>(
      context: context,
      builder: (context) =>
          MoveItemsDialog(itemCount: itemCount, collections: collections),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);

    return AlertDialog(
      title: Text(l10n.moveItemsTitle(itemCount)),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380, maxHeight: 360),
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: collections.length,
          itemBuilder: (context, index) {
            final col = collections[index];
            return ListTile(
              dense: true,
              leading: const Icon(Icons.folder_outlined),
              title: Text(col.title),
              onTap: () => Navigator.of(context).pop(col.id),
            );
          },
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
