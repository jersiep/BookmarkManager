import 'dart:ui';

import 'package:bookmark_manager/utils/window_bounds_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SavedWindowBounds & sanitizeWindowBounds', () {
    test('serializes toMap and fromMap round-trip', () {
      const bounds = SavedWindowBounds(
        x: 120,
        y: 80,
        width: 1280,
        height: 820,
        isMaximized: true,
      );
      final restored = SavedWindowBounds.fromMap(bounds.toMap());
      expect(restored, bounds);
    });

    test('clamps bounds within display work area and min size', () {
      const areas = <Rect>[Rect.fromLTWH(0, 0, 1920, 1040)];
      const tooSmallAndClipped = SavedWindowBounds(
        x: 1800,
        y: 900,
        width: 300,
        height: 200,
      );

      final result = sanitizeWindowBounds(tooSmallAndClipped, areas);
      expect(result, isNotNull);
      expect(result!.width, 520);
      expect(result.height, 420);
      expect(result.x + result.width <= 1920, isTrue);
      expect(result.y + result.height <= 1040, isTrue);
    });

    test('drops bounds located entirely on a disconnected monitor', () {
      const areas = <Rect>[Rect.fromLTWH(0, 0, 1920, 1040)];
      const offscreen = SavedWindowBounds(
        x: 2400,
        y: 100,
        width: 1000,
        height: 700,
      );

      expect(sanitizeWindowBounds(offscreen, areas), isNull);
    });
  });
}
