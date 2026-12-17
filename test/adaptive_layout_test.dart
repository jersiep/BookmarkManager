import 'package:bookmark_manager/api/youtube_api.dart';
import 'package:bookmark_manager/main.dart';
import 'package:bookmark_manager/models/auth_tokens.dart';
import 'package:bookmark_manager/models/auth_user.dart';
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
import 'package:bookmark_manager/widgets/pending_changes_bar.dart';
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

      // Both playlists' videos are visible in All items initially.
      expect(
        find.text('Wayland Compositors Explained for Desktop Engineers'),
        findsWidgets,
      );

      // Tap the collection badge inside BookmarkListPane (in All items).
      final badgeFinder = find.descendant(
        of: find.byType(BookmarkListPane),
        matching: find.text('Flutter & Dart Deep Dives'),
      );
      expect(badgeFinder, findsWidgets);
      await tester.tap(badgeFinder.first);
      await tester.pump(const Duration(milliseconds: 200));

      // Playlist selected: items from System Design & Linux disappear.
      expect(
        find.text('Wayland Compositors Explained for Desktop Engineers'),
        findsNothing,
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
}
