import 'dart:async';

import 'package:bookmark_manager/api/youtube_api.dart';
import 'package:bookmark_manager/generated/l10n.dart';
import 'package:bookmark_manager/main.dart';
import 'package:bookmark_manager/models/auth_tokens.dart';
import 'package:bookmark_manager/models/auth_user.dart';
import 'package:bookmark_manager/models/bookmark_collection.dart';
import 'package:bookmark_manager/models/bookmark_item.dart';
import 'package:bookmark_manager/models/bookmark_section.dart';
import 'package:bookmark_manager/models/graph_models.dart';
import 'package:bookmark_manager/providers/bookmark_provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:provider/provider.dart';
import 'package:bookmark_manager/providers/settings_provider.dart';
import 'package:bookmark_manager/providers/user_session_provider.dart';
import 'package:bookmark_manager/screens/section_screen.dart';
import 'package:bookmark_manager/screens/startup_loading_screen.dart';
import 'package:bookmark_manager/services/account_capability_service.dart';
import 'package:bookmark_manager/services/auth_service.dart';
import 'package:bookmark_manager/services/chrome_local_reader.dart';
import 'package:bookmark_manager/services/security_service.dart';
import 'package:bookmark_manager/services/workspace_cache_service.dart';
import 'package:bookmark_manager/services/workspace_graph_service.dart';
import 'package:bookmark_manager/widgets/background_sync_banner.dart';
import 'package:bookmark_manager/widgets/bookmark_list_pane.dart';
import 'package:bookmark_manager/widgets/bookmark_tile.dart';
import 'package:bookmark_manager/widgets/collection_pane.dart';
import 'package:bookmark_manager/widgets/collection_tile.dart';
import 'package:bookmark_manager/widgets/disabled_section_view.dart';
import 'package:bookmark_manager/widgets/graph_canvas_2d.dart';
import 'package:bookmark_manager/widgets/graph_canvas_3d.dart';
import 'package:bookmark_manager/widgets/inactive_subscriptions_dialog.dart';
import 'package:bookmark_manager/widgets/merge_collections_dialog.dart';
import 'package:bookmark_manager/widgets/pending_changes_bar.dart';
import 'package:bookmark_manager/widgets/quick_actions_pane.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestAuthService implements AuthService {
  _TestAuthService([this._restoredUser]);

  final AuthUser? _restoredUser;

  @override
  Future<AuthTokens?> refreshTokenIfNeeded() async => null;

  @override
  Future<AuthUser?> restoreSession() async => _restoredUser;

  @override
  Future<AuthSignInResult?> signInWithGoogle() async => null;

  @override
  Future<void> signOut() async {}
}

class _InMemoryChromeReader extends ChromeLocalReader {
  String? writtenPath;
  String? writtenJson;

  @override
  Future<String> readProfileFile(String path) async => '{}';

  @override
  Future<void> writeProfileFileWithBackup(
    String path,
    String updatedJson,
  ) async {
    writtenPath = path;
    writtenJson = updatedJson;
  }
}

class _StaticCapabilityService extends AccountCapabilityService {
  _StaticCapabilityService(this._result, {required super.youtubeApi});

  final CapabilityProbeResult _result;

  @override
  Future<CapabilityProbeResult> probeAndLoad(
    AuthUser user, {
    void Function(StartupProgress progress)? onProgress,
  }) async => _result;
}

class _DelayedCapabilityService extends AccountCapabilityService {
  _DelayedCapabilityService(this._completer, {required super.youtubeApi});

  final Completer<CapabilityProbeResult> _completer;
  void Function(StartupProgress progress)? lastOnProgress;

  @override
  Future<CapabilityProbeResult> probeAndLoad(
    AuthUser user, {
    void Function(StartupProgress progress)? onProgress,
  }) {
    lastOnProgress = onProgress;
    onProgress?.call(
      const StartupProgress(stage: StartupStage.loadingYouTube),
    );
    return _completer.future;
  }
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

Rect _graphNodeRect(WidgetTester tester, String id) {
  final canvas = find.byType(GraphCanvas2D);
  final paint = tester.widget<CustomPaint>(
    find.descendant(of: canvas, matching: find.byType(CustomPaint)),
  );
  final nodes = paint.painter!.semanticsBuilder!(tester.getSize(canvas));
  return nodes
      .singleWhere((node) => node.key == ValueKey(id))
      .rect
      .shift(tester.getTopLeft(canvas));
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
          find.text('Why does everything important run on Linux?'),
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
            .any((item) => item.title == 'The SECRET to Super Smell'),
        isTrue,
      );

      // Tap the collection badge inside BookmarkListPane (in All items).
      final badgeFinder = find.descendant(
        of: find.byType(BookmarkListPane),
        matching: find.text('Popular Science & Engineering'),
      );
      expect(badgeFinder, findsWidgets);
      await tester.tap(badgeFinder.first);
      await tester.pump(const Duration(milliseconds: 200));

      // Playlist selected: items from Top American Creators are filtered out.
      expect(
        provider.selectedCollectionId(BookmarkSection.youtube),
        'demo_yt_science',
      );
      expect(
        provider
            .visibleItems(BookmarkSection.youtube)
            .any((item) => item.title == 'The SECRET to Super Smell'),
        isFalse,
      );
      expect(
        find.text('Why does everything important run on Linux?'),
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

      await tester.enterText(collectionSearch, 'American');
      await tester.pump(const Duration(milliseconds: 150));

      expect(
        find.descendant(
          of: find.byType(CollectionPane),
          matching: find.text('Top American Creators'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(CollectionPane),
          matching: find.text('Popular Science & Engineering'),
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
          matching: find.text('Popular Science & Engineering'),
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
          matching: find.text('Top American Creators'),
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
      expect(find.text('Remove unavailable videos'), findsNothing);
      expect(find.text('Scan…'), findsOneWidget);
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
        matching: find.text('Top American Creators'),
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
          matching: find.text('Top American Creators'),
        ),
        findsNothing,
      );

      await tester.tap(find.text('Cancel'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.descendant(
          of: find.byType(CollectionPane),
          matching: find.text('Top American Creators'),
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
      // Default 1 yr (12 mo): 3 inactive of 5 (16m, 30m, 100m)
      expect(find.text('Inactive: 3 of 5'), findsOneWidget);
      expect(find.text('Kurzgesagt – In a Nutshell'), findsOneWidget);
      expect(find.text('Mark Rober'), findsNothing);

      // Switch threshold to 6 mo -> 8m channel also appears (4 of 5)
      await tester.tap(
        find.descendant(
          of: find.byType(InactiveSubscriptionsDialog),
          matching: find.text('6 mo'),
        ),
      );
      await tester.pump();
      expect(find.text('Inactive: 4 of 5'), findsOneWidget);
      expect(find.text('Mark Rober'), findsOneWidget);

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

  testWidgets(
    'shows Chrome restart hint SnackBar when saving changes to a linked Chrome profile',
    (tester) async {
      tester.view.physicalSize = const Size(1194, 834) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues(<String, Object>{});
      FlutterSecureStorage.setMockInitialValues(<String, String>{});

      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsProvider(prefs: prefs);
      await settings.initialize();
      await settings.setLocale(const Locale('en'));

      final now = DateTime.utc(2026, 3, 1);
      final chromeUser = AuthUser(
        id: 'u_chrome',
        email: 'user@example.com',
        displayName: 'User',
        chromeEnabled: true,
        chromeProfilePath: 'C:/fake/Default/Bookmarks',
        chromeProfileLabel: 'Google Chrome — Default',
        lastCheckedAt: now,
      );
      final chromeBar = BookmarkCollection(
        id: 'chr_col_1',
        section: BookmarkSection.chrome,
        title: 'Bookmarks Bar',
        externalId: '1',
        order: 0,
        createdAt: now,
        updatedAt: now,
      );
      final item1 = BookmarkItem(
        id: 'chr_item_1',
        section: BookmarkSection.chrome,
        collectionId: 'chr_col_1',
        title: 'First Link',
        url: 'https://example.com/1',
        order: 0,
        addedAt: now,
        updatedAt: now,
        externalId: '10',
      );
      final item2 = BookmarkItem(
        id: 'chr_item_2',
        section: BookmarkSection.chrome,
        collectionId: 'chr_col_1',
        title: 'Second Link',
        url: 'https://example.com/2',
        order: 1,
        addedAt: now,
        updatedAt: now,
        externalId: '11',
      );

      final probeResult = CapabilityProbeResult(
        user: chromeUser,
        collections: <BookmarkCollection>[chromeBar],
        items: <BookmarkItem>[item1, item2],
      );

      final youtubeApi = YouTubeApi();
      final chromeReader = _InMemoryChromeReader();
      final session = UserSessionProvider(
        authService: _TestAuthService(chromeUser),
        capabilityService: _StaticCapabilityService(
          probeResult,
          youtubeApi: youtubeApi,
        ),
        securityService: SecurityService(),
      );
      final initialized = await session.initializeSession();
      final bookmarks = BookmarkProvider(
        youtubeApi: youtubeApi,
        chromeReader: chromeReader,
      );
      if (initialized != null) {
        bookmarks.applyCapabilityResult(initialized);
      }

      bookmarks.selectCollection(BookmarkSection.chrome, 'chr_col_1');
      bookmarks.reorderItems(BookmarkSection.chrome, 0, 1);

      await tester.pumpWidget(
        MultiProvider(
          providers: <ChangeNotifierProvider<ChangeNotifier>>[
            ChangeNotifierProvider<SettingsProvider>.value(value: settings),
            ChangeNotifierProvider<UserSessionProvider>.value(value: session),
            ChangeNotifierProvider<BookmarkProvider>.value(value: bookmarks),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
            home: const SectionScreen(section: BookmarkSection.chrome),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('Save & Sync'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(chromeReader.writtenPath, 'C:/fake/Default/Bookmarks');
      expect(chromeReader.writtenJson, isNotNull);
      expect(
        find.text(
          'Changes saved to the Chrome profile file. Restart Chrome to pick up the updates.',
        ),
        findsOneWidget,
      );
    },
  );

  for (final size in const <Size>[Size(1194, 834), Size(466, 1010)]) {
    testWidgets(
      'opens global Graph tab, switches between 2D and 3D modes, and filters cleanly at ${size.width}x${size.height}',
      (tester) async {
        tester.view.physicalSize = size * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);

        final app = await _createTestApp();
        await tester.pumpWidget(app);
        await tester.pump(const Duration(milliseconds: 200));

        await tester.ensureVisible(find.text('Demo Access'));
        await tester.tap(find.text('Demo Access'));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.text('Graph').first);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byType(GraphCanvas2D), findsOneWidget);
        expect(find.textContaining('nodes •'), findsOneWidget);
        final folder = _graphNodeRect(tester, 'col:demo_yt_science');
        expect(folder.height, greaterThanOrEqualTo(32));
        await tester.tapAt(folder.center);
        await tester.pumpAndSettle();
        expect(
          _graphNodeRect(tester, 'item:demo_yt_1').width,
          greaterThan(150),
        );
        await tester.tap(find.byIcon(Icons.close).last);
        await tester.pumpAndSettle();

        // Switch to 3D Obsidian mode
        await tester.tap(find.byIcon(Icons.view_in_ar_outlined).first);
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(GraphCanvas3D), findsOneWidget);

        // Open settings and toggle bookmarks visibility
        await tester.tap(find.byIcon(Icons.tune_outlined).first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Show bookmarks & videos'), findsOneWidget);
        await tester.ensureVisible(find.text('Show bookmarks & videos'));
        await tester.tap(find.text('Show bookmarks & videos'));
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.byType(GraphCanvas3D), findsOneWidget);
      },
    );
  }

  testWidgets(
    'shows StartupLoadingScreen immediately while session initializes, then transitions to app',
    (tester) async {
      tester.view.physicalSize = const Size(1194, 834) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues(<String, Object>{});
      FlutterSecureStorage.setMockInitialValues(<String, String>{});

      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsProvider(prefs: prefs);
      await settings.initialize();
      await settings.setLocale(const Locale('en'));

      final now = DateTime.utc(2026, 3, 1);
      final user = AuthUser(
        id: 'u_startup',
        email: 'user@example.com',
        displayName: 'User',
        chromeEnabled: true,
        lastCheckedAt: now,
      );
      final chromeBar = BookmarkCollection(
        id: 'chr_startup_1',
        section: BookmarkSection.chrome,
        title: 'Bookmarks Bar',
        order: 0,
        createdAt: now,
        updatedAt: now,
      );

      final completer = Completer<CapabilityProbeResult>();
      final youtubeApi = YouTubeApi();
      final capabilityService = _DelayedCapabilityService(
        completer,
        youtubeApi: youtubeApi,
      );
      final session = UserSessionProvider(
        authService: _TestAuthService(user),
        capabilityService: capabilityService,
        securityService: SecurityService(),
      );
      final bookmarks = BookmarkProvider(youtubeApi: youtubeApi);

      await tester.pumpWidget(
        BookmarkManagerApp(
          settingsProvider: settings,
          userSessionProvider: session,
          bookmarkProvider: bookmarks,
          youtubeApi: youtubeApi,
          autoInitializeSession: true,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(StartupLoadingScreen), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('Loading YouTube playlists…'), findsOneWidget);

      capabilityService.lastOnProgress?.call(
        const StartupProgress(
          stage: StartupStage.loadingYouTube,
          detail: 'Liked Videos',
          completed: 2500,
          total: 5000,
          itemsLoaded: 2500,
          playlistsDone: 77,
          playlistsTotal: 78,
        ),
      );
      await tester.pump();
      expect(
        find.text('"Liked Videos" • 2500 of 5000 videos (78 playlists)'),
        findsOneWidget,
      );
      final ytIndicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(ytIndicator.value, closeTo(0.5, 0.001));

      capabilityService.lastOnProgress?.call(
        const StartupProgress(
          stage: StartupStage.loadingChrome,
          detail: 'Google Chrome — Default',
          completed: 1,
          total: 1,
          itemsLoaded: 120,
        ),
      );
      await tester.pump();
      expect(find.text('Reading Chrome bookmarks…'), findsOneWidget);
      expect(
        find.text('Profile: Google Chrome — Default • 120 bookmarks'),
        findsOneWidget,
      );

      completer.complete(
        CapabilityProbeResult(
          user: user,
          collections: <BookmarkCollection>[chromeBar],
          items: const <BookmarkItem>[],
        ),
      );
      for (var i = 0; i < 20 && session.isInitializing; i++) {
        await tester.pump(const Duration(milliseconds: 25));
      }
      expect(session.isInitializing, isFalse);
      expect(session.isAuthenticated, isTrue);
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 3),
      );

      expect(find.byType(StartupLoadingScreen), findsNothing);
      expect(find.text('Bookmarks Bar'), findsWidgets);
    },
  );

  testWidgets(
    'allows resizing CollectionPane via drag handle and enforces minimum header width',
    (tester) async {
      tester.view.physicalSize = const Size(1194, 834) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final app = await _createTestApp();
      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 200));

      await tester.ensureVisible(find.text('Demo Access'));
      await tester.tap(find.text('Demo Access'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('Chrome').first);
      await tester.pump(const Duration(milliseconds: 300));

      final foldersFinder = find.descendant(
        of: find.byType(CollectionPane),
        matching: find.text('Folders'),
      );
      expect(foldersFinder, findsOneWidget);
      expect(tester.getSize(foldersFinder).height, lessThanOrEqualTo(30.0));

      final initialWidth = tester.getSize(find.byType(CollectionPane)).width;
      final handleFinder = find.byKey(
        const ValueKey<String>('collection_pane_resize_handle'),
      );
      expect(handleFinder, findsOneWidget);

      await tester.drag(handleFinder, const Offset(120, 0));
      await tester.pump(const Duration(milliseconds: 200));

      final widenedWidth = tester.getSize(find.byType(CollectionPane)).width;
      expect(widenedWidth, greaterThan(initialWidth + 80));

      // Attempt to shrink well below minimum: clamps cleanly and keeps single-line title.
      await tester.drag(handleFinder, const Offset(-450, 0));
      await tester.pump(const Duration(milliseconds: 200));

      final minClampedWidth = tester.getSize(find.byType(CollectionPane)).width;
      expect(minClampedWidth, greaterThanOrEqualTo(250));
      expect(tester.getSize(foldersFinder).height, lessThanOrEqualTo(30.0));
    },
  );

  testWidgets(
    '2D Graph smoothly zooms in on block click and zooms out when deselected',
    (tester) async {
      tester.view.physicalSize = const Size(1194, 834) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final app = await _createTestApp();
      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 200));

      await tester.ensureVisible(find.text('Demo Access'));
      await tester.tap(find.text('Demo Access'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('Graph').first);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 200));

      final canvasFinder = find.byType(GraphCanvas2D);
      expect(canvasFinder, findsOneWidget);

      final root = _graphNodeRect(tester, 'root');
      expect(root.height, greaterThan(30));
      await tester.tapAt(root.center);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 420));

      expect(find.text('Connections: 2'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 420));

      expect(find.text('Connections: 2'), findsNothing);
    },
  );

  testWidgets(
    'uses workspace cache for instant warm boot and shows bottom BackgroundSyncBanner on background refresh',
    (tester) async {
      tester.view.physicalSize = const Size(1194, 834) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues(<String, Object>{});
      FlutterSecureStorage.setMockInitialValues(<String, String>{});

      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsProvider(prefs: prefs);
      await settings.initialize();
      await settings.setLocale(const Locale('en'));

      final now = DateTime.utc(2026, 4, 2);
      const user = AuthUser(
        id: 'u_cached',
        email: 'cached@example.com',
        displayName: 'Cached User',
        chromeEnabled: true,
      );
      final cachedBar = BookmarkCollection(
        id: 'chr_cached_bar',
        section: BookmarkSection.chrome,
        title: 'Bookmarks Bar',
        order: 0,
        createdAt: now,
        updatedAt: now,
      );
      final cachedBookmark = BookmarkItem(
        id: 'chr_item_cached',
        section: BookmarkSection.chrome,
        collectionId: 'chr_cached_bar',
        title: 'Cached Entry',
        url: 'https://dart.dev/',
        subtitle: 'dart.dev',
        order: 0,
        addedAt: now,
        updatedAt: now,
      );

      final fakeCache = _FakeWorkspaceCacheService(
        initialSnapshot: CachedWorkspaceSnapshot(
          user: user,
          collections: <BookmarkCollection>[cachedBar],
          items: <BookmarkItem>[cachedBookmark],
          cachedAt: now,
        ),
      );

      final completer = Completer<CapabilityProbeResult>();
      final youtubeApi = YouTubeApi();
      final capabilityService = _DelayedCapabilityService(
        completer,
        youtubeApi: youtubeApi,
      );
      final session = UserSessionProvider(
        authService: _TestAuthService(user),
        capabilityService: capabilityService,
        securityService: SecurityService(),
        workspaceCacheService: fakeCache,
      );
      final bookmarks = BookmarkProvider(youtubeApi: youtubeApi);

      await tester.pumpWidget(
        BookmarkManagerApp(
          settingsProvider: settings,
          userSessionProvider: session,
          bookmarkProvider: bookmarks,
          youtubeApi: youtubeApi,
          autoInitializeSession: true,
        ),
      );
      for (var i = 0; i < 10 && session.isInitializing; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }

      // Opens immediately with cached data and shows bottom background refresh banner.
      expect(find.byType(StartupLoadingScreen), findsNothing);
      expect(find.text('Cached Entry'), findsOneWidget);
      expect(find.byType(BackgroundSyncBanner), findsOneWidget);
      expect(find.textContaining('Refreshing:'), findsOneWidget);

      final freshBookmark = BookmarkItem(
        id: 'chr_item_fresh',
        section: BookmarkSection.chrome,
        collectionId: 'chr_cached_bar',
        title: 'Fresh Synced Entry',
        url: 'https://flutter.dev/',
        subtitle: 'flutter.dev',
        order: 1,
        addedAt: now,
        updatedAt: now,
      );
      completer.complete(
        CapabilityProbeResult(
          user: user,
          collections: <BookmarkCollection>[cachedBar],
          items: <BookmarkItem>[cachedBookmark, freshBookmark],
        ),
      );
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.text('Fresh Synced Entry'), findsOneWidget);
      expect(find.text('Updated from source (1 changes)'), findsOneWidget);
      expect(fakeCache.savedSnapshot?.items.length, 2);

      // Dismiss bottom banner cleanly before test disposal timers fire.
      await tester.tap(
        find.descendant(
          of: find.byType(BackgroundSyncBanner),
          matching: find.byIcon(Icons.close),
        ),
      );
      await tester.pump();
    },
  );

  testWidgets(
    'renders and scrolls 2,000 indexed items smoothly in All items across regular and compact modes',
    (tester) async {
      tester.view.physicalSize = const Size(1194, 834) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final now = DateTime.utc(2026, 4, 2);
      final collections = List<BookmarkCollection>.generate(
        20,
        (idx) => BookmarkCollection(
          id: 'chr_col_$idx',
          section: BookmarkSection.chrome,
          title: 'Folder $idx',
          order: idx,
          createdAt: now,
          updatedAt: now,
        ),
      );
      final items = List<BookmarkItem>.generate(
        2000,
        (idx) => BookmarkItem(
          id: 'chr_item_$idx',
          section: BookmarkSection.chrome,
          collectionId: 'chr_col_${idx % 20}',
          title: 'Indexed Bookmark #${idx.toString().padLeft(4, '0')}',
          url: 'https://example.com/item/$idx',
          subtitle: 'example.com',
          tags: idx % 3 == 0 ? const <String>['work', 'ref'] : const <String>[],
          order: idx,
          addedAt: now.subtract(Duration(minutes: idx)),
          updatedAt: now,
        ),
      );

      SharedPreferences.setMockInitialValues(<String, Object>{});
      FlutterSecureStorage.setMockInitialValues(<String, String>{});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsProvider(prefs: prefs);
      await settings.initialize();
      await settings.setLocale(const Locale('en'));

      const user = AuthUser(
        id: 'u_large',
        email: 'large@example.com',
        displayName: 'Large User',
        chromeEnabled: true,
      );
      final youtubeApi = YouTubeApi();
      final preCompleted = Completer<CapabilityProbeResult>()
        ..complete(
          CapabilityProbeResult(
            user: user,
            collections: collections,
            items: items,
          ),
        );
      final session = UserSessionProvider(
        authService: _TestAuthService(user),
        capabilityService: _DelayedCapabilityService(
          preCompleted,
          youtubeApi: youtubeApi,
        ),
        securityService: SecurityService(),
      );
      await session.initializeSession();
      final bookmarks = BookmarkProvider(youtubeApi: youtubeApi)
        ..loadInitialSnapshot(collections: collections, items: items);

      await tester.pumpWidget(
        BookmarkManagerApp(
          settingsProvider: settings,
          userSessionProvider: session,
          bookmarkProvider: bookmarks,
          youtubeApi: youtubeApi,
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(BookmarkListPane), findsOneWidget);
      final listViewFinder = find.descendant(
        of: find.byType(BookmarkListPane),
        matching: find.byType(ListView),
      );
      expect(listViewFinder, findsOneWidget);
      final listView = tester.widget<ListView>(listViewFinder);
      expect(listView.itemExtent, isNotNull);

      // Jump far down the 2,000-item indexed list instantaneously.
      final expectedDeepTitle = bookmarks
          .visibleItems(BookmarkSection.chrome)[1500]
          .title;
      listView.controller!.jumpTo(listView.itemExtent! * 1500);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text(expectedDeepTitle), findsOneWidget);

      // Toggle compact mode and verify fixed extent updates without overflow.
      await tester.tap(find.byTooltip('Compact view'));
      await tester.pump(const Duration(milliseconds: 100));
      final compactList = tester.widget<ListView>(listViewFinder);
      expect(compactList.itemExtent!, lessThan(listView.itemExtent!));

      // Resize to narrow mobile viewport and verify whole-screen scrolling with scrollable header.
      tester.view.physicalSize = const Size(466, 1010) * 2;
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(BookmarkListPane), findsOneWidget);

      final mobileScrollFinder = find.descendant(
        of: find.byType(BookmarkListPane),
        matching: find.byType(CustomScrollView),
      );
      expect(mobileScrollFinder, findsOneWidget);
      final mobileScroll = tester.widget<CustomScrollView>(mobileScrollFinder);
      mobileScroll.controller!.jumpTo(0);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('Collections:'), findsOneWidget);

      mobileScroll.controller!.jumpTo(compactList.itemExtent! * 40);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('Collections:'), findsNothing);
      expect(
        find.text(bookmarks.visibleItems(BookmarkSection.chrome)[40].title),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'sorts and scrolls 500 indexed collections in CollectionPane and locks sort as manual',
    (tester) async {
      tester.view.physicalSize = const Size(1194, 834) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final now = DateTime.utc(2026, 5, 1);
      final collections = List<BookmarkCollection>.generate(
        500,
        (idx) => BookmarkCollection(
          id: 'yt_col_${idx.toString().padLeft(3, '0')}',
          section: BookmarkSection.youtube,
          title: 'Playlist ${idx.toString().padLeft(3, '0')}',
          order: idx,
          createdAt: now.subtract(Duration(days: 500 - idx)),
          updatedAt: now,
        ),
      );
      final items = <BookmarkItem>[
        BookmarkItem(
          id: 'v_top_recent',
          section: BookmarkSection.youtube,
          collectionId: 'yt_col_499',
          title: 'Newest Added Item',
          url: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
          order: 0,
          addedAt: now,
          updatedAt: now,
          publishedAt: now,
        ),
      ];

      SharedPreferences.setMockInitialValues(<String, Object>{});
      FlutterSecureStorage.setMockInitialValues(<String, String>{});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsProvider(prefs: prefs);
      await settings.initialize();
      await settings.setLocale(const Locale('en'));

      const user = AuthUser(
        id: 'u_cols_500',
        email: 'cols500@example.com',
        displayName: 'Cols 500',
        youtubeEnabled: true,
      );
      final youtubeApi = YouTubeApi();
      final preCompleted = Completer<CapabilityProbeResult>()
        ..complete(
          CapabilityProbeResult(
            user: user,
            collections: collections,
            items: items,
          ),
        );
      final session = UserSessionProvider(
        authService: _TestAuthService(user),
        capabilityService: _DelayedCapabilityService(
          preCompleted,
          youtubeApi: youtubeApi,
        ),
        securityService: SecurityService(),
      );
      await session.initializeSession();
      final bookmarks = BookmarkProvider(youtubeApi: youtubeApi)
        ..loadInitialSnapshot(collections: collections, items: items);

      await tester.pumpWidget(
        BookmarkManagerApp(
          settingsProvider: settings,
          userSessionProvider: session,
          bookmarkProvider: bookmarks,
          youtubeApi: youtubeApi,
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      final paneFinder = find.byType(CollectionPane);
      expect(paneFinder, findsOneWidget);

      final reorderableFinder = find.descendant(
        of: paneFinder,
        matching: find.byType(ReorderableListView),
      );
      expect(reorderableFinder, findsOneWidget);
      final manualList = tester.widget<ReorderableListView>(reorderableFinder);
      expect(manualList.itemExtent, isNotNull);
      expect(find.text('Playlist 000'), findsOneWidget);

      // Jump deep into 500-playlist left pane instantaneously.
      manualList.scrollController!.jumpTo(manualList.itemExtent! * 400);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Playlist 400'), findsOneWidget);

      // Open left sort menu and sort by Title Z -> A (499 comes first).
      await tester.tap(
        find.byKey(const ValueKey<String>('collection_sort_menu_button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Title: Z → A'));
      await tester.pumpAndSettle();

      final sortedListFinder = find.descendant(
        of: paneFinder,
        matching: find.byType(ListView),
      );
      expect(sortedListFinder, findsOneWidget);
      expect(tester.widget<ListView>(sortedListFinder).itemExtent, isNotNull);
      expect(
        find.descendant(of: paneFinder, matching: find.text('Playlist 499')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('collection_sort_lock_manual_button')),
        findsOneWidget,
      );

      // Lock sorted order as manual.
      await tester.tap(
        find.byKey(const ValueKey<String>('collection_sort_lock_manual_button')),
      );
      await tester.pump(const Duration(milliseconds: 150));
      expect(bookmarks.hasPendingChangesFor(BookmarkSection.youtube), isTrue);
      expect(
        find.descendant(of: paneFinder, matching: find.text('Playlist 499')),
        findsOneWidget,
      );

      // Narrow mobile viewport: open collections bottom sheet without overflow.
      tester.view.physicalSize = const Size(466, 1010) * 2;
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('Playlists').first);
      await tester.pumpAndSettle();
      expect(find.byType(CollectionPane), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(CollectionPane),
          matching: find.text('Playlist 499'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'sprouts folder links on 2D Graph click and highlights & scrolls to folder and item on Open in list',
    (tester) async {
      tester.view.physicalSize = const Size(1194, 834) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final now = DateTime.utc(2026, 5, 1);
      final collections = List<BookmarkCollection>.generate(
        25,
        (idx) => BookmarkCollection(
          id: 'yt_col_${idx.toString().padLeft(2, '0')}',
          section: BookmarkSection.youtube,
          title: 'Channel List ${idx.toString().padLeft(2, '0')}',
          order: idx,
          createdAt: now,
          updatedAt: now,
        ),
      );
      final items = <BookmarkItem>[
        BookmarkItem(
          id: 'v_target_0',
          section: BookmarkSection.youtube,
          collectionId: 'yt_col_24',
          title: 'Target Launch Video',
          url: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
          subtitle: 'Creator Channel',
          order: 0,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'v_target_1',
          section: BookmarkSection.youtube,
          collectionId: 'yt_col_24',
          title: 'Target Deep Dive',
          url: 'https://www.youtube.com/watch?v=oHg5SJYRHA0',
          subtitle: 'Creator Channel',
          order: 1,
          addedAt: now,
          updatedAt: now,
        ),
      ];

      SharedPreferences.setMockInitialValues(<String, Object>{});
      FlutterSecureStorage.setMockInitialValues(<String, String>{});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsProvider(prefs: prefs);
      await settings.initialize();
      await settings.setLocale(const Locale('en'));

      const user = AuthUser(
        id: 'u_graph_expand',
        email: 'graph@example.com',
        displayName: 'Graph User',
        youtubeEnabled: true,
      );
      final youtubeApi = YouTubeApi();
      final preCompleted = Completer<CapabilityProbeResult>()
        ..complete(
          CapabilityProbeResult(
            user: user,
            collections: collections,
            items: items,
          ),
        );
      final session = UserSessionProvider(
        authService: _TestAuthService(user),
        capabilityService: _DelayedCapabilityService(
          preCompleted,
          youtubeApi: youtubeApi,
        ),
        securityService: SecurityService(),
      );
      await session.initializeSession();
      final bookmarks = BookmarkProvider(youtubeApi: youtubeApi)
        ..loadInitialSnapshot(collections: collections, items: items);

      await tester.pumpWidget(
        BookmarkManagerApp(
          settingsProvider: settings,
          userSessionProvider: session,
          bookmarkProvider: bookmarks,
          youtubeApi: youtubeApi,
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      // Navigate to Graph. By default leaf items are hidden.
      await tester.tap(find.text('Graph').first);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 200));

      final canvasFinder = find.byType(GraphCanvas2D);
      expect(canvasFinder, findsOneWidget);
      var canvasWidget = tester.widget<GraphCanvas2D>(canvasFinder);
      expect(
        canvasWidget.graph.nodes.any((n) => n.kind == GraphNodeKind.item),
        isFalse,
      );

      // Tap Channel List 24 block on canvas to sprout its internal video nodes.
      final targetColNodeId = WorkspaceGraphService.collectionNodeId(
        'yt_col_24',
      );
      await tester.drag(canvasFinder, const Offset(0, -740));
      await tester.pumpAndSettle();
      await tester.tapAt(_graphNodeRect(tester, targetColNodeId).center);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 420));

      canvasWidget = tester.widget<GraphCanvas2D>(canvasFinder);
      expect(
        canvasWidget.graph.nodeById.containsKey(
          WorkspaceGraphService.itemNodeId('v_target_1'),
        ),
        isTrue,
      );
      expect(
        canvasWidget
            .graph
            .nodeById[WorkspaceGraphService.itemNodeId('v_target_1')]
            ?.subtitle,
        'Creator Channel',
      );

      final itemRect = _graphNodeRect(
        tester,
        WorkspaceGraphService.itemNodeId('v_target_1'),
      );
      await tester.tapAt(itemRect.center);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 420));

      // Sprouted branches remain visible and inspector displays the item.
      canvasWidget = tester.widget<GraphCanvas2D>(canvasFinder);
      expect(
        canvasWidget.graph.nodeById.containsKey(
          WorkspaceGraphService.itemNodeId('v_target_0'),
        ),
        isTrue,
      );
      expect(find.text('Target Deep Dive'), findsOneWidget);

      // Click Open in list -> switches to YouTube, highlights & scrolls to both Channel List 24 and Target Deep Dive.
      await tester.tap(find.text('Open in list'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SectionScreen), findsOneWidget);
      final highlightedColTileFinder = find.byWidgetPredicate(
        (w) => w is CollectionTile && w.collection.id == 'yt_col_24',
      );
      expect(highlightedColTileFinder, findsOneWidget);
      expect(
        tester.widget<CollectionTile>(highlightedColTileFinder).isHighlighted,
        isTrue,
      );

      final highlightedItemTileFinder = find.byWidgetPredicate(
        (w) => w is BookmarkTile && w.item.id == 'v_target_1',
      );
      expect(highlightedItemTileFinder, findsOneWidget);
      final itemTile = tester.widget<BookmarkTile>(highlightedItemTileFinder);
      expect(itemTile.isHighlighted, isTrue);
      expect(itemTile.isSelected, isTrue);
    },
  );

  testWidgets(
    'toggles excluding and including Liked Videos inside YouTube All items via CollectionPane and BookmarkListPane',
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
            title: 'Tech Playlist',
            externalId: 'PL_1',
            order: 1,
            createdAt: now,
            updatedAt: now,
          ),
        ],
        items: <BookmarkItem>[
          BookmarkItem(
            id: 'v_ll_1',
            section: BookmarkSection.youtube,
            collectionId: 'yt_ll',
            title: 'Hidden When Excluded Video',
            url: 'https://www.youtube.com/watch?v=11111111111',
            order: 0,
            addedAt: now,
            updatedAt: now,
          ),
          BookmarkItem(
            id: 'v_pl_1',
            section: BookmarkSection.youtube,
            collectionId: 'yt_pl1',
            title: 'Always Visible Playlist Video',
            url: 'https://www.youtube.com/watch?v=22222222222',
            order: 0,
            addedAt: now,
            updatedAt: now,
          ),
        ],
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Hidden When Excluded Video'), findsOneWidget);
      expect(find.text('Always Visible Playlist Video'), findsOneWidget);

      // Toggle off via CollectionPane icon button inside All items row.
      await tester.tap(
        find.byKey(const ValueKey<String>('all_items_toggle_liked_button')),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Hidden When Excluded Video'), findsNothing);
      expect(find.text('Always Visible Playlist Video'), findsOneWidget);
      expect(provider.allItemsCountForSection(BookmarkSection.youtube), 1);

      // Toggle back on via BookmarkListPane filter chip.
      await tester.tap(
        find.byKey(const ValueKey<String>('all_items_include_liked_chip')),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Hidden When Excluded Video'), findsOneWidget);
      expect(find.text('Always Visible Playlist Video'), findsOneWidget);
      expect(provider.allItemsCountForSection(BookmarkSection.youtube), 2);
    },
  );
}

class _FakeWorkspaceCacheService extends WorkspaceCacheService {
  _FakeWorkspaceCacheService({this.initialSnapshot});

  final CachedWorkspaceSnapshot? initialSnapshot;
  CachedWorkspaceSnapshot? savedSnapshot;

  @override
  Future<CachedWorkspaceSnapshot?> load(AuthUser user) async {
    final snap = initialSnapshot;
    if (snap != null && snap.user.id == user.id) return snap;
    return null;
  }

  @override
  Future<void> save(CachedWorkspaceSnapshot snapshot) async {
    savedSnapshot = snapshot;
  }

  @override
  Future<void> clear(String userId) async {
    savedSnapshot = null;
  }
}
