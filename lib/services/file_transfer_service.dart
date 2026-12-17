import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class FileTransferService {
  const FileTransferService();

  Future<({String name, String content, String? path})?> pickTextFile({
    List<String>? allowedExtensions,
    String? dialogTitle,
    String? initialDirectory,
  }) async {
    final picked = await FilePicker.pickFile(
      dialogTitle: dialogTitle,
      initialDirectory: initialDirectory,
      type: allowedExtensions == null ? FileType.any : FileType.custom,
      allowedExtensions: allowedExtensions,
    );
    if (picked == null) return null;

    final bytes = await picked.readAsBytes();
    final content = utf8.decode(bytes, allowMalformed: true);
    return (name: picked.name, content: content, path: picked.path);
  }

  Future<String?> pickDirectory({
    String? dialogTitle,
    String? initialDirectory,
  }) async {
    if (kIsWeb) return null;
    final uri = await FilePicker.pickDirectory(
      dialogTitle: dialogTitle,
      initialDirectory: initialDirectory,
    );
    if (uri == null || uri.scheme != 'file') return null;
    return uri.toFilePath();
  }

  Future<bool> saveTextFile({
    required String fileName,
    required String content,
    String mimeType = 'text/plain',
    String? dialogTitle,
  }) async {
    final bytes = utf8.encode(content);
    final savedUri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
      dialogTitle: dialogTitle,
    );
    return savedUri != null;
  }
}
