import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'text_block.dart';

part 'scene.g.dart';

@HiveType(typeId: 3)
class Scene extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String synopsis;

  @HiveField(3)
  final List<TextBlock> textBlocks;

  @HiveField(4)
  final String status; // draft, done, etc.

  @HiveField(5)
  final int ranking;

  @HiveField(6)
  final DateTime createdAt;

  @HiveField(7)
  final DateTime updatedAt;

  Scene({
    required this.id,
    required this.title,
    this.synopsis = '',
    this.textBlocks = const [],
    this.status = 'draft',
    this.ranking = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory Scene.fromJson(Map<String, dynamic> json) {
    return Scene(
      id: json['code'] ?? json['id'] ?? const Uuid().v4(),
      title: json['title'] ?? '',
      synopsis: json['synopsis'] ?? '',
      textBlocks: (json['blocks'] as List<dynamic>?)
              ?.map((e) => TextBlock.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      status: json['status'] ?? 'draft',
      ranking: json['ranking'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': id,
      'title': title,
      'synopsis': synopsis,
      'blocks': textBlocks.map((e) => e.toJson()).toList(),
      'status': status,
      'ranking': ranking,
    };
  }

  /// Returns the plain text content of all text blocks (non-Markdown)
  String get plainText {
    return textBlocks.map((b) => b.text).join('\n\n');
  }

  /// Returns the Markdown content of all text blocks
  String get markdownContent {
    return textBlocks
        .where((b) => b.isMarkdown)
        .map((b) => b.text)
        .join('\n\n');
  }
}
