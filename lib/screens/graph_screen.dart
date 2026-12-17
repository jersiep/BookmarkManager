import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../generated/l10n.dart';
import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import '../models/graph_models.dart';
import '../providers/bookmark_provider.dart';
import '../providers/user_session_provider.dart';
import '../services/workspace_graph_service.dart';
import '../utils/url_utils.dart';
import '../widgets/graph_canvas_2d.dart';
import '../widgets/graph_canvas_3d.dart';
import '../widgets/graph_style_helper.dart';
import '../widgets/section_brand_icon.dart';

class GraphScreen extends StatefulWidget {
  const GraphScreen({super.key});

  @override
  State<GraphScreen> createState() => _GraphScreenState();
}

class _GraphScreenState extends State<GraphScreen> {
  final WorkspaceGraphService _graphService = const WorkspaceGraphService();
  final TextEditingController _searchController = TextEditingController();

  GraphViewMode _mode = GraphViewMode.graph2d;
  GraphFilterOptions _options = const GraphFilterOptions(showItems: false);
  bool _autoRotate3d = false;
  String? _memoQuery;
  String? _memoRootLabel;
  String _searchQuery = '';
  String? _selectedNodeId;
  String? _expandedCollectionId;

  int _resetTick = 0;
  int _reheatTick = 0;
  int _zoomInTick = 0;
  int _zoomOutTick = 0;

  List<BookmarkCollection>? _memoCollections;
  List<BookmarkItem>? _memoItems;
  bool? _memoYtEnabled;
  bool? _memoChromeEnabled;
  GraphFilterOptions? _memoOptions;
  String? _memoExpandedCollectionId;
  WorkspaceGraph _cachedGraph = WorkspaceGraph.empty;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  WorkspaceGraph _resolveGraph({
    required String rootLabel,
    required List<BookmarkCollection> collections,
    required List<BookmarkItem> items,
    required bool youtubeEnabled,
    required bool chromeEnabled,
  }) {
    final canReuse =
        _memoQuery == _searchQuery &&
        _memoRootLabel == rootLabel &&
        identical(_memoCollections, collections) &&
        identical(_memoItems, items) &&
        _memoYtEnabled == youtubeEnabled &&
        _memoChromeEnabled == chromeEnabled &&
        _memoExpandedCollectionId == _expandedCollectionId &&
        _memoOptions?.sectionFilter == _options.sectionFilter &&
        _memoOptions?.showItems == _options.showItems &&
        _memoOptions?.showRelations == _options.showRelations &&
        _memoOptions?.maxNodes == _options.maxNodes;

    if (canReuse) {
      return _cachedGraph;
    }

    _memoQuery = _searchQuery;
    _memoRootLabel = rootLabel;
    _memoCollections = collections;
    _memoItems = items;
    _memoYtEnabled = youtubeEnabled;
    _memoChromeEnabled = chromeEnabled;
    _memoOptions = _options;
    _memoExpandedCollectionId = _expandedCollectionId;
    _cachedGraph = _graphService.buildGraph(
      rootLabel: rootLabel,
      searchQuery: _searchQuery,
      collections: collections,
      items: items,
      youtubeEnabled: youtubeEnabled,
      chromeEnabled: chromeEnabled,
      options: _options,
      expandedCollectionId: _expandedCollectionId,
    );

    if (_selectedNodeId != null &&
        !_cachedGraph.nodeById.containsKey(_selectedNodeId)) {
      _selectedNodeId = null;
    }

    return _cachedGraph;
  }

  void _handleNodeSelected(String? nodeId, WorkspaceGraph currentGraph) {
    setState(() {
      if (nodeId == null) {
        _selectedNodeId = null;
        _expandedCollectionId = null;
        return;
      }
      _selectedNodeId = nodeId;
      final node = currentGraph.nodeById[nodeId];
      if (node != null &&
          (node.kind == GraphNodeKind.collection ||
              node.kind == GraphNodeKind.item)) {
        _expandedCollectionId = node.collectionId;
      } else {
        _expandedCollectionId = null;
      }
    });
  }

  void _openSettingsBottomSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: SingleChildScrollView(
              child: _GraphSettingsContent(
                mode: _mode,
                options: _options,
                autoRotate3d: _autoRotate3d,
                onOptionsChanged: (next) {
                  setState(() => _options = next);
                  setSheetState(() {});
                },
                onAutoRotateChanged: (value) {
                  setState(() => _autoRotate3d = value);
                  setSheetState(() {});
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openSelectedInList(BuildContext context, GraphNode node) async {
    final section = node.section;
    if (section == null) return;
    context.read<BookmarkProvider>().focusFromGraph(
      section: section,
      collectionId: node.kind == GraphNodeKind.section
          ? null
          : node.collectionId,
      itemId: node.kind == GraphNodeKind.item ? node.itemId : null,
    );
    if (!context.mounted) return;
    context.go(section == BookmarkSection.youtube ? '/youtube' : '/chrome');
  }

  Future<void> _openNodeUrl(String url) async {
    final uri = Uri.tryParse(UrlUtils.normalizeUrl(url));
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final session = context.watch<UserSessionProvider>();
    final bookmarks = context.watch<BookmarkProvider>();
    final user = session.user;

    final ytEnabled = user?.youtubeEnabled ?? false;
    final chromeEnabled = user?.chromeEnabled ?? false;

    if ((_options.sectionFilter == GraphSectionFilter.youtube && !ytEnabled) ||
        (_options.sectionFilter == GraphSectionFilter.chrome &&
            !chromeEnabled)) {
      _options = _options.copyWith(sectionFilter: GraphSectionFilter.all);
    }
    final graph = _resolveGraph(
      rootLabel: l10n.graphLegendRoot,
      collections: bookmarks.workingCollections,
      items: bookmarks.workingItems,
      youtubeEnabled: ytEnabled,
      chromeEnabled: chromeEnabled,
    );

    final selectedNode = _selectedNodeId != null
        ? graph.nodeById[_selectedNodeId!]
        : null;
    final matchCount = _searchQuery.trim().isEmpty
        ? 0
        : graph.nodes
              .where((n) => GraphStyleHelper.matchesSearch(n, _searchQuery))
              .length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isCompactAppBar = width < 540;
        final filter = _options.sectionFilter;
        final compact = width < 600;
        final stats = graph.isTruncated
            ? l10n.graphTruncatedHint(
                graph.nodes.length,
                graph.totalAvailableNodes,
              )
            : _searchQuery.isNotEmpty
            ? l10n.graphMatchesCount(matchCount)
            : l10n.graphStatsSummary(graph.nodes.length, graph.edges.length);

        return Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: AppBar(
            title: Text(
              user?.isDemo == true && !isCompactAppBar
                  ? '${l10n.navGraph} · ${l10n.demoBadge}'
                  : l10n.navGraph,
              overflow: TextOverflow.ellipsis,
            ),
            actions: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: SegmentedButton<GraphViewMode>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  segments: <ButtonSegment<GraphViewMode>>[
                    ButtonSegment<GraphViewMode>(
                      value: GraphViewMode.graph2d,
                      icon: const Icon(Icons.account_tree_outlined, size: 17),
                      label: Text(
                        isCompactAppBar
                            ? l10n.graphMode2dShort
                            : l10n.graphMode2d,
                      ),
                    ),
                    ButtonSegment<GraphViewMode>(
                      value: GraphViewMode.graph3d,
                      icon: const Icon(Icons.view_in_ar_outlined, size: 17),
                      label: Text(
                        isCompactAppBar
                            ? l10n.graphMode3dShort
                            : l10n.graphMode3d,
                      ),
                    ),
                  ],
                  selected: <GraphViewMode>{_mode},
                  onSelectionChanged: (selection) {
                    if (selection.isEmpty) return;
                    setState(() => _mode = selection.first);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton(
                  tooltip: l10n.graphSettingsTitle,
                  icon: const Icon(Icons.tune_outlined),
                  onPressed: () => _openSettingsBottomSheet(context),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Row(
                  children: [
                    if (ytEnabled && chromeEnabled)
                      PopupMenuButton<GraphSectionFilter>(
                        initialValue: filter,
                        onSelected: (value) => setState(() {
                          _options = _options.copyWith(sectionFilter: value);
                          _selectedNodeId = null;
                          _expandedCollectionId = null;
                        }),
                        itemBuilder: (_) => [
                          for (final value in GraphSectionFilter.values)
                            PopupMenuItem(
                              value: value,
                              child: _SectionLabel(value),
                            ),
                        ],
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 4,
                          ),
                          child: Row(
                            children: [
                              _SectionLabel(filter),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: TextField(
                          controller: _searchController,
                          onChanged: _search,
                          onTapOutside: (_) => FocusScope.of(context).unfocus(),
                          style: theme.textTheme.bodyMedium,
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: l10n.graphSearchHint,
                            prefixIcon: const Icon(Icons.search, size: 20),
                            suffixIcon: _searchController.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: l10n.clearSearch,
                                    icon: const Icon(Icons.close, size: 18),
                                    onPressed: () {
                                      _searchController.clear();
                                      _search('');
                                    },
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: graph.nodes.isEmpty
                    ? Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            _searchQuery.isEmpty
                                ? l10n.graphEmptySubtitle
                                : l10n.graphMatchesCount(0),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : _mode == GraphViewMode.graph2d
                    ? GraphCanvas2D(
                        key: const ValueKey('graph_canvas_2d'),
                        graph: graph,
                        showLabels: _options.showLabels,
                        searchQuery: _searchQuery,
                        selectedNodeId: _selectedNodeId,
                        onNodeSelected: (id) => _handleNodeSelected(id, graph),
                        resetTick: _resetTick,
                        zoomInTick: _zoomInTick,
                        zoomOutTick: _zoomOutTick,
                      )
                    : GraphCanvas3D(
                        key: const ValueKey('graph_canvas_3d'),
                        graph: graph,
                        showLabels: _options.showLabels,
                        autoRotate: _autoRotate3d,
                        searchQuery: _searchQuery,
                        selectedNodeId: _selectedNodeId,
                        onNodeSelected: (id) => _handleNodeSelected(id, graph),
                        resetTick: _resetTick,
                        reheatTick: _reheatTick,
                        zoomInTick: _zoomInTick,
                        zoomOutTick: _zoomOutTick,
                      ),
              ),
              if (graph.nodes.isNotEmpty && constraints.maxHeight > 210) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      if (selectedNode == null) ...[
                        Expanded(
                          child: Text(
                            stats,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ] else ...[
                        Expanded(
                          child: Tooltip(
                            message: selectedNode.label,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  selectedNode.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall,
                                ),
                                Text(
                                  selectedNode.kind == GraphNodeKind.item &&
                                          selectedNode.subtitle.isNotEmpty
                                      ? selectedNode.subtitle
                                      : l10n.graphConnectionsCount(
                                          graph
                                                  .neighborsById[selectedNode
                                                      .id]
                                                  ?.length ??
                                              0,
                                        ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (selectedNode.section != null)
                          if (compact)
                            IconButton(
                              tooltip: l10n.graphOpenInSection,
                              icon: const Icon(Icons.list_alt),
                              onPressed: () =>
                                  _openSelectedInList(context, selectedNode),
                            )
                          else
                            TextButton.icon(
                              icon: const Icon(Icons.list_alt),
                              label: Text(l10n.graphOpenInSection),
                              onPressed: () =>
                                  _openSelectedInList(context, selectedNode),
                            ),
                        if (selectedNode.url != null &&
                            UrlUtils.isValidHttpUrl(selectedNode.url!))
                          IconButton(
                            tooltip: l10n.graphOpenLink,
                            icon: const Icon(Icons.open_in_new),
                            onPressed: () => _openNodeUrl(selectedNode.url!),
                          ),
                        IconButton(
                          tooltip: MaterialLocalizations.of(context)
                              .closeButtonTooltip,
                          icon: const Icon(Icons.close),
                          onPressed: () => _handleNodeSelected(null, graph),
                        ),
                      ],
                      if (!compact || selectedNode == null) ...[
                        if (_mode == GraphViewMode.graph3d)
                          IconButton(
                            tooltip: l10n.graphRelayout,
                            icon: const Icon(Icons.refresh),
                            onPressed: () => setState(() => _reheatTick++),
                          ),
                        IconButton(
                          tooltip: l10n.graphZoomOut,
                          icon: const Icon(Icons.remove),
                          onPressed: () => setState(() => _zoomOutTick++),
                        ),
                        IconButton(
                          tooltip: l10n.graphZoomIn,
                          icon: const Icon(Icons.add),
                          onPressed: () => setState(() => _zoomInTick++),
                        ),
                        IconButton(
                          tooltip: l10n.graphResetView,
                          icon: const Icon(Icons.center_focus_strong),
                          onPressed: () => setState(() => _resetTick++),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _search(String value) {
    setState(() {
      _searchQuery = value.trim().toLowerCase();
      _selectedNodeId = null;
      _expandedCollectionId = null;
    });
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.filter);
  final GraphSectionFilter filter;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    if (filter == GraphSectionFilter.all) return Text(l10n.graphFilterAll);
    final youtube = filter == GraphSectionFilter.youtube;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionBrandIcon(
          section: youtube ? BookmarkSection.youtube : BookmarkSection.chrome,
          size: 18,
        ),
        const SizedBox(width: 6),
        Text(youtube ? l10n.navYouTube : l10n.navChrome),
      ],
    );
  }
}

class _GraphSettingsContent extends StatelessWidget {
  const _GraphSettingsContent({
    required this.mode,
    required this.options,
    required this.autoRotate3d,
    required this.onOptionsChanged,
    required this.onAutoRotateChanged,
  });

  final GraphViewMode mode;
  final GraphFilterOptions options;
  final bool autoRotate3d;
  final ValueChanged<GraphFilterOptions> onOptionsChanged;
  final ValueChanged<bool> onAutoRotateChanged;

  static const List<int> _limits = <int>[150, 350, 700, 1200];

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.graphSettingsTitle,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(l10n.graphShowItems),
          value: options.showItems,
          onChanged: (v) => onOptionsChanged(options.copyWith(showItems: v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(l10n.graphShowRelations),
          value: options.showRelations,
          onChanged: (v) =>
              onOptionsChanged(options.copyWith(showRelations: v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(l10n.graphShowLabels),
          value: options.showLabels,
          onChanged: (v) => onOptionsChanged(options.copyWith(showLabels: v)),
        ),
        if (mode == GraphViewMode.graph3d)
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(l10n.graphAutoRotate3d),
            value: autoRotate3d,
            onChanged: onAutoRotateChanged,
          ),
        const SizedBox(height: 8),
        Text(
          l10n.graphNodeLimit,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _limits
              .map(
                (limit) => ChoiceChip(
                  label: Text('$limit'),
                  selected: options.maxNodes == limit,
                  onSelected: (_) =>
                      onOptionsChanged(options.copyWith(maxNodes: limit)),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
