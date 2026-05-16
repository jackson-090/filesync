import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

class FileService {
  // Pick files to send
  Future<List<File>> pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      withData: false,
    );
    if (result == null || result.files.isEmpty) return [];
    return result.files
        .where((f) => f.path != null)
        .map((f) => File(f.path!))
        .toList();
  }

  // Pick single image
  Future<File?> pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return null;
    final path = result.files.first.path;
    return path != null ? File(path) : null;
  }

  // Get file metadata
  Map<String, dynamic> getFileInfo(File file) {
    final stat = file.statSync();
    return {
      'name': file.uri.pathSegments.last,
      'path': file.path,
      'size': stat.size,
      'modified': stat.modified,
    };
  }

  // Get save directory for received files
  Future<Directory> getSaveDirectory() async {
    if (Platform.isAndroid) {
      // Use external storage for easy access via file manager
      try {
        final extDir = await getExternalStorageDirectory();
        if (extDir != null) {
          final dir = Directory('${extDir.path}/FileSync');
          if (!await dir.exists()) {
            await dir.create(recursive: true);
          }
          return dir;
        }
      } catch (_) {}
    }
    // Default: app documents directory
    final appDir = await getApplicationDocumentsDirectory();
    final saveDir = Directory('${appDir.path}${Platform.pathSeparator}FileSync');
    if (!await saveDir.exists()) {
      await saveDir.create(recursive: true);
    }
    return saveDir;
  }

  // Save received data to file
  Future<File> saveReceivedFile({
    required String fileName,
    required List<int> data,
    String? customPath,
  }) async {
    final dir = customPath != null
        ? Directory(customPath)
        : await getSaveDirectory();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final filePath = '${dir.path}${Platform.pathSeparator}$fileName';
    final file = File(filePath);
    await file.writeAsBytes(data);
    return file;
  }

}
