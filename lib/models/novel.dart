import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'scene.dart';

part 'novel.g.dart';

@HiveType(typeId: 4)
class Novel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String? description;

  @HiveField(3)
  final List<Scene> scenes;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final DateTime updatedAt;

  @HiveField(6)
  final String? coverImagePath;

  @HiveField(7)
  final Map<String, dynamic> metadata;

  Novel({
    required this.id,
    required this.title,
    this.description,
    this.scenes = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
    this.coverImagePath,
    this.metadata = const {},
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory Novel.fromJson(Map<String, dynamic> json) {
    return Novel(
      id: json['code'] ?? json['id'] ?? const Uuid().v4(),
      title: json['title'] ?? 'Untitled Novel',
      description: json['description'],
      scenes: (json['scenes'] as List<dynamic>?)
              ?.map((e) => Scene.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      coverImagePath: json['coverImagePath'],
      metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': id,
      'title': title,
      'description': description,
      'scenes': scenes.map((e) => e.toJson()).toList(),
      'coverImagePath': coverImagePath,
      'metadata': metadata,
    };
  }

  Scene? getScene(String sceneId) {
    try {
      return scenes.firstWhere((s) => s.id == sceneId);
    } catch (_) {
      return null;
    }
  }

  int get wordCount {
    return scenes.fold(0, (sum, scene) => sum + scene.plainText.split(' ').length);
  }

  String get lastUpdated {
    return updatedAt.toString();
  }
}
