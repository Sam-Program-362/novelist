import 'package:hive/hive.dart';
import 'app_settings.dart';

class AppSettingsAdapter extends TypeAdapter<AppSettings> {
  @override
  final int typeId = 5;

  @override
  AppSettings read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return AppSettings(
      themeMode: fields[0] as String,
      primaryColor: fields[1] as ColorData,
      accentColor: fields[2] as ColorData,
      fontSize: fields[3] as double,
      useMarkdownByDefault: fields[4] as bool,
      autoSave: fields[5] as bool,
      autoSaveInterval: fields[6] as int,
      defaultFontFamily: fields[7] as String,
      showWordCount: fields[8] as bool,
      nightModeAuto: fields[9] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.themeMode)
      ..writeByte(1)
      ..write(obj.primaryColor)
      ..writeByte(2)
      ..write(obj.accentColor)
      ..writeByte(3)
      ..write(obj.fontSize)
      ..writeByte(4)
      ..write(obj.useMarkdownByDefault)
      ..writeByte(5)
      ..write(obj.autoSave)
      ..writeByte(6)
      ..write(obj.autoSaveInterval)
      ..writeByte(7)
      ..write(obj.defaultFontFamily)
      ..writeByte(8)
      ..write(obj.showWordCount)
      ..writeByte(9)
      ..write(obj.nightModeAuto);
  }
}

class ColorDataAdapter extends TypeAdapter<ColorData> {
  @override
  final int typeId = 6;

  @override
  ColorData read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return ColorData(
      fields[0] as int,
      fields[1] as int,
      fields[2] as int,
      fields[3] as int,
    );
  }

  @override
  void write(BinaryWriter writer, ColorData obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.r)
      ..writeByte(1)
      ..write(obj.g)
      ..writeByte(2)
      ..write(obj.b)
      ..writeByte(3)
      ..write(obj.a);
  }
}
