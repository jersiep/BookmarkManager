import 'dart:convert';

import 'package:file_picker/file_picker.dart';

class FileTransferService {
  const FileTransferService();

  Future<({String name, String content})?> pickTextFile({
    List<String>? allowedExtensions,
    String? dialogTitle,
  }) async {
    final picked = await FilePicker.pickFile(
      dialogTitle: dialogTitle,
      type: allowedExtensions == null ? FileType.any : FileType.custom,
      allowedExtensions: allowedExtensions,
    );
    if (picked == null) return null;

    final bytes = await picked.readAsBytes();
    final content = utf8.decode(bytes, allowMalformed: true);
    return (name: picked.name, content: content);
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
