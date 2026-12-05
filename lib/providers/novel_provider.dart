import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/novel.dart';
import '../models/scene.dart';
import '../models/text_block.dart';

class NovelProvider extends ChangeNotifier {
  late Box<Novel> _novelsBox;

  List<Novel> get novels => _novelsBox.values.toList();

  NovelProvider() {
    _init();
  }

  Future<void> _init() async {
    _novelsBox = Hive.box<Novel>('novels');
    notifyListeners();
  }

  /// Create a new novel
  Future<String> createNovel(String title) async {
    final novel = Novel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      scenes: [],
    );
    await _novelsBox.put(novel.id, novel);
    notifyListeners();
    return novel.id;
  }

  /// Create a novel from imported data (generates a new ID to avoid conflicts)
  Future<String> createNovelFromImport(Novel importedNovel) async {
    final novel = Novel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: importedNovel.title,
      description: importedNovel.description,
      scenes: importedNovel.scenes,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      coverImagePath: importedNovel.coverImagePath,
      metadata: importedNovel.metadata,
    );
    await _novelsBox.put(novel.id, novel);
    notifyListeners();
    return novel.id;
  }

  /// Get a novel by ID
  Novel? getNovel(String id) {
    return _novelsBox.get(id);
  }

  /// Update a novel
  Future<void> updateNovel(Novel novel) async {
    await _novelsBox.put(novel.id, novel);
    notifyListeners();
  }

  /// Delete a novel
  Future<void> deleteNovel(String id) async {
    await _novelsBox.delete(id);
    notifyListeners();
  }

  /// Add a scene to a novel
  Future<void> addScene(String novelId, Scene scene) async {
    final novel = _novelsBox.get(novelId);
    if (novel == null) return;

    final updatedScenes = List<Scene>.from(novel.scenes)..add(scene);
    final updated = Novel(
      id: novel.id,
      title: novel.title,
      description: novel.description,
      scenes: updatedScenes,
      createdAt: novel.createdAt,
      updatedAt: DateTime.now(),
      coverImagePath: novel.coverImagePath,
      metadata: novel.metadata,
    );
    await _novelsBox.put(updated.id, updated);
    notifyListeners();
  }

  /// Update a scene within a novel
  Future<void> updateScene(String novelId, String sceneId, Scene updatedScene) async {
    final novel = _novelsBox.get(novelId);
    if (novel == null) return;

    final updatedScenes = novel.scenes.map((s) => s.id == sceneId ? updatedScene : s).toList();
    final updated = Novel(
      id: novel.id,
      title: novel.title,
      description: novel.description,
      scenes: updatedScenes,
      createdAt: novel.createdAt,
      updatedAt: DateTime.now(),
      coverImagePath: novel.coverImagePath,
      metadata: novel.metadata,
    );
    await _novelsBox.put(updated.id, updated);
    notifyListeners();
  }

  /// Delete a scene from a novel
  Future<void> deleteScene(String novelId, String sceneId) async {
    final novel = _novelsBox.get(novelId);
    if (novel == null) return;

    final updatedScenes = novel.scenes.where((s) => s.id != sceneId).toList();
    final updated = Novel(
      id: novel.id,
      title: novel.title,
      description: novel.description,
      scenes: updatedScenes,
      createdAt: novel.createdAt,
      updatedAt: DateTime.now(),
      coverImagePath: novel.coverImagePath,
      metadata: novel.metadata,
    );
    await _novelsBox.put(updated.id, updated);
    notifyListeners();
  }

  /// Create a Markdown text block for a scene
  TextBlock createMarkdownBlock(String text, {String align = 'left'}) {
    return TextBlock(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: 'text',
      text: text,
      align: align,
      isMarkdown: true,
    );
  }

  /// Create a plain text block
  TextBlock createTextBlock(String text, {String align = 'left'}) {
    return TextBlock(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: 'text',
      text: text,
      align: align,
      isMarkdown: false,
    );
  }

  /// Add a text block to a scene
  Future<void> addTextBlockToScene(
    String novelId,
    String sceneId,
    TextBlock block,
  ) async {
    final novel = _novelsBox.get(novelId);
    if (novel == null) return;

    final sceneIndex = novel.scenes.indexWhere((s) => s.id == sceneId);
    if (sceneIndex == -1) return;

    final scene = novel.scenes[sceneIndex];
    final updatedBlocks = List<TextBlock>.from(scene.textBlocks)..add(block);

    final updatedScene = Scene(
      id: scene.id,
      title: scene.title,
      synopsis: scene.synopsis,
      textBlocks: updatedBlocks,
      status: scene.status,
      ranking: scene.ranking,
      createdAt: scene.createdAt,
      updatedAt: DateTime.now(),
    );

    final updatedScenes = List<Scene>.from(novel.scenes)
      ..[sceneIndex] = updatedScene;

    final updated = Novel(
      id: novel.id,
      title: novel.title,
      description: novel.description,
      scenes: updatedScenes,
      createdAt: novel.createdAt,
      updatedAt: DateTime.now(),
      coverImagePath: novel.coverImagePath,
      metadata: novel.metadata,
    );

    await _novelsBox.put(updated.id, updated);
    notifyListeners();
  }
}
