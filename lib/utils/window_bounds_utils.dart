import 'dart:ui';

class SavedWindowBounds {
  const SavedWindowBounds({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.isMaximized = false,
  });

  final double x;
  final double y;
  final double width;
  final double height;
  final bool isMaximized;

  Rect get rect => Rect.fromLTWH(x, y, width, height);

  SavedWindowBounds copyWith({
    double? x,
    double? y,
    double? width,
    double? height,
    bool? isMaximized,
  }) {
    return SavedWindowBounds(
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      isMaximized: isMaximized ?? this.isMaximized,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'x': x,
      'y': y,
      'width': width,
      'height': height,
      'isMaximized': isMaximized,
    };
  }

  factory SavedWindowBounds.fromMap(Map<String, dynamic> map) {
    return SavedWindowBounds(
      x: (map['x'] as num?)?.toDouble() ?? 0,
      y: (map['y'] as num?)?.toDouble() ?? 0,
      width: (map['width'] as num?)?.toDouble() ?? 1180,
      height: (map['height'] as num?)?.toDouble() ?? 780,
      isMaximized: (map['isMaximized'] as bool?) ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is SavedWindowBounds &&
            other.x == x &&
            other.y == y &&
            other.width == width &&
            other.height == height &&
            other.isMaximized == isMaximized);
  }

  @override
  int get hashCode => Object.hash(x, y, width, height, isMaximized);
}

SavedWindowBounds? sanitizeWindowBounds(
  SavedWindowBounds saved,
  List<Rect> displayWorkAreas, {
  Size minSize = const Size(520, 420),
}) {
  if (!saved.x.isFinite ||
      !saved.y.isFinite ||
      !saved.width.isFinite ||
      !saved.height.isFinite ||
      saved.width <= 0 ||
      saved.height <= 0) {
    return null;
  }

  if (displayWorkAreas.isEmpty) {
    final w = saved.width < minSize.width ? minSize.width : saved.width;
    final h = saved.height < minSize.height ? minSize.height : saved.height;
    return saved.copyWith(width: w, height: h);
  }

  final rawRect = saved.rect;
  Rect? bestArea;
  double bestOverlapArea = 0;

  for (final area in displayWorkAreas) {
    final intersection = rawRect.intersect(area);
    if (intersection.width >= 80 && intersection.height >= 60) {
      final areaPx = intersection.width * intersection.height;
      if (areaPx > bestOverlapArea) {
        bestOverlapArea = areaPx;
        bestArea = area;
      }
    }
  }

  if (bestArea == null) {
    return null;
  }

  final effectiveMinW = minSize.width <= bestArea.width
      ? minSize.width
      : bestArea.width;
  final effectiveMinH = minSize.height <= bestArea.height
      ? minSize.height
      : bestArea.height;

  final clampedWidth = saved.width.clamp(effectiveMinW, bestArea.width);
  final clampedHeight = saved.height.clamp(effectiveMinH, bestArea.height);

  final maxX = bestArea.right - clampedWidth;
  final maxY = bestArea.bottom - clampedHeight;
  final clampedX = saved.x.clamp(bestArea.left, maxX);
  final clampedY = saved.y.clamp(bestArea.top, maxY);

  return SavedWindowBounds(
    x: clampedX,
    y: clampedY,
    width: clampedWidth,
    height: clampedHeight,
    isMaximized: saved.isMaximized,
  );
}
