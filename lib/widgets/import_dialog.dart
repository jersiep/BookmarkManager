import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/bookmark_section.dart';
import '../providers/bookmark_provider.dart';
import '../providers/user_session_provider.dart';
import '../services/chrome_bookmark_parser.dart';
import '../services/chrome_local_reader.dart';
import '../services/file_transfer_service.dart';
import '../services/macos_access_service.dart';
import '../services/youtube_import_service.dart';
import 'macos_chrome_access_card.dart';

class ImportDialog extends StatefulWidget {
  const ImportDialog({
    super.key,
    required this.section,
    this.autoPickFolder = false,
    this.chromeReader = const ChromeLocalReader(),
    this.macOSAccessService = const MacOSAccessService(),
    this.fileService = const FileTransferService(),
  });

  final BookmarkSection section;
  final bool autoPickFolder;
  final ChromeLocalReader chromeReader;
  final MacOSAccessService macOSAccessService;
  final FileTransferService fileService;

  static Future<void> show(
    BuildContext context, {
    required BookmarkSection section,
    bool autoPickFolder = false,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) =>
          ImportDialog(section: section, autoPickFolder: autoPickFolder),
    );
  }

  @override
  State<ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends State<ImportDialog> {
  final _chromeParser = const ChromeBookmarkParser();
  final _ytImport = const YouTubeImportService();

  final _urlsController = TextEditingController();

  List<ChromeProfileFile> _profiles = const <ChromeProfileFile>[];
  bool _loadingProfiles = true;
  bool _accessDenied = false;
  String? _accessDiagnostic;
  bool _busy = false;
  String? _statusMessage;
  String? _targetCollectionId;

  bool get _supportsFolderPicker =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux);

  @override
  void initState() {
    super.initState();
    if (widget.section == BookmarkSection.chrome) {
      _scanProfiles();
      if (widget.autoPickFolder && _supportsFolderPicker) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _chooseChromeFolderOrFile();
          }
        });
      }
    } else {
      _loadingProfiles = false;
      final provider = context.read<BookmarkProvider>();
      final cols = provider.collectionsFor(BookmarkSection.youtube);
      _targetCollectionId =
          provider.selectedCollectionId(BookmarkSection.youtube) ??
          (cols.isNotEmpty ? cols.first.id : null);
    }
  }

  @override
  void dispose() {
    _urlsController.dispose();
    super.dispose();
  }

  Future<void> _scanProfiles() async {
    setState(() => _loadingProfiles = true);
    try {
      final result = await widget.chromeReader
          .discoverLocalChromeProfilesDetailed();
      if (!mounted) return;
      setState(() {
        _profiles = result.profiles;
        _accessDenied = result.accessDenied;
        _accessDiagnostic = result.diagnosticMessage;
      });
    } finally {
      if (mounted) {
        setState(() => _loadingProfiles = false);
      }
    }
  }

  Future<void> _chooseChromeFolderOrFile() async {
    final l10n = S.of(context);
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    try {
      final initialDir = widget.chromeReader.defaultChromeUserDataDirectory();
      String? selectedPath;
      if (MacOSAccessService.isMacOS) {
        final picked = await widget.macOSAccessService.pickChromeFolderOrFile(
          initialDirectory: initialDir,
          title: l10n.chooseChromeFolderAction,
          message: l10n.chromeMacPermissionHint,
        );
        selectedPath = picked?.path;
      } else {
        selectedPath = await widget.fileService.pickDirectory(
          dialogTitle: l10n.chooseChromeFolderAction,
          initialDirectory: initialDir,
        );
      }
      if (!mounted || selectedPath == null || selectedPath.isEmpty) return;

      final result = await widget.chromeReader.discoverProfilesInPath(
        selectedPath,
      );
      if (!mounted) return;
      if (result.accessDenied) {
        setState(() {
          _accessDenied = true;
          _accessDiagnostic = result.diagnosticMessage;
          _statusMessage = result.diagnosticMessage ?? l10n.chromeAccessDeniedShort;
        });
        return;
      }
      if (result.profiles.isEmpty) {
        setState(() => _statusMessage = l10n.noProfilesInSelectedFolder);
        return;
      }
      if (result.profiles.length == 1) {
        await _importLocalProfile(result.profiles.first);
        return;
      }
      setState(() {
        _profiles = result.profiles;
        _accessDenied = false;
        _accessDiagnostic = null;
        _statusMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMessage = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importLocalProfile(ChromeProfileFile profile) async {
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    try {
      final provider = context.read<BookmarkProvider>();
      final session = context.read<UserSessionProvider>();
      final counts = await provider.importChromeProfileFile(profile);
      await session.enableChromeSection(
        profilePath: profile.path,
        profileLabel: profile.label,
      );
      if (!mounted) return;
      setState(() {
        _accessDenied = false;
        _accessDiagnostic = null;
        _statusMessage = S
            .of(context)
            .importedSuccess(counts.collections, counts.items);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMessage = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importChromeJsonFile() async {
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    try {
      final picked = await widget.fileService.pickTextFile(
        initialDirectory: widget.chromeReader.defaultChromeUserDataDirectory(),
      );
      if (!mounted || picked == null) return;
      final parsed = _chromeParser.parseChromeJson(picked.content);
      final provider = context.read<BookmarkProvider>();
      final session = context.read<UserSessionProvider>();
      provider.mergeImported(
        section: BookmarkSection.chrome,
        collections: parsed.collections,
        items: parsed.items,
      );
      await session.enableChromeSection(
        profilePath: picked.path,
        profileLabel: picked.name,
      );
      if (!mounted) return;
      setState(
        () => _statusMessage = S
            .of(context)
            .importedSuccess(parsed.collections.length, parsed.items.length),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMessage = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importNetscapeHtml() async {
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    try {
      final picked = await widget.fileService.pickTextFile(
        allowedExtensions: const <String>['html', 'htm'],
      );
      if (!mounted || picked == null) return;
      final parsed = _chromeParser.parseNetscapeHtml(picked.content);
      final provider = context.read<BookmarkProvider>();
      final session = context.read<UserSessionProvider>();
      provider.mergeImported(
        section: BookmarkSection.chrome,
        collections: parsed.collections,
        items: parsed.items,
      );
      await session.enableChromeSection(profileLabel: picked.name);
      if (!mounted) return;
      setState(
        () => _statusMessage = S
            .of(context)
            .importedSuccess(parsed.collections.length, parsed.items.length),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMessage = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportNetscapeHtml() async {
    final provider = context.read<BookmarkProvider>();
    final cols = provider.collectionsFor(BookmarkSection.chrome);
    final items = provider.allItemsForSection(BookmarkSection.chrome);
    final html = _chromeParser.exportNetscapeHtml(cols, items);
    final ok = await widget.fileService.saveTextFile(
      fileName: 'bookmarks.html',
      content: html,
      mimeType: 'text/html',
    );
    if (!mounted || !ok) return;
    setState(() => _statusMessage = S.of(context).exportedSuccess);
  }

  Future<void> _exportChromeJson() async {
    final provider = context.read<BookmarkProvider>();
    final cols = provider.collectionsFor(BookmarkSection.chrome);
    final items = provider.allItemsForSection(BookmarkSection.chrome);
    final json = _chromeParser.serializeChromeJson(
      collections: cols,
      items: items,
    );
    final ok = await widget.fileService.saveTextFile(
      fileName: 'Bookmarks.json',
      content: json,
      mimeType: 'application/json',
    );
    if (!mounted || !ok) return;
    setState(() => _statusMessage = S.of(context).exportedSuccess);
  }

  Future<void> _importTakeoutCsv() async {
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    try {
      final picked = await widget.fileService.pickTextFile(
        allowedExtensions: const <String>['csv'],
      );
      if (!mounted || picked == null) return;
      final title = picked.name.replaceAll(
        RegExp(r'\.csv$', caseSensitive: false),
        '',
      );
      final parsed = _ytImport.parseTakeoutCsvMulti(
        picked.content,
        fallbackPlaylistTitle: title,
      );
      context.read<BookmarkProvider>().mergeImported(
        section: BookmarkSection.youtube,
        collections: parsed.collections,
        items: parsed.items,
      );
      if (!mounted) return;
      setState(
        () => _statusMessage = S
            .of(context)
            .importedSuccess(parsed.collections.length, parsed.items.length),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMessage = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importYouTubeJson() async {
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    try {
      final picked = await widget.fileService.pickTextFile(
        allowedExtensions: const <String>['json'],
      );
      if (!mounted || picked == null) return;
      final parsed = _ytImport.parseYouTubeJson(picked.content);
      context.read<BookmarkProvider>().mergeImported(
        section: BookmarkSection.youtube,
        collections: parsed.collections,
        items: parsed.items,
      );
      if (!mounted) return;
      setState(
        () => _statusMessage = S
            .of(context)
            .importedSuccess(parsed.collections.length, parsed.items.length),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMessage = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportYouTubeJson() async {
    final provider = context.read<BookmarkProvider>();
    final cols = provider.collectionsFor(BookmarkSection.youtube);
    final items = provider.allItemsForSection(BookmarkSection.youtube);
    final content = _ytImport.exportYouTubeJson(
      collections: cols,
      items: items,
    );
    final ok = await widget.fileService.saveTextFile(
      fileName: 'youtube_bookmarks.json',
      content: content,
      mimeType: 'application/json',
    );
    if (!mounted || !ok) return;
    setState(() => _statusMessage = S.of(context).exportedSuccess);
  }

  Future<void> _exportYouTubeCsv() async {
    final provider = context.read<BookmarkProvider>();
    final cols = provider.collectionsFor(BookmarkSection.youtube);
    final items = provider.allItemsForSection(BookmarkSection.youtube);
    final content = _ytImport.exportTakeoutCsv(collections: cols, items: items);
    final ok = await widget.fileService.saveTextFile(
      fileName: 'youtube_playlists.csv',
      content: content,
      mimeType: 'text/csv',
    );
    if (!mounted || !ok) return;
    setState(() => _statusMessage = S.of(context).exportedSuccess);
  }

  void _importYouTubeUrls(String? targetId) {
    final raw = _urlsController.text.trim();
    if (raw.isEmpty) return;

    final provider = context.read<BookmarkProvider>();
    var createdCols = 0;
    if (targetId == null) {
      final created = provider.createCollection(
        section: BookmarkSection.youtube,
        title: 'Imported Videos',
      );
      targetId = created.id;
      createdCols = 1;
    }

    final parsedItems = _ytImport.parseUrlLines(raw, collectionId: targetId);
    if (parsedItems.isEmpty) return;

    provider.mergeImported(
      section: BookmarkSection.youtube,
      collections: const [],
      items: parsedItems,
    );
    _urlsController.clear();
    setState(
      () => _statusMessage = S
          .of(context)
          .importedSuccess(createdCols, parsedItems.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final isChrome = widget.section == BookmarkSection.chrome;
    final provider = context.watch<BookmarkProvider>();
    final ytCollections = provider.collectionsFor(BookmarkSection.youtube);

    final targetId = ytCollections.any((c) => c.id == _targetCollectionId)
        ? _targetCollectionId
        : ytCollections.firstOrNull?.id;

    return AlertDialog(
      title: Text(isChrome ? l10n.importChromeTitle : l10n.importYouTubeTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 520),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (isChrome) ...<Widget>[
                Text(
                  l10n.importChromeLocalHint,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                if (_loadingProfiles)
                  const Center(child: CircularProgressIndicator())
                else if (_profiles.isEmpty &&
                    _accessDenied &&
                    MacOSAccessService.isMacOS) ...<Widget>[
                  MacOSChromeAccessCard(
                    accessService: widget.macOSAccessService,
                    onChooseFolder: _busy ? null : _chooseChromeFolderOrFile,
                    onRescan: _busy ? null : _scanProfiles,
                    compact: true,
                    busy: _busy,
                  ),
                  if (_accessDiagnostic != null &&
                      _accessDiagnostic!.trim().isNotEmpty) ...<Widget>[
                    const SizedBox(height: 8),
                    SelectableText(
                      _accessDiagnostic!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ] else if (_profiles.isEmpty)
                  Text(
                    l10n.noLocalChromeProfiles,
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else
                  ..._profiles.map(
                    (profile) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Material(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest
                            .withValues(alpha: 0.45),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ListTile(
                          dense: true,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          leading: const Icon(Icons.account_circle_outlined),
                          title: Text(profile.label),
                          subtitle: Text(
                            profile.path,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: const Icon(Icons.download_outlined),
                          onTap: _busy
                              ? null
                              : () => _importLocalProfile(profile),
                        ),
                      ),
                    ),
                  ),
                const Divider(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    if (_supportsFolderPicker)
                      FilledButton.tonalIcon(
                        onPressed: _busy ? null : _chooseChromeFolderOrFile,
                        icon: const Icon(Icons.folder_open),
                        label: Text(l10n.chooseChromeFolderAction),
                      ),
                    FilledButton.tonalIcon(
                      onPressed: _busy ? null : _importChromeJsonFile,
                      icon: const Icon(Icons.data_object),
                      label: Text(l10n.importChromeJsonFile),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: _busy ? null : _importNetscapeHtml,
                      icon: const Icon(Icons.code),
                      label: Text(l10n.importNetscapeHtmlFile),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _exportNetscapeHtml,
                      icon: const Icon(Icons.upload_file),
                      label: Text(l10n.exportNetscapeHtmlFile),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _exportChromeJson,
                      icon: const Icon(Icons.save_alt),
                      label: Text(l10n.exportChromeJsonFile),
                    ),
                  ],
                ),
              ] else ...<Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    FilledButton.tonalIcon(
                      onPressed: _busy ? null : _importYouTubeJson,
                      icon: const Icon(Icons.data_object),
                      label: Text(l10n.importYouTubeJson),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: _busy ? null : _importTakeoutCsv,
                      icon: const Icon(Icons.table_chart_outlined),
                      label: Text(l10n.importTakeoutCsv),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _exportYouTubeJson,
                      icon: const Icon(Icons.save_alt),
                      label: Text(l10n.exportYouTubeJson),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _exportYouTubeCsv,
                      icon: const Icon(Icons.upload_file),
                      label: Text(l10n.exportYouTubeCsv),
                    ),
                  ],
                ),
                const Divider(height: 24),
                if (ytCollections.isNotEmpty) ...<Widget>[
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: targetId,
                    decoration: InputDecoration(
                      labelText: l10n.targetCollectionLabel,
                    ),
                    items: ytCollections
                        .map(
                          (c) => DropdownMenuItem<String>(
                            value: c.id,
                            child: Text(c.title),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _targetCollectionId = value),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _urlsController,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: l10n.pasteUrlsLabel,
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: _busy
                        ? null
                        : () => _importYouTubeUrls(targetId),
                    icon: const Icon(Icons.playlist_add),
                    label: Text(l10n.importUrlsAction),
                  ),
                ),
              ],
              if (_statusMessage != null) ...<Widget>[
                const SizedBox(height: 12),
                Text(
                  _statusMessage!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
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
      ],
    );
  }
}
