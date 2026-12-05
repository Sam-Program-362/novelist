import 'package:hive/hive.dart';
import 'novel.dart';

class NovelAdapter extends TypeAdapter<Novel> {
  @override
  final int typeId = 4;

  @override
  Novel read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Novel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String?,
      scenes: (fields[3] as List).cast<Scene>(),
      createdAt: fields[4] as DateTime,
      updatedAt: fields[5] as DateTime,
      coverImagePath: fields[6] as String?,
      metadata: Map<String, dynamic>.from(fields[7] as Map),
    );
  }

  @override
  void write(BinaryWriter writer, Novel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.scenes)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.updatedAt)
      ..writeByte(6)
      ..write(obj.coverImagePath)
      ..writeByte(7)
      ..write(obj.metadata);
  }
}
