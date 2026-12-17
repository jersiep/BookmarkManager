import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:nativeapi/nativeapi.dart' show DisplayManager;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

import '../utils/app_logger.dart';
import '../utils/window_bounds_utils.dart';

class WindowBoundsService {
  static const _storageKey = 'bm_window_bounds_v1';
  static const _minSize = Size(520, 420);
  static const _defaultSize = Size(1180, 780);

  SharedPreferences? _prefs;
  Timer? _pollTimer;
  SavedWindowBounds? _lastSaved;
  bool _initialized = false;

  bool get _isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

  Future<void> restoreAndTrack({required SharedPreferences prefs}) async {
    if (!_isDesktop || _initialized) return;
    _initialized = true;
    _prefs = prefs;

    try {
      final window = WindowManager.instance.getCurrent();
      if (window == null) return;

      window.minimumSize = _minSize.toNative();

      final displays = DisplayManager.instance.getAll();
      final workAreas = <Rect>[
        for (final d in displays)
          Rect.fromLTWH(
            d.workArea.x,
            d.workArea.y,
            d.workArea.width,
            d.workArea.height,
          ),
      ];

      final saved = _readSaved(prefs);
      final sanitized = saved != null
          ? sanitizeWindowBounds(saved, workAreas, minSize: _minSize)
          : null;

      if (sanitized != null) {
        _lastSaved = sanitized;
        Timer.run(() {
          try {
            window.bounds = sanitized.rect.toNative();
            if (sanitized.isMaximized) {
              window.maximize();
            }
          } catch (e) {
            appLogger.w('Failed to apply saved window bounds: $e');
          }
        });
      } else {
        final primaryArea = workAreas.isNotEmpty ? workAreas.first : null;
        final targetWidth = primaryArea != null
            ? _defaultSize.width.clamp(_minSize.width, primaryArea.width)
            : _defaultSize.width;
        final targetHeight = primaryArea != null
            ? _defaultSize.height.clamp(_minSize.height, primaryArea.height)
            : _defaultSize.height;
        Timer.run(() {
          try {
            window.setSize(Size(targetWidth, targetHeight).toNative(), false);
            window.center();
          } catch (e) {
            appLogger.w('Failed to set default window bounds: $e');
          }
        });
      }

      // Poll bounds instead of nativeapi WindowManager.addListener to avoid
      // macOS teardown NativeCallable crashes on app exit.
      _pollTimer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => unawaited(saveNow()),
      );
    } catch (e) {
      appLogger.w('Window bounds tracking unavailable: $e');
    }
  }

  Future<void> saveNow() async {
    final prefs = _prefs;
    if (!_isDesktop || prefs == null) return;

    try {
      final window = WindowManager.instance.getCurrent();
      if (window == null || window.isMinimized) return;

      final maximized = window.isMaximized;
      final currentRect = window.bounds.toRect();

      final next = maximized && _lastSaved != null
          ? _lastSaved!.copyWith(isMaximized: true)
          : SavedWindowBounds(
              x: currentRect.left,
              y: currentRect.top,
              width: currentRect.width,
              height: currentRect.height,
              isMaximized: maximized,
            );

      if (next.width < _minSize.width || next.height < _minSize.height) {
        return;
      }
      if (next == _lastSaved) return;

      _lastSaved = next;
      await prefs.setString(_storageKey, jsonEncode(next.toMap()));
    } catch (e) {
      appLogger.w('Failed to persist window bounds: $e');
    }
  }

  SavedWindowBounds? _readSaved(SharedPreferences prefs) {
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return SavedWindowBounds.fromMap(decoded);
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  void dispose() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }
}
