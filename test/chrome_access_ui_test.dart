import 'package:bookmark_manager/api/youtube_api.dart';
import 'package:bookmark_manager/generated/l10n.dart';
import 'package:bookmark_manager/models/auth_user.dart';
import 'package:bookmark_manager/models/bookmark_collection.dart';
import 'package:bookmark_manager/models/bookmark_item.dart';
import 'package:bookmark_manager/models/bookmark_section.dart';
import 'package:bookmark_manager/services/account_capability_service.dart';
import 'package:bookmark_manager/services/chrome_local_reader.dart';
import 'package:bookmark_manager/services/macos_access_service.dart';
import 'package:bookmark_manager/widgets/disabled_section_view.dart';
import 'package:bookmark_manager/widgets/macos_chrome_access_card.dart';
import 'package:dio/dio.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _DeniedChromeReader extends ChromeLocalReader {
  @override
  Future<ChromeProfileDiscoveryResult>
  discoverLocalChromeProfilesDetailed() async {
    return const ChromeProfileDiscoveryResult(
      profiles: <ChromeProfileFile>[],
      accessDenied: true,
      blockedPaths: <String>[
        '/Users/test/Library/Application Support/Google/Chrome',
      ],
      diagnosticMessage: 'Operation not permitted (errno = 1)',
    );
  }
}

class _HealthyYouTubeApi extends YouTubeApi {
  _HealthyYouTubeApi() : super(dio: Dio());

  @override
  Future<YouTubeAccountStatus> checkYouTubeAccount() async {
    return const YouTubeAccountStatus(
      hasYouTube: true,
      channelTitle: 'My Channel',
    );
  }

  @override
  Future<({List<BookmarkCollection> collections, List<BookmarkItem> items})>
  fetchAllPlaylistsAndItems({
    String? likesPlaylistId,
    void Function({
      required String playlistTitle,
      required int loadedVideos,
      required int totalVideos,
      required int completedPlaylists,
      required int totalPlaylists,
    })?
    onProgress,
  }) async {
    return (collections: <BookmarkCollection>[], items: <BookmarkItem>[]);
  }
}

class _RecordingMacOSAccessService extends MacOSAccessService {
  int filesAndFoldersCalls = 0;
  int fullDiskAccessCalls = 0;
  int revealAppCalls = 0;

  @override
  Future<bool> openFilesAndFoldersSettings() async {
    filesAndFoldersCalls++;
    return true;
  }

  @override
  Future<bool> openFullDiskAccessSettings() async {
    fullDiskAccessCalls++;
    return true;
  }

  @override
  Future<bool> revealAppInFinder() async {
    revealAppCalls++;
    return true;
  }
}

Widget _wrapWithL10n(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: S.delegate.supportedLocales,
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      S.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    home: Scaffold(body: child),
  );
}

void main() {
  test('AuthUser round-trips chromeAccessDenied and chromeDiagnostic', () {
    const user = AuthUser(
      id: 'u1',
      email: 'u@example.com',
      displayName: 'User',
      chromeAccessDenied: true,
      chromeDiagnostic: 'Operation not permitted',
    );
    final restored = AuthUser.fromMap(user.toMap());
    expect(restored.chromeAccessDenied, isTrue);
    expect(restored.chromeDiagnostic, 'Operation not permitted');

    final legacy = AuthUser.fromMap(const <String, dynamic>{
      'id': 'u2',
      'email': 'u2@example.com',
      'displayName': 'Legacy',
    });
    expect(legacy.chromeAccessDenied, isFalse);
    expect(legacy.chromeDiagnostic, isNull);
  });

  test(
    'AccountCapabilityService sets chromeAccessDenied without breaking YouTube',
    () async {
      final service = AccountCapabilityService(
        youtubeApi: _HealthyYouTubeApi(),
        chromeReader: _DeniedChromeReader(),
      );
      const input = AuthUser(
        id: 'u1',
        email: 'u@example.com',
        displayName: 'User',
      );

      final result = await service.probeAndLoad(input);
      expect(result.user.youtubeEnabled, isTrue);
      expect(result.user.chromeEnabled, isFalse);
      expect(result.user.chromeAccessDenied, isTrue);
      expect(
        result.user.chromeDiagnostic,
        'Operation not permitted (errno = 1)',
      );
      expect(result.loadError, isNull);
    },
  );

  testWidgets(
    'DisabledSectionView shows both Files & Folders and Full Disk Access actions when enabled',
    (tester) async {
      final accessService = _RecordingMacOSAccessService();
      var chooseCalls = 0;

      await tester.pumpWidget(
        _wrapWithL10n(
          DisabledSectionView(
            section: BookmarkSection.chrome,
            isChecking: false,
            onRecheck: () {},
            onImportChrome: () {},
            onChooseChromeFolder: () => chooseCalls++,
            showMacOSChromeAccess: true,
            macOSAccessService: accessService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MacOSChromeAccessCard), findsOneWidget);
      expect(find.text('Files & Folders (Chrome)'), findsOneWidget);
      expect(find.text('Full Disk Access'), findsOneWidget);
      expect(find.text('Reveal app in Finder'), findsOneWidget);
      expect(find.text('Choose Chrome folder / file'), findsOneWidget);

      for (final label in const <String>[
        'Files & Folders (Chrome)',
        'Full Disk Access',
        'Reveal app in Finder',
        'Choose Chrome folder / file',
      ]) {
        final finder = find.text(label);
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
      }
      await tester.pump();

      expect(accessService.filesAndFoldersCalls, 1);
      expect(accessService.fullDiskAccessCalls, 1);
      expect(accessService.revealAppCalls, 1);
      expect(chooseCalls, 1);
    },
  );

  testWidgets(
    'DisabledSectionView hides MacOSChromeAccessCard when showMacOSChromeAccess is false',
    (tester) async {
      await tester.pumpWidget(
        _wrapWithL10n(
          DisabledSectionView(
            section: BookmarkSection.chrome,
            isChecking: false,
            onRecheck: () {},
            onImportChrome: () {},
            showMacOSChromeAccess: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MacOSChromeAccessCard), findsNothing);
      expect(find.text('Files & Folders (Chrome)'), findsNothing);
      expect(find.text('Full Disk Access'), findsNothing);
    },
  );
}
