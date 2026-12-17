import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../models/graph_models.dart';
import '../services/workspace_graph_service.dart';
import 'graph_style_helper.dart';

class GraphCanvas3D extends StatefulWidget {
  const GraphCanvas3D({
    super.key,
    required this.graph,
    required this.showLabels,
    required this.autoRotate,
    required this.searchQuery,
    required this.selectedNodeId,
    required this.onNodeSelected,
    required this.resetTick,
    required this.reheatTick,
    required this.zoomInTick,
    required this.zoomOutTick,
  });

  final WorkspaceGraph graph;
  final bool showLabels;
  final bool autoRotate;
  final String searchQuery;
  final String? selectedNodeId;
  final ValueChanged<String?> onNodeSelected;
  final int resetTick;
  final int reheatTick;
  final int zoomInTick;
  final int zoomOutTick;

  @override
  State<GraphCanvas3D> createState() => _GraphCanvas3DState();
}

class _GraphCanvas3DState extends State<GraphCanvas3D>
    with SingleTickerProviderStateMixin {
  late GraphLayoutSimulation _simulation;
  late final Ticker _ticker;

  double _yaw = 0.55;
  double _pitch = 0.28;
  double get _initialDistance =>
      (280 + 24 * math.sqrt(widget.graph.nodes.length)).clamp(340.0, 1200.0);
  late double _distance;
  late double _startDistance;
  double _yawVelocity = 0.0;
  double _pitchVelocity = 0.0;
  bool _isGesturing = false;

  Size _viewportSize = Size.zero;
  String? _hoveredNodeId;
  List<ProjectedNode3D> _lastProjected = const <ProjectedNode3D>[];

  bool get _hasInertia =>
      _yawVelocity.abs() > 0.0005 || _pitchVelocity.abs() > 0.0005;

  bool get _shouldRunTicker =>
      _simulation.isActive || widget.autoRotate || _hasInertia;

  @override
  void initState() {
    super.initState();
    _distance = _initialDistance;
    _simulation = GraphLayoutSimulation(graph: widget.graph, is3D: true);
    _ticker = createTicker(_onTick);
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant GraphCanvas3D oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.graph, oldWidget.graph)) {
      _simulation = GraphLayoutSimulation(
        graph: widget.graph,
        is3D: true,
        previousStates: _simulation.states,
      );
      if (widget.searchQuery != oldWidget.searchQuery ||
          widget.graph.nodes.length > oldWidget.graph.nodes.length * 2 ||
          oldWidget.graph.nodes.length > widget.graph.nodes.length * 2) {
        _distance = _initialDistance;
      }
      _hoveredNodeId = null;
      _lastProjected = const <ProjectedNode3D>[];
    }
    if (widget.reheatTick != oldWidget.reheatTick) {
      _simulation.reheat(0.85);
    }
    if (widget.resetTick != oldWidget.resetTick) {
      setState(() {
        _yaw = 0.55;
        _pitch = 0.28;
        _distance = _initialDistance;
        _yawVelocity = 0.0;
        _pitchVelocity = 0.0;
      });
    }
    if (widget.zoomInTick != oldWidget.zoomInTick) {
      setState(() {
        _distance = (_distance * 0.8).clamp(220.0, 1800.0);
      });
    }
    if (widget.zoomOutTick != oldWidget.zoomOutTick) {
      setState(() {
        _distance = (_distance / 0.8).clamp(220.0, 1800.0);
      });
    }
    _syncTicker();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _syncTicker() {
    if (_shouldRunTicker) {
      if (!_ticker.isActive) _ticker.start();
    } else {
      if (_ticker.isActive) _ticker.stop();
    }
  }

  void _onTick(Duration _) {
    if (!mounted) return;
    var dirty = false;

    if (_simulation.isActive) {
      _simulation.step();
      dirty = true;
    }

    if (widget.autoRotate && !_isGesturing) {
      _yaw = (_yaw + 0.0065) % (math.pi * 2);
      dirty = true;
    }

    if (_hasInertia && !_isGesturing) {
      _yaw += _yawVelocity;
      _pitch = (_pitch + _pitchVelocity).clamp(-1.45, 1.45);
      _yawVelocity *= 0.90;
      _pitchVelocity *= 0.90;
      if (!_hasInertia) {
        _yawVelocity = 0.0;
        _pitchVelocity = 0.0;
      }
      dirty = true;
    }

    if (dirty) {
      setState(() {});
    }
    if (!_shouldRunTicker && _ticker.isActive) {
      _ticker.stop();
    }
  }

  ProjectedNode3D? _hitTest(Offset localPos) {
    // Hit test front-to-back (reverse of back-to-front painter list).
    for (var i = _lastProjected.length - 1; i >= 0; i--) {
      final p = _lastProjected[i];
      final r = (GraphStyleHelper.baseNodeRadius(p.node) * p.scale).clamp(
        3.0,
        30.0,
      );
      final hitR = math.max(14.0, r + 6.0);
      if ((localPos - p.screenPos).distanceSquared <= hitR * hitR) {
        return p;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        _viewportSize = constraints.biggest;
        _lastProjected = _viewportSize.isEmpty
            ? const <ProjectedNode3D>[]
            : _simulation.project3D(
                yaw: _yaw,
                pitch: _pitch,
                distance: _distance,
                viewport: _viewportSize,
              );

        return Listener(
          onPointerSignal: (event) {
            if (event is PointerScrollEvent) {
              setState(() {
                final factor = event.scrollDelta.dy > 0 ? 1.12 : 0.89;
                _distance = (_distance * factor).clamp(220.0, 1800.0);
              });
            }
          },
          child: MouseRegion(
            cursor: _isGesturing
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
                widget.onNodeSelected(
                  hit?.node.id == widget.selectedNodeId ? null : hit?.node.id,
                );
              },
              onScaleStart: (_) {
                _isGesturing = true;
                _startDistance = _distance;
                _yawVelocity = 0.0;
                _pitchVelocity = 0.0;
              },
              onScaleUpdate: (details) {
                setState(() {
                  if ((details.scale - 1.0).abs() > 0.01) {
                    _distance = (_startDistance / details.scale).clamp(
                      220.0,
                      1800.0,
                    );
                  } else {
                    final dyaw = -details.focalPointDelta.dx * 0.0075;
                    final dpitch = -details.focalPointDelta.dy * 0.0075;
                    _yaw += dyaw;
                    _pitch = (_pitch + dpitch).clamp(-1.45, 1.45);
                    _yawVelocity = dyaw * 0.65;
                    _pitchVelocity = dpitch * 0.65;
                  }
                });
              },
              onScaleEnd: (_) {
                _isGesturing = false;
                _syncTicker();
              },
              child: ClipRect(
                child: CustomPaint(
                  size: _viewportSize,
                  painter: _Graph3DPainter(
                    graph: widget.graph,
                    projectedNodes: _lastProjected,
                    fontFamily: theme.textTheme.bodyMedium?.fontFamily,
                    pitch: _pitch,
                    distance: _distance,
                    showLabels: widget.showLabels,
                    searchQuery: widget.searchQuery,
                    selectedNodeId: widget.selectedNodeId,
                    hoveredNodeId: _hoveredNodeId,
                    colorScheme: theme.colorScheme,
                    brightness: theme.brightness,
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

class _Graph3DPainter extends CustomPainter {
  const _Graph3DPainter({
    required this.graph,
    required this.projectedNodes,
    required this.fontFamily,
    required this.pitch,
    required this.distance,
    required this.showLabels,
    required this.searchQuery,
    required this.selectedNodeId,
    required this.hoveredNodeId,
    required this.colorScheme,
    required this.brightness,
  });

  final WorkspaceGraph graph;
  final List<ProjectedNode3D> projectedNodes;
  final String? fontFamily;
  final double pitch;
  final double distance;
  final bool showLabels;
  final String searchQuery;
  final String? selectedNodeId;
  final String? hoveredNodeId;
  final ColorScheme colorScheme;
  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    GraphStyleHelper.paintBackdrop(canvas, size, colorScheme, brightness);

    final projectedById = <String, ProjectedNode3D>{
      for (final p in projectedNodes) p.node.id: p,
    };

    final focusId = hoveredNodeId ?? selectedNodeId;
    final focusNeighbors = focusId != null
        ? (graph.neighborsById[focusId] ?? const <String>{})
        : const <String>{};
    final hasSearch = searchQuery.trim().isNotEmpty;
    final searchMatches = <String>{
      if (hasSearch)
        for (final p in projectedNodes)
          if (GraphStyleHelper.matchesSearch(p.node, searchQuery)) p.node.id,
    };

    // 1. Edges sorted roughly by depth
    final sortedEdges =
        <
          ({GraphEdge edge, ProjectedNode3D a, ProjectedNode3D b, double avgZ})
        >[];
    for (final edge in graph.edges) {
      final pa = projectedById[edge.sourceId];
      final pb = projectedById[edge.targetId];
      if (pa == null || pb == null) continue;
      sortedEdges.add((
        edge: edge,
        a: pa,
        b: pb,
        avgZ: (pa.zRotated + pb.zRotated) * 0.5,
      ));
    }
    sortedEdges.sort((e1, e2) => e1.avgZ.compareTo(e2.avgZ));

    for (final entry in sortedEdges) {
      final depthAlpha =
          0.18 + 0.52 * ((entry.a.depthFactor + entry.b.depthFactor) * 0.5);
      final isIncident =
          focusId != null &&
          (entry.edge.sourceId == focusId || entry.edge.targetId == focusId);

      final double alpha;
      if (focusId != null) {
        alpha = isIncident ? 0.94 : 0.05;
      } else {
        alpha = entry.edge.isHierarchy ? depthAlpha * 0.72 : depthAlpha * 0.85;
      }

      final color = GraphStyleHelper.edgeColor(entry.edge, brightness);
      canvas.drawLine(
        entry.a.screenPos,
        entry.b.screenPos,
        Paint()
          ..color = color.withValues(alpha: alpha.clamp(0.02, 1.0))
          ..strokeWidth = isIncident
              ? 1.9
              : (0.75 + 0.65 * entry.a.depthFactor).clamp(0.6, 1.8),
      );
    }

    // 2. 3D Orbs rendered back-to-front (Obsidian 3D feel)
    final labelQueue = <(ProjectedNode3D, double, bool, double)>[];
    for (final p in projectedNodes) {
      final baseR = GraphStyleHelper.baseNodeRadius(p.node);
      final r = (baseR * p.scale).clamp(2.4, 28.0);
      final isFocus = p.node.id == focusId;
      final isNeighbor = focusId != null && focusNeighbors.contains(p.node.id);
      final isMatch = searchMatches.contains(p.node.id);

      var opacity = (0.35 + 0.65 * p.depthFactor).clamp(0.25, 1.0);
      if (focusId != null && !isFocus && !isNeighbor && !isMatch) {
        opacity *= 0.22;
      } else if (hasSearch && !isMatch && !isFocus && !isNeighbor) {
        opacity *= 0.28;
      }

      final drawR = isFocus ? r * 1.25 : (isMatch ? r * 1.15 : r);
      final fill = GraphStyleHelper.nodeColor(p.node, colorScheme);

      if (p.node.kind == GraphNodeKind.root ||
          p.node.kind == GraphNodeKind.section ||
          isFocus ||
          isMatch) {
        final glowColor = isMatch
            ? GraphStyleHelper.searchHighlightColor
            : fill;
        canvas.drawCircle(
          p.screenPos,
          drawR * 2.15,
          Paint()
            ..color = glowColor.withValues(alpha: 0.24 * opacity)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
        );
      }

      // 3D sphere shading using radial gradient centered toward top-left light source
      final sphereRect = Rect.fromCircle(center: p.screenPos, radius: drawR);
      final highlightColor = Color.lerp(fill, Colors.white, 0.55)!;
      final shadowColor = Color.lerp(fill, Colors.black, 0.42)!;
      canvas.drawCircle(
        p.screenPos,
        drawR,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.38),
            radius: 0.9,
            colors: <Color>[
              highlightColor.withValues(alpha: opacity),
              fill.withValues(alpha: opacity),
              shadowColor.withValues(alpha: opacity),
            ],
            stops: const <double>[0.0, 0.55, 1.0],
          ).createShader(sphereRect),
      );

      if (isFocus || isMatch) {
        canvas.drawCircle(
          p.screenPos,
          drawR + 2.2,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..color =
                (isMatch
                        ? GraphStyleHelper.searchHighlightColor
                        : colorScheme.onSurface)
                    .withValues(alpha: 0.95),
        );
      }

      if (showLabels) {
        final nearCamera = p.depthFactor > 0.58 && distance < 950;
        final shouldLabel =
            isFocus ||
            isNeighbor ||
            isMatch ||
            p.node.kind == GraphNodeKind.root ||
            p.node.kind == GraphNodeKind.section ||
            (p.node.kind == GraphNodeKind.collection &&
                (p.depthFactor > 0.35 || distance < 720)) ||
            (p.node.kind == GraphNodeKind.item && nearCamera && distance < 420);
        if (shouldLabel &&
            p.screenPos.dx > -80 &&
            p.screenPos.dx < size.width + 80 &&
            p.screenPos.dy > -40 &&
            p.screenPos.dy < size.height + 40) {
          labelQueue.add((
            p,
            drawR,
            isFocus ||
                isMatch ||
                p.node.kind == GraphNodeKind.section ||
                p.node.kind == GraphNodeKind.root,
            opacity,
          ));
        }
      }
    }

    final occupied = <Rect>[];
    for (final priority in [true, false]) {
      for (final (p, r, emphasized, opacity) in labelQueue.reversed) {
        if (emphasized != priority) continue;
        GraphStyleHelper.drawNodeLabel(
          canvas,
          text: p.node.label,
          fontFamily: fontFamily,
          occupied: occupied,
          anchor: p.screenPos,
          radius: r,
          brightness: brightness,
          emphasized: emphasized,
          opacity: emphasized ? 1.0 : opacity,
          fontSize: (10.0 + 2.0 * p.depthFactor).clamp(10.0, 12.5),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Graph3DPainter oldDelegate) => true;
}
