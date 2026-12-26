import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

/// Hands out the Excel template and reads back the filled file.
abstract class ImportFileService {
  Future<void> exportTemplate();

  /// The chosen file's bytes, or null when nothing was chosen.
  Future<List<int>?> pick();
}

class PlatformImportFileService implements ImportFileService {
  const PlatformImportFileService();

  @override
  Future<void> exportTemplate() async {
    final data = await rootBundle.load(
      'assets/templates/expenses-template.xlsx',
    );
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
            mimeType:
                'application/vnd.openxmlformats-officedocument'
                '.spreadsheetml.sheet',
          ),
        ],
        fileNameOverrides: ['expenses.xlsx'],
      ),
    );
  }

  @override
  Future<List<int>?> pick() async {
    final file = await FilePicker.pickFile();
    return file?.readAsBytes();
  }
}
