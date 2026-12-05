import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import '../models/novel.dart';
import '../models/scene.dart';
import '../models/text_block.dart';

/// Import/Export service for Novelist
///
/// Supports:
/// - Export novel to JSON (.novelist or .json)
/// - Import novel from JSON
/// - Share novel via Android share sheet
/// - Import from .nov (original Novelist sample format)
/// - Export all novels as a bundle
/// - File picker integration for selecting import files
class ImportExportService {
  static const String _novelistExtension = '.novelist';
  static const String _jsonExtension = '.json';
  static const String _novExtension = '.nov';

  /// Export a single novel to a JSON file and return the file path
  static Future<File> exportNovel(Novel novel) async {
    final directory = await getApplicationDocumentsDirectory();
    final safeTitle = novel.title.replaceAll(RegExp(r'[^\w\s-]'), '_').trim();
    final fileName = '${safeTitle}_${novel.id}${_novelistExtension}';
    final file = File('${directory.path}/$fileName');

    final exportData = {
      'app': 'novelist',
      'version': '1.0.0',
      'exportedAt': DateTime.now().toIso8601String(),
      'novel': novel.toJson(),
    };

    await file.writeAsString(jsonEncode(exportData), flush: true);
    return file;
  }

  /// Export all novels as a bundle JSON file
  static Future<File> exportAllNovels() async {
    final novelsBox = Hive.box<Novel>('novels');
    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = 'novelist_backup_$timestamp${_jsonExtension}';
    final file = File('${directory.path}/$fileName');

    final allNovels = novelsBox.values.map((n) => n.toJson()).toList();

    final bundle = {
      'app': 'novelist',
      'version': '1.0.0',
      'exportedAt': DateTime.now().toIso8601String(),
      'novelCount': allNovels.length,
      'novels': allNovels,
    };

    await file.writeAsString(jsonEncode(bundle), flush: true);
    return file;
  }

  /// Share a novel file via Android share sheet
  static Future<void> shareNovel(Novel novel) async {
    final file = await exportNovel(novel);
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Export of "${novel.title}" from Novelist',
      subject: 'Novelist Export: ${novel.title}',
    );
  }

  /// Share all novels bundle via Android share sheet
  static Future<void> shareAllNovels() async {
    final file = await exportAllNovels();
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Complete backup of all novels from Novelist',
      subject: 'Novelist Backup',
    );
  }

  /// Import a novel from a JSON file
  static Future<Novel> importNovelFromFile(File file) async {
    final contents = await file.readAsString();
    return importNovelFromJson(contents);
  }

  /// Import a novel from a JSON string
  static Novel importNovelFromJson(String jsonString) {
    final data = jsonDecode(jsonString) as Map<String, dynamic>;

    // Validate it's a novelist export
    if (data['app'] != 'novelist' && data['novel'] == null) {
      // Try to detect if it's a raw novel object
      if (data['title'] != null || data['scenes'] != null) {
        return Novel.fromJson(data);
      }
      throw FormatException('Invalid Novelist export file: missing novel data');
    }

    final novelData = data['novel'] as Map<String, dynamic>;
    return Novel.fromJson(novelData);
  }

  /// Import all novels from a bundle file
  static Future<List<Novel>> importAllNovelsFromFile(File file) async {
    final contents = await file.readAsString();
    return importAllNovelsFromJson(contents);
  }

  /// Import all novels from a bundle JSON string
  static Future<List<Novel>> importAllNovelsFromJson(String jsonString) async {
    final data = jsonDecode(jsonString) as Map<String, dynamic>;

    if (data['novels'] == null || data['novels'] is! List) {
      throw FormatException('Invalid bundle file: missing novels list');
    }

    final novels = <Novel>[];
    for (final novelJson in data['novels'] as List) {
      try {
        novels.add(Novel.fromJson(novelJson as Map<String, dynamic>));
      } catch (e) {
        // Skip invalid novels but continue importing others
        debugPrint('Failed to import novel: $e');
      }
    }

    return novels;
  }

  /// Import from .nov format (original Novelist sample format)
  static Future<Novel> importNovFromFile(File file) async {
    final contents = await file.readAsString();
    return importNovFromString(contents);
  }

  static Novel importNovFromString(String contents) {
    try {
      final data = jsonDecode(contents) as Map<String, dynamic>;
      return Novel.fromJson(data);
    } catch (e) {
      throw FormatException('Invalid .nov file format: $e');
    }
  }

  /// Open file picker to select a file for import
  /// Returns the selected file path or null if cancelled
  static Future<String?> pickImportFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'novelist',
          'json',
          'nov',
        ],
      );

      if (result != null && result.files.single.path != null) {
        return result.files.single.path!;
      }
      return null;
    } catch (e) {
      debugPrint('File picker error: $e');
      return null;
    }
  }

  /// Open file picker and import the selected novel
  static Future<Novel?> pickAndImportNovel() async {
    final filePath = await pickImportFile();
    if (filePath == null) return null;

    final file = File(filePath);
    final extension = filePath.split('.').last.toLowerCase();

    try {
      if (extension == 'nov') {
        return importNovFromFile(file);
      } else {
        return importNovelFromFile(file);
      }
    } catch (e) {
      debugPrint('Import error: $e');
      rethrow;
    }
  }

  /// Get the documents directory path for import/export operations
  static Future<String> get documentsPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  /// List all export files in the documents directory
  static Future<List<File>> listExportFiles() async {
    final directory = await getApplicationDocumentsDirectory();
    if (!directory.existsSync()) return [];

    return directory
        .listSync()
        .whereType<File>()
        .where((file) =>
            file.path.endsWith(_novelistExtension) ||
            file.path.endsWith(_jsonExtension) ||
            file.path.endsWith(_novExtension))
        .toList()
      ..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
  }

  /// Delete an export file
  static Future<void> deleteExportFile(File file) async {
    if (await file.exists()) {
      await file.delete();
    }
  }
}
