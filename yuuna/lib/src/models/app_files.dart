import 'dart:io';

import 'package:external_path/external_path.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

/// Owns the app directories and export file paths.
class AppFiles {
  /// Directory where data that may be dumped is stored.
  late final Directory temporaryDirectory;

  /// Directory where data may be persisted.
  late final Directory appDirectory;

  /// Directory where database data is persisted.
  late final Directory databaseDirectory;

  /// Directory where dictionary resource data is persisted.
  late final Directory dictionaryResourceDirectory;

  /// Directory where browser cache data may be persisted.
  late final Directory browserDirectory;

  /// Directory where media source thumbnails may be persisted.
  late final Directory thumbnailsDirectory;

  /// Directory where Hive key-value data is stored.
  late final Directory hiveDirectory;

  /// Directory where media for export is stored for communication with
  /// third-party APIs.
  late final Directory exportDirectory;

  /// Directory where the browser media source saves web archives for offline
  /// use.
  late final Directory webArchiveDirectory;

  /// Fallback directory for media export when the primary one fails.
  late final Directory alternateExportDirectory;

  /// Directory used as a working directory for dictionary imports.
  late final Directory dictionaryImportWorkingDirectory;

  /// Prepares all app directories at startup.
  Future<void> initialise() async {
    temporaryDirectory = await getTemporaryDirectory();
    appDirectory = await getApplicationDocumentsDirectory();
    databaseDirectory = await getApplicationSupportDirectory();
    browserDirectory = Directory(path.join(appDirectory.path, 'browser'));
    thumbnailsDirectory = Directory(path.join(appDirectory.path, 'thumbnails'));
    hiveDirectory = Directory(path.join(appDirectory.path, 'hive'));

    dictionaryResourceDirectory =
        Directory(path.join(appDirectory.path, 'dictionaryResources'));

    dictionaryImportWorkingDirectory = Directory(
        path.join(appDirectory.path, 'dictionaryImportWorkingDirectory'));
    exportDirectory = await _prepareJidoujishoDirectory();
    alternateExportDirectory = await _prepareFallbackJidoujishoDirectory();
    webArchiveDirectory = Directory(path.join(appDirectory.path, 'webArchive'));

    thumbnailsDirectory.createSync();
    hiveDirectory.createSync();
    dictionaryImportWorkingDirectory.createSync();
    dictionaryResourceDirectory.createSync();
  }

  /// Return the app external directory found in the public DCIM directory.
  /// This path also initialises the folder if it does not exist, and includes
  /// a .nomedia file within the folder.
  Future<Directory> _prepareJidoujishoDirectory() async {
    String publicDirectory =
        await ExternalPath.getExternalStoragePublicDirectory(
            ExternalPath.DIRECTORY_DCIM);
    try {
      String directoryPath = path.join(publicDirectory, 'jidoujisho');
      String noMediaFilePath =
          path.join(publicDirectory, 'jidoujisho', '.nomedia');

      Directory jidoujishoDirectory = Directory(directoryPath);
      File noMediaFile = File(noMediaFilePath);

      if (!jidoujishoDirectory.existsSync()) {
        jidoujishoDirectory.createSync(recursive: true);
      }
      if (!noMediaFile.existsSync()) {
        noMediaFile.createSync();
      }

      return jidoujishoDirectory;
    } catch (e) {
      debugPrint('Failed to create directory in DCIM.');
      return _prepareFallbackJidoujishoDirectory();
    }
  }

  /// Return the app external directory found in the internal app directory.
  /// This path also initialises the folder if it does not exist, and includes
  /// a .nomedia file within the folder.
  Future<Directory> _prepareFallbackJidoujishoDirectory() async {
    String directoryPath = path.join(appDirectory.path, 'jidoujishoExport');
    String noMediaFilePath =
        path.join(appDirectory.path, 'jidoujishoExport', '.nomedia');

    Directory jidoujishoDirectory = Directory(directoryPath);
    File noMediaFile = File(noMediaFilePath);

    if (!jidoujishoDirectory.existsSync()) {
      jidoujishoDirectory.createSync(recursive: true);
    }
    if (!noMediaFile.existsSync()) {
      noMediaFile.createSync();
    }

    return jidoujishoDirectory;
  }

  /// Get the file to be written to for image export.
  File getImageExportFile({bool fallback = false}) {
    String imagePath = path.join(
        (fallback ? alternateExportDirectory : exportDirectory).path,
        'exportImage.jpg');
    return File(imagePath);
  }

  /// Get the placeholder file to compress for image export.
  File getImageCompressedFile({bool fallback = false}) {
    String imagePath = path.join(
        (fallback ? alternateExportDirectory : exportDirectory).path,
        'compressedImage.jpg');
    return File(imagePath);
  }

  /// Get the file to be written to for audio export.
  File getAudioExportFile({bool fallback = false}) {
    String audioPath = path.join(
        (fallback ? alternateExportDirectory : exportDirectory).path,
        'exportAudio.mp3');
    return File(audioPath);
  }

  /// Get the file to be written to for image export.
  File getPreviewImageFile(Directory directory, int index) {
    String imagePath = path.join(directory.path, 'previewImage$index.jpg');
    return File(imagePath);
  }

  /// Get the file to be written to for audio export.
  File getAudioPreviewFile(Directory directory) {
    String audioPath = path.join(directory.path, 'previewAudio.mp3');
    return File(audioPath);
  }

  /// Get the file to be written to for thumbnail export.
  File getThumbnailFile() {
    String imagePath = path.join(exportDirectory.path, 'thumbnail.jpg');
    return File(imagePath);
  }
}
