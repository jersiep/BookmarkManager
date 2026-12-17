import 'package:bookmark_manager/api/youtube_api.dart';
import 'package:bookmark_manager/main.dart';
import 'package:bookmark_manager/models/auth_tokens.dart';
import 'package:bookmark_manager/models/auth_user.dart';
import 'package:bookmark_manager/models/bookmark_collection.dart';
import 'package:bookmark_manager/models/bookmark_section.dart';
import 'package:bookmark_manager/providers/bookmark_provider.dart';
import 'package:provider/provider.dart';
import 'package:bookmark_manager/providers/settings_provider.dart';
import 'package:bookmark_manager/providers/user_session_provider.dart';
import 'package:bookmark_manager/services/account_capability_service.dart';
import 'package:bookmark_manager/services/auth_service.dart';
import 'package:bookmark_manager/services/security_service.dart';
import 'package:bookmark_manager/widgets/bookmark_list_pane.dart';
import 'package:bookmark_manager/widgets/collection_pane.dart';
import 'package:bookmark_manager/widgets/disabled_section_view.dart';
import 'package:bookmark_manager/widgets/inactive_subscriptions_dialog.dart';
import 'package:bookmark_manager/widgets/merge_collections_dialog.dart';
import 'package:bookmark_manager/widgets/pending_changes_bar.dart';
import 'package:bookmark_manager/widgets/quick_actions_pane.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestAuthService implements AuthService {
  @override
  Future<AuthTokens?> refreshTokenIfNeeded() async => null;

  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<AuthSignInResult?> signInWithGoogle() async => null;

  @override
  Future<void> signOut() async {}
}

Future<Widget> _createTestApp() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  FlutterSecureStorage.setMockInitialValues(<String, String>{});

  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsProvider(prefs: prefs);
  await settings.initialize();
  await settings.setLocale(const Locale('en'));

  final youtubeApi = YouTubeApi();
  final securityService = SecurityService();
  final session = UserSessionProvider(
    authService: _TestAuthService(),
    capabilityService: AccountCapabilityService(youtubeApi: youtubeApi),
    securityService: securityService,
  );
  await session.initializeSession();

  final bookmarks = BookmarkProvider(youtubeApi: youtubeApi);

  return BookmarkManagerApp(
    settingsProvider: settings,
    userSessionProvider: session,
    bookmarkProvider: bookmarks,
    youtubeApi: youtubeApi,
  );
}

void main() {
  const testSizes = <Size>[
    Size(466, 1010), // Phone / closed foldable
    Size(626, 760), // Open foldable
    Size(1194, 834), // Tablet / desktop
    Size(874, 402), // Tight landscape phone
  ];

  for (final size in testSizes) {
    testWidgets(
      'renders login, demo mode, Save/Cancel workflow cleanly at ${size.width}x${size.height}',
      (tester) async {
        tester.view.physicalSize = size * 3;
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);

        final app = await _createTestApp();
        await tester.pumpWidget(app);
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('Sign in with Google'), findsOneWidget);
        expect(find.text('Demo Access'), findsOneWidget);

        // Tap Demo Access (defaults to YouTube + Chrome)
        await tester.ensureVisible(find.text('Demo Access'));
        await tester.tap(find.text('Demo Access'));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));

        // Should land on YouTube section
        expect(
          find.text(
            'Adaptive Apps in Flutter across Mobile, Foldable & Desktop',
          ),
          findsWidgets,
        );

        // Switch to Chrome section
        await tester.tap(find.text('Chrome').first);
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Flutter API Reference'), findsWidgets);

        // Stage an edit (delete/add) or create folder in wide vs compact mode
        if (find.text('New').evaluate().isNotEmpty) {
          await tester.tap(find.text('New').first);
        } else {
          // Compact mode (< 600 body width): open Folders sheet
          await tester.tap(find.text('Folders').first);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 350));
          await tester.tap(find.text('New').first);
        }
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        await tester.enterText(find.byType(TextFormField).first, 'Temp Folder');
        await tester.pump();
        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.byType(AlertDialog), findsNothing);

        // Close bottom sheet by tapping the newly created folder
        if (find.byType(BottomSheet).evaluate().isNotEmpty) {
          await tester.tap(
            find.descendant(
              of: find.byType(BottomSheet),
              matching: find.text('Temp Folder'),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 350));
        }

        expect(find.byType(PendingChangesBar), findsOneWidget);
        final provider = tester
            .element(find.byType(PendingChangesBar))
            .read<BookmarkProvider>();
        expect(
          provider
              .collectionsFor(BookmarkSection.chrome)
              .any((c) => c.title == 'Temp Folder'),
          isTrue,
        );

        // Cancel reverts Temp Folder
        await tester.tap(find.text('Cancel'));
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(PendingChangesBar), findsNothing);
        expect(
          provider
              .collectionsFor(BookmarkSection.chrome)
              .any((c) => c.title == 'Temp Folder'),
          isFalse,
        );
      },
    );
  }

  testWidgets('YouTube-only demo preset leaves Chrome section disabled', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1194, 834) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final app = await _createTestApp();
    await tester.pumpWidget(app);
    await tester.pump(const Duration(milliseconds: 200));

    await tester.ensureVisible(find.text('YouTube only'));
    await tester.tap(find.text('YouTube only'));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.ensureVisible(find.text('Demo Access'));
    await tester.tap(find.text('Demo Access'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Chrome').first);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(DisabledSectionView), findsOneWidget);
    expect(find.text('Chrome section is disabled'), findsOneWidget);
  });

  testWidgets('collapses and expands nested Chrome folders at 1194x834', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1194, 834) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final app = await _createTestApp();
    await tester.pumpWidget(app);
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('Demo Access'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Chrome').first);
    await tester.pump(const Duration(milliseconds: 300));

    final treeFolder = find.descendant(
      of: find.byType(CollectionPane),
      matching: find.text('Engineering & Docs'),
    );
    expect(treeFolder, findsOneWidget);

    await tester.tap(find.byIcon(Icons.expand_more).first);
    await tester.pump(const Duration(milliseconds: 200));
    expect(treeFolder, findsNothing);

    await tester.tap(find.byIcon(Icons.chevron_right).first);
    await tester.pump(const Duration(milliseconds: 200));
    expect(treeFolder, findsOneWidget);
  });

  testWidgets(
    'places Watch Later above All items and switches to playlist when tapping badge in All items at 1194x834',
    (tester) async {
      tester.view.physicalSize = const Size(1194, 834) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final app = await _createTestApp();
      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('Demo Access'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      final watchLaterDy = tester
          .getTopLeft(find.text('Watch Later Queue').first)
          .dy;
      final allItemsDy = tester.getTopLeft(find.text('All items').first).dy;
      expect(watchLaterDy, lessThan(allItemsDy));

      final provider = tester
          .element(find.byType(BookmarkListPane))
          .read<BookmarkProvider>();
      expect(
        provider
            .visibleItems(BookmarkSection.youtube)
            .any(
              (item) =>
                  item.title ==
                  'Wayland Compositors Explained for Desktop Engineers',
            ),
        isTrue,
      );

      // Tap the collection badge inside BookmarkListPane (in All items).
      final badgeFinder = find.descendant(
        of: find.byType(BookmarkListPane),
        matching: find.text('Flutter & Dart Deep Dives'),
      );
      expect(badgeFinder, findsWidgets);
      await tester.tap(badgeFinder.first);
      await tester.pump(const Duration(milliseconds: 200));

      // Playlist selected: items from System Design & Linux are filtered out.
      expect(
        provider.selectedCollectionId(BookmarkSection.youtube),
        'demo_yt_flutter',
      );
      expect(
        provider
            .visibleItems(BookmarkSection.youtube)
            .any(
              (item) =>
                  item.title ==
                  'Wayland Compositors Explained for Desktop Engineers',
            ),
        isFalse,
      );
      expect(
        find.text('Adaptive Apps in Flutter across Mobile, Foldable & Desktop'),
        findsWidgets,
      );
    },
  );

  testWidgets(
    'filters playlists by search query in CollectionPane at 1194x834',
    (tester) async {
      tester.view.physicalSize = const Size(1194, 834) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final app = await _createTestApp();
      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('Demo Access'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      final collectionSearch = find.descendant(
        of: find.byType(CollectionPane),
        matching: find.byType(TextField),
      );
      expect(collectionSearch, findsOneWidget);

      await tester.enterText(collectionSearch, 'System');
      await tester.pump(const Duration(milliseconds: 150));

      expect(
        find.descendant(
          of: find.byType(CollectionPane),
          matching: find.text('System Design & Linux'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(CollectionPane),
          matching: find.text('Flutter & Dart Deep Dives'),
        ),
        findsNothing,
      );

      final clearBtn = find.descendant(
        of: find.byType(CollectionPane),
        matching: find.byIcon(Icons.close),
      );
      await tester.tap(clearBtn);
      await tester.pump(const Duration(milliseconds: 150));

      expect(
        find.descendant(
          of: find.byType(CollectionPane),
          matching: find.text('Flutter & Dart Deep Dives'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'shows QuickActionsPane inline at 1194x834 and stages/reverts unavailable video cleanup',
    (tester) async {
      tester.view.physicalSize = const Size(1194, 834) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final app = await _createTestApp();
      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('Demo Access'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(QuickActionsPane), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(CollectionPane),
          matching: find.text('System Design & Linux'),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Deleted video'), findsWidgets);

      final firstRunButton = find.descendant(
        of: find.byType(QuickActionsPane),
        matching: find.text('Run'),
      );
      await tester.tap(firstRunButton.first);
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Deleted video'), findsNothing);
      expect(find.byType(PendingChangesBar), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Deleted video'), findsWidgets);
    },
  );

  testWidgets(
    'shows virtual Watch Later between Liked Videos and All items with Google policy info when absent',
    (tester) async {
      tester.view.physicalSize = const Size(1194, 834) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final app = await _createTestApp();
      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('Demo Access'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      final now = DateTime.utc(2026, 6, 1);
      final provider = tester
          .element(find.byType(CollectionPane))
          .read<BookmarkProvider>();
      provider.loadInitialSnapshot(
        collections: <BookmarkCollection>[
          BookmarkCollection(
            id: 'yt_ll',
            section: BookmarkSection.youtube,
            title: 'Liked Videos',
            externalId: 'LL',
            order: 0,
            createdAt: now,
            updatedAt: now,
          ),
          BookmarkCollection(
            id: 'yt_pl1',
            section: BookmarkSection.youtube,
            title: 'Regular Playlist',
            externalId: 'PL_1',
            order: 1,
            createdAt: now,
            updatedAt: now,
          ),
        ],
        items: const [],
      );
      await tester.pump(const Duration(milliseconds: 200));

      final likedDy = tester
          .getTopLeft(
            find.descendant(
              of: find.byType(CollectionPane),
              matching: find.text('Liked Videos'),
            ),
          )
          .dy;
      final watchLaterFinder = find.descendant(
        of: find.byType(CollectionPane),
        matching: find.text('Watch Later'),
      );
      final watchLaterDy = tester.getTopLeft(watchLaterFinder).dy;
      final allItemsDy = tester
          .getTopLeft(
            find.descendant(
              of: find.byType(CollectionPane),
              matching: find.text('All items'),
            ),
          )
          .dy;

      expect(likedDy, lessThan(watchLaterDy));
      expect(watchLaterDy, lessThan(allItemsDy));

      await tester.tap(watchLaterFinder);
      await tester.pump(const Duration(milliseconds: 200));

      expect(
        find.text('Watch Later is restricted by Google policy'),
        findsOneWidget,
      );
      expect(find.text('Open Watch Later on YouTube'), findsOneWidget);
      expect(find.text('Google YouTube API documentation'), findsOneWidget);
      expect(find.text('Import Google Takeout CSV'), findsOneWidget);
    },
  );

  testWidgets(
    'merges selected playlists via MergeCollectionsDialog and reverts cleanly at 1194x834',
    (tester) async {
      tester.view.physicalSize = const Size(1194, 834) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final app = await _createTestApp();
      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('Demo Access'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      final chooseBtn = find.descendant(
        of: find.byType(QuickActionsPane),
        matching: find.text('Choose…'),
      );
      await tester.dragUntilVisible(
        chooseBtn,
        find
            .descendant(
              of: find.byType(QuickActionsPane),
              matching: find.byType(ListView),
            )
            .first,
        const Offset(0, -180),
      );
      await tester.ensureVisible(chooseBtn);
      await tester.pump();
      await tester.tap(chooseBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(MergeCollectionsDialog), findsOneWidget);

      final sourceItem = find.descendant(
        of: find.byType(MergeCollectionsDialog),
        matching: find.text('System Design & Linux'),
      );
      await tester.tap(sourceItem);
      await tester.pump();

      await tester.tap(
        find.descendant(
          of: find.byType(MergeCollectionsDialog),
          matching: find.text('Merge'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(MergeCollectionsDialog), findsNothing);
      expect(find.byType(PendingChangesBar), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(CollectionPane),
          matching: find.text('System Design & Linux'),
        ),
        findsNothing,
      );

      await tester.tap(find.text('Cancel'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.descendant(
          of: find.byType(CollectionPane),
          matching: find.text('System Design & Linux'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'scans inactive YouTube subscriptions with customizable threshold and unsubscribes in demo at 1194x834',
    (tester) async {
      tester.view.physicalSize = const Size(1194, 834) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final app = await _createTestApp();
      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('Demo Access'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      final scanBtn = find.descendant(
        of: find.byType(QuickActionsPane),
        matching: find.text('Scan…'),
      );
      await tester.ensureVisible(scanBtn);
      await tester.pump();
      await tester.tap(scanBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(InactiveSubscriptionsDialog), findsOneWidget);
      // Default 1 yr (12 mo): 3 inactive of 5 (16m, 30m, 0 uploads)
      expect(find.text('Inactive: 3 of 5'), findsOneWidget);
      expect(find.text('Retro Terminal Lab'), findsOneWidget);
      expect(find.text('Systems Notebook'), findsNothing);

      // Switch threshold to 6 mo -> 8m channel also appears (4 of 5)
      await tester.tap(
        find.descendant(
          of: find.byType(InactiveSubscriptionsDialog),
          matching: find.text('6 mo'),
        ),
      );
      await tester.pump();
      expect(find.text('Inactive: 4 of 5'), findsOneWidget);
      expect(find.text('Systems Notebook'), findsOneWidget);

      // Switch threshold to 2 yr -> 2 of 5 (30m + 0 uploads)
      await tester.tap(
        find.descendant(
          of: find.byType(InactiveSubscriptionsDialog),
          matching: find.text('2 yr'),
        ),
      );
      await tester.pump();
      expect(find.text('Inactive: 2 of 5'), findsOneWidget);

      await tester.tap(find.text('Unsubscribe (2)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(InactiveSubscriptionsDialog), findsNothing);
      expect(find.text('Unsubscribed from 2 channel(s)'), findsOneWidget);
    },
  );

  testWidgets(
    'shows YouTube JSON and CSV import/export options inside ImportDialog at 1194x834',
    (tester) async {
      tester.view.physicalSize = const Size(1194, 834) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final app = await _createTestApp();
      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('Demo Access'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byIcon(Icons.import_export).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Import JSON (backup)'), findsOneWidget);
      expect(find.text('Import Google Takeout CSV'), findsOneWidget);
      expect(find.text('Export JSON (backup)'), findsOneWidget);
      expect(find.text('Export CSV'), findsOneWidget);
    },
  );
}
