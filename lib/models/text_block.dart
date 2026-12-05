import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'text_block.g.dart';

@HiveType(typeId: 0)
class TextBlock extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String type; // 'text', 'heading', 'quote', 'code', 'divider'

  @HiveField(2)
  final String text;

  @HiveField(3)
  final String align; // 'left', 'center', 'right', 'justify'

  @HiveField(4)
  final bool isMarkdown; // if true, text is rendered as Markdown

  @HiveField(5)
  final List<TextSpan> spans; // bold, italic, etc.

  @HiveField(6)
  final List<Mention> embeds; // mentions, links, etc.

  TextBlock({
    required this.id,
    required this.type,
    required this.text,
    this.align = 'left',
    this.isMarkdown = false,
    this.spans = const [],
    this.embeds = const [],
  });

  factory TextBlock.fromJson(Map<String, dynamic> json) {
    return TextBlock(
      id: json['id'] ?? const Uuid().v4(),
      type: json['type'] ?? 'text',
      text: json['text'] ?? '',
      align: json['align'] ?? 'left',
      isMarkdown: json['isMarkdown'] ?? false,
      spans: (json['spans'] as List<dynamic>?)
              ?.map((e) => TextSpan.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      embeds: (json['embeds'] as List<dynamic>?)
              ?.map((e) => Mention.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'text': text,
      'align': align,
      'isMarkdown': isMarkdown,
      'spans': spans.map((e) => e.toJson()).toList(),
      'embeds': embeds.map((e) => e.toJson()).toList(),
    };
  }
}

@HiveType(typeId: 1)
class TextSpan extends HiveObject {
  @HiveField(0)
  final int start;

  @HiveField(1)
  final int end;

  @HiveField(2)
  final String style; // 'bold', 'italic', 'underline'

  TextSpan({required this.start, required this.end, required this.style});

  factory TextSpan.fromJson(Map<String, dynamic> json) {
    return TextSpan(
      start: json['start'] ?? 0,
      end: json['end'] ?? 0,
      style: json['type'] ?? json['style'] ?? 'bold',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'start': start,
      'end': end,
      'type': style,
    };
  }
}

@HiveType(typeId: 2)
class Mention extends HiveObject {
  @HiveField(0)
  final String type;

  @HiveField(1)
  final int position;

  @HiveField(2)
  final String code;

  @HiveField(3)
  final String value;

  Mention({
    required this.type,
    required this.position,
    required this.code,
    required this.value,
  });

  factory Mention.fromJson(Map<String, dynamic> json) {
    return Mention(
      type: json['type'] ?? 'mention',
      position: json['position'] ?? 0,
      code: json['code'] ?? '',
      value: json['value'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'position': position,
      'code': code,
      'value': value,
    };
  }
}
