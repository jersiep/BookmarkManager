import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/bookmark_section.dart';
import '../models/graph_models.dart';
import '../theme/app_theme.dart';

class GraphStyleHelper {
  const GraphStyleHelper._();

  static const Color rootColor = Color(0xFF7C3AED);
  static const Color youtubeCollectionColor = AppTheme.youtubeAccent;
  static const Color youtubeItemColor = Color(0xFFFB7185);
  static const Color chromeCollectionColor = AppTheme.chromeAccent;
  static const Color chromeItemColor = Color(0xFF38BDF8);
  static const Color searchHighlightColor = Color(0xFFF59E0B);

  static Color nodeColor(GraphNode node, ColorScheme scheme) {
    return switch (node.kind) {
      GraphNodeKind.root => scheme.primary,
      GraphNodeKind.section =>
        node.section == BookmarkSection.youtube
            ? youtubeCollectionColor
            : chromeCollectionColor,
      GraphNodeKind.collection =>
        node.section == BookmarkSection.youtube
            ? youtubeCollectionColor
            : chromeCollectionColor,
      GraphNodeKind.item =>
        node.section == BookmarkSection.youtube
            ? youtubeItemColor
            : chromeItemColor,
    };
  }

  static double baseNodeRadius(GraphNode node) {
    final boost = math.min(5.0, math.sqrt(node.weight.toDouble()) * 0.9);
    return switch (node.kind) {
      GraphNodeKind.root => 16.0,
      GraphNodeKind.section => 13.5,
      GraphNodeKind.collection => 7.0 + boost,
      GraphNodeKind.item => 3.8 + boost * 0.45,
    };
  }

  static Color edgeColor(GraphEdge edge, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return switch (edge.kind) {
      GraphEdgeKind.hierarchy =>
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
      GraphEdgeKind.duplicateUrl => const Color(0xFFF59E0B),
      GraphEdgeKind.sharedTag => const Color(0xFFA855F7),
      GraphEdgeKind.sharedChannelOrDomain => const Color(0xFF14B8A6),
    };
  }

  static bool matchesSearch(GraphNode node, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return false;
    return node.label.toLowerCase().contains(q) ||
        (node.kind == GraphNodeKind.item &&
            node.subtitle.toLowerCase().contains(q)) ||
        (node.url?.toLowerCase().contains(q) ?? false);
  }

  static void paintBackdrop(
    Canvas canvas,
    Size size,
    ColorScheme scheme,
    Brightness brightness,
  ) {
    final rect = Offset.zero & size;
    final isDark = brightness == Brightness.dark;
    final centerColor = isDark
        ? const Color(0xFF181E2E)
        : Color.alphaBlend(
            scheme.primary.withValues(alpha: 0.06),
            const Color(0xFFF7F9FD),
          );
    final outerColor = isDark
        ? const Color(0xFF0B0E15)
        : const Color(0xFFEAEFF7);

    final bgPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.95,
        colors: <Color>[centerColor, outerColor],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);
  }

  static void drawNodeLabel(
    Canvas canvas, {
    required String text,
    required Offset anchor,
    required List<Rect> occupied,
    required String? fontFamily,
    required double radius,
    required Brightness brightness,
    required bool emphasized,
    required double opacity,
    double fontSize = 11.5,
  }) {
    if (opacity <= 0.05 || text.trim().isEmpty) return;
    final isDark = brightness == Brightness.dark;

    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: fontFamily,
          fontSize: fontSize,
          fontWeight: emphasized ? FontWeight.w600 : FontWeight.w500,
          color: (isDark ? Colors.white : const Color(0xFF0F172A)).withValues(
            alpha: opacity.clamp(0.0, 1.0),
          ),
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: 165);

    final pillRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(anchor.dx, anchor.dy + radius + 11),
        width: painter.width + 10,
        height: painter.height + 4,
      ),
      const Radius.circular(6),
    );
    final bounds = pillRect.outerRect.inflate(2);
    if (occupied.any(bounds.overlaps)) {
      painter.dispose();
      return;
    }
    occupied.add(bounds);
    final bgColor = (isDark ? const Color(0xFF0D111A) : Colors.white)
        .withValues(alpha: (opacity * 0.78).clamp(0.0, 0.92));
    canvas.drawRRect(pillRect, Paint()..color = bgColor);
    painter.paint(canvas, Offset(pillRect.left + 5, pillRect.top + 2));
    painter.dispose();
  }
}
