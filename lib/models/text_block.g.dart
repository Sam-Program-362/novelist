import 'package:hive/hive.dart';
import 'text_block.dart';

class TextBlockAdapter extends TypeAdapter<TextBlock> {
  @override
  final int typeId = 0;

  @override
  TextBlock read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return TextBlock(
      id: fields[0] as String,
      type: fields[1] as String,
      text: fields[2] as String,
      align: fields[3] as String,
      isMarkdown: fields[4] as bool,
      spans: (fields[5] as List).cast<TextSpan>(),
      embeds: (fields[6] as List).cast<Mention>(),
    );
  }

  @override
  void write(BinaryWriter writer, TextBlock obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.text)
      ..writeByte(3)
      ..write(obj.align)
      ..writeByte(4)
      ..write(obj.isMarkdown)
      ..writeByte(5)
      ..write(obj.spans)
      ..writeByte(6)
      ..write(obj.embeds);
  }
}

class TextSpanAdapter extends TypeAdapter<TextSpan> {
  @override
  final int typeId = 1;

  @override
  TextSpan read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return TextSpan(
      start: fields[0] as int,
      end: fields[1] as int,
      style: fields[2] as String,
    );
  }

  @override
  void write(BinaryWriter writer, TextSpan obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.start)
      ..writeByte(1)
      ..write(obj.end)
      ..writeByte(2)
      ..write(obj.style);
  }
}

class MentionAdapter extends TypeAdapter<Mention> {
  @override
  final int typeId = 2;

  @override
  Mention read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Mention(
      type: fields[0] as String,
      position: fields[1] as int,
      code: fields[2] as String,
      value: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Mention obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.type)
      ..writeByte(1)
      ..write(obj.position)
      ..writeByte(2)
      ..write(obj.code)
      ..writeByte(3)
      ..write(obj.value);
  }
}
