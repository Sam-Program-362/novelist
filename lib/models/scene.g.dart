import 'package:hive/hive.dart';
import 'scene.dart';

class SceneAdapter extends TypeAdapter<Scene> {
  @override
  final int typeId = 3;

  @override
  Scene read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Scene(
      id: fields[0] as String,
      title: fields[1] as String,
      synopsis: fields[2] as String,
      textBlocks: (fields[3] as List).cast<TextBlock>(),
      status: fields[4] as String,
      ranking: fields[5] as int,
      createdAt: fields[6] as DateTime,
      updatedAt: fields[7] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Scene obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.synopsis)
      ..writeByte(3)
      ..write(obj.textBlocks)
      ..writeByte(4)
      ..write(obj.status)
      ..writeByte(5)
      ..write(obj.ranking)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.updatedAt);
  }
}
