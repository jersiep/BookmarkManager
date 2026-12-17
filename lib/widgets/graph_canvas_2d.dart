import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart' show SemanticsProperties;
import 'package:material_ui/material_ui.dart';

import '../models/graph_models.dart';
import '../services/workspace_graph_service.dart';
import 'graph_style_helper.dart';

class GraphCanvas2D extends StatefulWidget {
  const GraphCanvas2D({
    super.key,
    required this.graph,
    required this.showLabels,
    required this.searchQuery,
    required this.selectedNodeId,
    required this.onNodeSelected,
    required this.resetTick,
    required this.zoomInTick,
    required this.zoomOutTick,
  });

  final WorkspaceGraph graph;
  final bool showLabels;
  final String searchQuery;
  final String? selectedNodeId;
  final ValueChanged<String?> onNodeSelected;
  final int resetTick;
  final int zoomInTick;
  final int zoomOutTick;

  @override
  State<GraphCanvas2D> createState() => _GraphCanvas2DState();
}

class _GraphCanvas2DState extends State<GraphCanvas2D>
    with SingleTickerProviderStateMixin {
  late BlockDiagramLayout _layout;
  late final AnimationController _cameraController;

  Offset _pan = Offset.zero;
  double _zoom = 1.0;
  double _startZoom = 1.0;

  Offset _animStartPan = Offset.zero;
  Offset _animTargetPan = Offset.zero;
  double _animStartZoom = 1.0;
  double _animTargetZoom = 1.0;

  Size _viewportSize = Size.zero;
  bool _outline = false;
  bool _isPanning = false;
  String? _hoveredNodeId;

  @override
  void initState() {
    super.initState();
    _cameraController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    )..addListener(_onCameraTick);
  }

  @override
  void dispose() {
    _cameraController.removeListener(_onCameraTick);
    _cameraController.dispose();
    super.dispose();
  }

  void _onCameraTick() {
    if (!mounted) return;
    final t = Curves.easeInOutCubic.transform(_cameraController.value);
    setState(() {
      _pan = Offset.lerp(_animStartPan, _animTargetPan, t) ?? _animTargetPan;
      _zoom = lerpDouble(_animStartZoom, _animTargetZoom, t) ?? _animTargetZoom;
    });
  }

  void _animateCameraTo({required Offset pan, required double zoom}) {
    _animStartPan = _pan;
    _animStartZoom = _zoom;
    _animTargetPan = pan;
    _animTargetZoom = zoom;
    _cameraController.forward(from: 0.0);
  }

  ({Offset pan, double zoom}) _computeFitCamera(Size size) {
    final bounds = _layout.bounds;
    if (_layout.blocks.isEmpty || bounds.isEmpty) {
      return (pan: Offset(size.width * 0.5, size.height * 0.5), zoom: 1.0);
    }

    final fit = math.min(
      (size.width - 32) / bounds.width,
      (size.height - 32) / bounds.height,
    );
    final zoom = _outline ? 1.0 : fit.clamp(0.85, 1.15);
    final origin = Offset(
      (size.width - bounds.width * zoom) / 2,
      math.max(12, (size.height - bounds.height * zoom) / 2),
    );
    return (pan: origin - bounds.topLeft * zoom, zoom: zoom);
  }

  void _layoutGraph(Size size) {
    _layout = computeBlockDiagramLayout(widget.graph);
    _outline =
        _layout.bounds.width * 0.85 > size.width - 32 ||
        _layout.bounds.height > size.height * 1.8;
    if (!_outline) return;

    // Depth-first order keeps each branch together in a narrow window.
    final blocks = <BlockNodeLayout>[];
    var right = 0.0;
    for (final block in _layout.blocks) {
      final x = math.min(
        block.node.depth * 20.0,
        math.max(0.0, size.width - 192),
      );
      final rect = Rect.fromLTWH(
        x,
        blocks.length * 48.0,
        math.max(160, math.min(400, size.width - 32 - x)),
        46,
      );
      blocks.add(BlockNodeLayout(node: block.node, rect: rect));
      right = math.max(right, rect.right);
    }
    _layout = BlockDiagramLayout(
      blocks: blocks,
      byId: {for (final b in blocks) b.node.id: b},
      bounds: Rect.fromLTWH(0, 0, right, blocks.length * 48.0),
    );
  }

  ({Offset pan, double zoom}) _camera(Size size) {
    final block = _layout.byId[widget.selectedNodeId];
    final fit = _computeFitCamera(size);
    if (block == null) return fit;
    var focus = block.rect;
    for (final edge in widget.graph.edges) {
      if (!edge.isHierarchy || edge.sourceId != block.node.id) continue;
      final child = _layout.byId[edge.targetId];
      if (child != null) focus = focus.expandToInclude(child.rect);
    }
    if (_outline) {
      final dy = (size.height - focus.height) * 0.5 - focus.top;
      final minY = math.min(12.0, size.height - _layout.bounds.height - 12);
      return (
        pan: Offset(
          fit.pan.dx,
          focus.height < size.height
              ? dy.clamp(minY, math.max(12, fit.pan.dy))
              : 12 - focus.top,
        ),
        zoom: 1.0,
      );
    }
    final parent = _layout.byId[block.node.parentId];
    if (parent != null) {
      final withParent = focus.expandToInclude(parent.rect);
      if (withParent.width <= size.width - 32 &&
          withParent.height <= size.height - 32) {
        focus = withParent;
      }
    }
    final zoom = math
        .min((size.width - 32) / focus.width, (size.height - 32) / focus.height)
        .clamp(0.85, 1.28);
    final y = focus.height * zoom > size.height - 32
        ? 16 - focus.top * zoom
        : size.height / 2 - focus.center.dy * zoom;
    final x = size.width / 2 - focus.center.dx * zoom;
    final bottom = size.height - 16 - _layout.bounds.bottom * zoom;
    return (
      pan: Offset(x, bottom >= 16 ? y.clamp(16.0, bottom) : y),
      zoom: zoom,
    );
  }

  @override
  void didUpdateWidget(covariant GraphCanvas2D oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_viewportSize.isEmpty) return;
    final graphChanged = !identical(widget.graph, oldWidget.graph);
    if (graphChanged) {
      _layoutGraph(_viewportSize);
      _hoveredNodeId = null;
    }
    if (widget.resetTick != oldWidget.resetTick ||
        graphChanged ||
        widget.selectedNodeId != oldWidget.selectedNodeId) {
      final target = widget.resetTick != oldWidget.resetTick
          ? _computeFitCamera(_viewportSize)
          : _camera(_viewportSize);
      _animateCameraTo(pan: target.pan, zoom: target.zoom);
    }
    if (widget.zoomInTick != oldWidget.zoomInTick ||
        widget.zoomOutTick != oldWidget.zoomOutTick) {
      _zoomAt(
        _viewportSize.center(Offset.zero),
        widget.zoomInTick != oldWidget.zoomInTick ? 1.25 : 0.8,
      );
    }
  }

  void _zoomAt(Offset focalPoint, double factor) {
    _cameraController.stop();
    final nextZoom = (_zoom * factor).clamp(0.12, 3.2);
    final actualFactor = nextZoom / _zoom;
    setState(() {
      _pan = focalPoint - (focalPoint - _pan) * actualFactor;
      _zoom = nextZoom;
    });
  }

  BlockNodeLayout? _hitTest(Offset localPos) {
    final worldPos = (localPos - _pan) / _zoom;
    for (var i = _layout.blocks.length - 1; i >= 0; i--) {
      final block = _layout.blocks[i];
      if (block.rect.inflate(4.0 / _zoom).contains(worldPos)) {
        return block;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        if (size.isEmpty) return const SizedBox.shrink();
        if (size != _viewportSize) {
          _viewportSize = size;
          _cameraController.stop();
          _layoutGraph(size);
          final target = _camera(size);
          _zoom = target.zoom;
          _pan = target.pan;
        }

        return Listener(
          onPointerSignal: (event) {
            if (event is PointerScrollEvent) {
              if (_outline && _layout.bounds.height * _zoom > size.height) {
                _cameraController.stop();
                setState(() {
                  final top = size.height - _layout.bounds.height * _zoom - 12;
                  _pan = Offset(
                    _pan.dx,
                    (_pan.dy - event.scrollDelta.dy).clamp(top, 12.0),
                  );
                });
                return;
              }
              final factor = event.scrollDelta.dy > 0 ? 0.88 : 1.14;
              _zoomAt(event.localPosition, factor);
            }
          },
          child: MouseRegion(
            cursor: _isPanning
                ? SystemMouseCursors.grabbing
                : (_hoveredNodeId != null
                      ? SystemMouseCursors.click
                      : SystemMouseCursors.grab),
            onHover: (event) {
              final hit = _hitTest(event.localPosition);
              if (hit?.node.id != _hoveredNodeId) {
                setState(() => _hoveredNodeId = hit?.node.id);
              }
            },
            onExit: (_) {
              if (_hoveredNodeId != null) {
                setState(() => _hoveredNodeId = null);
              }
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) {
                final hit = _hitTest(details.localPosition);
                if (hit == null || hit.node.id == widget.selectedNodeId) {
                  widget.onNodeSelected(null);
                } else {
                  widget.onNodeSelected(hit.node.id);
                }
              },
              onScaleStart: (_) {
                _cameraController.stop();
                _isPanning = true;
                _startZoom = _zoom;
              },
              onScaleUpdate: (details) {
                if ((details.scale - 1.0).abs() > 0.005) {
                  final targetZoom = (_startZoom * details.scale).clamp(
                    0.12,
                    3.2,
                  );
                  final factor = targetZoom / _zoom;
                  setState(() {
                    _pan =
                        details.localFocalPoint -
                        (details.localFocalPoint - _pan) * factor +
                        details.focalPointDelta;
                    _zoom = targetZoom;
                  });
                } else {
                  setState(() {
                    _pan += details.focalPointDelta;
                  });
                }
              },
              onScaleEnd: (_) {
                if (_isPanning) {
                  setState(() => _isPanning = false);
                }
              },
              child: ClipRect(
                child: CustomPaint(
                  size: size,
                  painter: _BlockDiagram2DPainter(
                    graph: widget.graph,
                    layout: _layout,
                    pan: _pan,
                    zoom: _zoom,
                    showLabels: widget.showLabels,
                    searchQuery: widget.searchQuery,
                    selectedNodeId: widget.selectedNodeId,
                    hoveredNodeId: _hoveredNodeId,
                    colorScheme: theme.colorScheme,
                    brightness: theme.brightness,
                    outline: _outline,
                    onNodeSelected: widget.onNodeSelected,
                    textStyle: theme.textTheme.bodyMedium!,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BlockDiagram2DPainter extends CustomPainter {
  const _BlockDiagram2DPainter({
    required this.graph,
    required this.layout,
    required this.pan,
    required this.zoom,
    required this.showLabels,
    required this.searchQuery,
    required this.selectedNodeId,
    required this.hoveredNodeId,
    required this.colorScheme,
    required this.brightness,
    required this.outline,
    required this.onNodeSelected,
    required this.textStyle,
  });

  final WorkspaceGraph graph;
  final BlockDiagramLayout layout;
  final Offset pan;
  final double zoom;
  final bool showLabels;
  final String searchQuery;
  final String? selectedNodeId;
  final String? hoveredNodeId;
  final ColorScheme colorScheme;
  final Brightness brightness;
  final bool outline;
  final ValueChanged<String?> onNodeSelected;
  final TextStyle textStyle;

  Rect _toScreenRect(Rect world) {
    return Rect.fromLTWH(
      world.left * zoom + pan.dx,
      world.top * zoom + pan.dy,
      world.width * zoom,
      world.height * zoom,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(colorScheme.surfaceContainerLowest, BlendMode.srcOver);
    final focusId = hoveredNodeId ?? selectedNodeId;
    final focusNeighbors = focusId != null
        ? (graph.neighborsById[focusId] ?? const <String>{})
        : const <String>{};
    final hasSearch = searchQuery.trim().isNotEmpty;
    final searchMatches = <String>{
      if (hasSearch)
        for (final node in graph.nodes)
          if (GraphStyleHelper.matchesSearch(node, searchQuery)) node.id,
    };

    // 1. Semantic cross-links routed to the right so they never cross block bodies
    for (final edge in graph.edges) {
      if (edge.isHierarchy ||
          (edge.sourceId != focusId && edge.targetId != focusId)) {
        continue;
      }
      final ba = layout.byId[edge.sourceId];
      final bb = layout.byId[edge.targetId];
      if (ba == null || bb == null) continue;

      final ra = _toScreenRect(ba.rect);
      final rb = _toScreenRect(bb.rect);
      final p1 = Offset(ra.right, ra.center.dy);
      final p2 = Offset(rb.right, rb.center.dy);
      final dy = (p2.dy - p1.dy).abs();
      final arcOffset = (32.0 * zoom + dy * 0.14).clamp(18.0, 150.0);
      final ctrlX = math.max(ra.right, rb.right) + (outline ? 16 : arcOffset);

      final path = Path()
        ..moveTo(p1.dx, p1.dy)
        ..cubicTo(ctrlX, p1.dy, ctrlX, p2.dy, p2.dx, p2.dy);

      final color = GraphStyleHelper.edgeColor(edge, brightness);
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }

    // 2. Non-overlapping hierarchy connectors between parent right -> child left
    for (final edge in graph.edges) {
      if (!edge.isHierarchy) continue;
      final ba = layout.byId[edge.sourceId];
      final bb = layout.byId[edge.targetId];
      if (ba == null || bb == null) continue;

      final ra = _toScreenRect(ba.rect);
      final rb = _toScreenRect(bb.rect);

      if (outline && (rb.bottom < 0 || ra.top > size.height)) continue;
      final isIncident =
          focusId != null &&
          (edge.sourceId == focusId || edge.targetId == focusId);
      final alpha = focusId != null ? (isIncident ? 0.9 : 0.15) : 0.45;
      if (outline) {
        final x = ra.left + 14 * zoom;
        canvas.drawPath(
          Path()
            ..moveTo(x, ra.center.dy + 10 * zoom)
            ..lineTo(x, rb.center.dy - 6 * zoom)
            ..quadraticBezierTo(x, rb.center.dy, x + 6 * zoom, rb.center.dy)
            ..lineTo(rb.left + 5 * zoom, rb.center.dy),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = GraphStyleHelper.edgeColor(
              edge,
              brightness,
            ).withValues(alpha: alpha),
        );
        continue;
      }

      final p1 = Offset(ra.right, ra.center.dy);
      final p2 = Offset(rb.left, rb.center.dy);
      final midX = (p1.dx + p2.dx) * 0.5;

      final path = Path()
        ..moveTo(p1.dx, p1.dy)
        ..cubicTo(midX, p1.dy, midX, p2.dy, p2.dx, p2.dy);

      final color = GraphStyleHelper.edgeColor(edge, brightness);
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (isIncident ? 2.1 : 1.35 * zoom.clamp(0.7, 1.3)),
      );
    }

    for (final block in layout.blocks) {
      final node = block.node;
      final rect = _toScreenRect(block.rect);
      if (!rect.overlaps(Offset.zero & size)) continue;
      final focus = node.id == focusId || node.id == selectedNodeId;
      final match = searchMatches.contains(node.id);
      final dim =
          focusId != null &&
          !focus &&
          !match &&
          !focusNeighbors.contains(node.id);
      final accent = match
          ? GraphStyleHelper.searchHighlightColor
          : GraphStyleHelper.nodeColor(node, colorScheme);
      final alpha = dim ? 0.6 : 1.0;
      final major =
          node.kind == GraphNodeKind.root || node.kind == GraphNodeKind.section;
      if (focus || match || major) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(12)),
          Paint()
            ..color = accent.withValues(
              alpha: (focus || match ? 0.16 : 0.08) * alpha,
            ),
        );
      }
      canvas.drawCircle(
        Offset(rect.left + 14 * zoom, rect.center.dy),
        (major ? 5.0 : 3.5) * zoom,
        Paint()..color = accent.withValues(alpha: alpha),
      );
      if (!showLabels || rect.height < 14) continue;
      final fontSize = ((major ? 16.0 : 14.0) * zoom).clamp(11.0, 24.0);
      final count = node.kind == GraphNodeKind.collection ? node.subtitle : '';
      final countWidth = count.isEmpty
          ? 0.0
          : (count.length + 1) * fontSize * 0.7;
      final available = rect.width - 34 * zoom - countWidth;
      if (available <= 0) continue;
      final title = TextPainter(
        text: TextSpan(
          text: node.label,
          style: textStyle.copyWith(
            height: 1.1,
            fontSize: fontSize,
            fontWeight: major || focus ? FontWeight.w600 : FontWeight.w500,
            color: colorScheme.onSurface.withValues(alpha: alpha),
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: available);
      title.paint(
        canvas,
        Offset(rect.left + 26 * zoom, rect.center.dy - title.height / 2),
      );
      if (count.isNotEmpty) {
        final counter = TextPainter(
          text: TextSpan(
            text: count,
            style: textStyle.copyWith(
              height: 1.1,
              fontSize: fontSize * 0.9,
              color: colorScheme.onSurfaceVariant.withValues(alpha: alpha),
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout();
        counter.paint(
          canvas,
          Offset(
            rect.right - 8 * zoom - counter.width,
            rect.center.dy - counter.height / 2,
          ),
        );
        counter.dispose();
      }
      title.dispose();
    }
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder =>
      (size) => [
        for (final block in layout.blocks)
          if (_toScreenRect(block.rect).overlaps(Offset.zero & size))
            CustomPainterSemantics(
              key: ValueKey(block.node.id),
              rect: _toScreenRect(block.rect).intersect(Offset.zero & size),
              properties: SemanticsProperties(
                label: block.node.label,
                textDirection: TextDirection.ltr,
                button: true,
                selected: block.node.id == selectedNodeId,
                onTap: () => onNodeSelected(
                  block.node.id == selectedNodeId ? null : block.node.id,
                ),
              ),
            ),
      ];

  @override
  bool shouldRepaint(covariant _BlockDiagram2DPainter oldDelegate) =>
      layout != oldDelegate.layout ||
      zoom != oldDelegate.zoom ||
      pan != oldDelegate.pan ||
      hoveredNodeId != oldDelegate.hoveredNodeId ||
      selectedNodeId != oldDelegate.selectedNodeId ||
      showLabels != oldDelegate.showLabels ||
      searchQuery != oldDelegate.searchQuery ||
      colorScheme != oldDelegate.colorScheme ||
      textStyle != oldDelegate.textStyle;
}
