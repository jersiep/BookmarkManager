import 'package:bookmark_manager/models/bookmark_section.dart';
import 'package:bookmark_manager/services/demo_workspace_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final cyrillic = RegExp(r'[А-Яа-яЁё]');

  test(
    'demo YouTube data uses English-only channels and top science/US creators',
    () {
      const service = DemoWorkspaceService();
      final workspace = service.buildDemoWorkspace(
        includeYouTube: true,
        includeChrome: true,
      );
      final ytItems = workspace.items
          .where((i) => i.section == BookmarkSection.youtube)
          .toList();

      expect(ytItems, isNotEmpty);
      for (final collection in workspace.collections) {
        expect(
          cyrillic.hasMatch(collection.title),
          isFalse,
          reason: collection.title,
        );
        expect(
          cyrillic.hasMatch(collection.description),
          isFalse,
          reason: collection.description,
        );
      }
      for (final item in workspace.items) {
        expect(cyrillic.hasMatch(item.title), isFalse, reason: item.title);
        expect(
          cyrillic.hasMatch(item.subtitle),
          isFalse,
          reason: item.subtitle,
        );
        expect(cyrillic.hasMatch(item.notes), isFalse);
      }

      final itemChannels = ytItems.map((item) => item.subtitle).toSet();
      expect(
        itemChannels,
        containsAll(<String>[
          'Veritasium',
          'Kurzgesagt – In a Nutshell',
          'Mark Rober',
          'Cleo Abram',
          'Vsauce',
          'YouTube',
        ]),
      );

      final subs = service.buildDemoSubscriptions();
      expect(subs.length, 5);
      for (final sub in subs) {
        expect(
          cyrillic.hasMatch(sub.channelTitle),
          isFalse,
          reason: sub.channelTitle,
        );
        expect(cyrillic.hasMatch(sub.lastVideoTitle ?? ''), isFalse);
      }
      expect(subs.map((s) => s.channelTitle).toSet(), <String>{
        'Veritasium',
        'Mark Rober',
        'Kurzgesagt – In a Nutshell',
        'Vsauce',
        'PBS Infinite Series',
      });
    },
  );
}
