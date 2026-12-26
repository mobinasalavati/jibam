import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../domain/backup_codec.dart';

/// Moves backup files in and out of the app.
abstract class BackupFileService {
  /// False when the user closed the share sheet without choosing anything.
  Future<bool> export(String json, String fileName);

  /// The chosen file's text, or null when nothing was chosen.
  Future<String?> pick();
}

class PlatformBackupFileService implements BackupFileService {
  const PlatformBackupFileService();

  @override
  Future<bool> export(String json, String fileName) async {
    final result = await SharePlus.instance.share(
      // Where sharing files is not possible, the file is downloaded instead.
      ShareParams(
        files: [
          XFile.fromData(utf8.encode(json), mimeType: 'application/json'),
        ],
        fileNameOverrides: [fileName],
      ),
    );
    return result.status != ShareResultStatus.dismissed;
  }

  @override
  Future<String?> pick() async {
    // Any type: iOS greys out files when filtering by a custom extension.
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    try {
      return utf8.decode(bytes);
    } on FormatException {
      throw const BackupFormatException('not a text file');
    }
  }
}
