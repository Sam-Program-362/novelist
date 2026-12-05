import 'package:hive/hive.dart';

part 'app_settings.g.dart';

@HiveType(typeId: 5)
class AppSettings extends HiveObject {
  @HiveField(0)
  String themeMode; // 'system', 'light', 'dark'

  @HiveField(1)
  ColorData primaryColor;

  @HiveField(2)
  ColorData accentColor;

  @HiveField(3)
  double fontSize;

  @HiveField(4)
  bool useMarkdownByDefault;

  @HiveField(5)
  bool autoSave;

  @HiveField(6)
  int autoSaveInterval; // seconds

  @HiveField(7)
  String defaultFontFamily;

  @HiveField(8)
  bool showWordCount;

  @HiveField(9)
  bool nightModeAuto;

  AppSettings({
    this.themeMode = 'system',
    this.primaryColor = const ColorData(98, 0, 238), // deep purple
    this.accentColor = const ColorData(3, 218, 197), // teal
    this.fontSize = 16.0,
    this.useMarkdownByDefault = true,
    this.autoSave = true,
    this.autoSaveInterval = 30,
    this.defaultFontFamily = 'System',
    this.showWordCount = true,
    this.nightModeAuto = false,
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      themeMode: json['themeMode'] ?? 'system',
      primaryColor: ColorData.fromJson(json['primaryColor'] ?? {}),
      accentColor: ColorData.fromJson(json['accentColor'] ?? {}),
      fontSize: (json['fontSize'] ?? 16.0).toDouble(),
      useMarkdownByDefault: json['useMarkdownByDefault'] ?? true,
      autoSave: json['autoSave'] ?? true,
      autoSaveInterval: json['autoSaveInterval'] ?? 30,
      defaultFontFamily: json['defaultFontFamily'] ?? 'System',
      showWordCount: json['showWordCount'] ?? true,
      nightModeAuto: json['nightModeAuto'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode,
      'primaryColor': primaryColor.toJson(),
      'accentColor': accentColor.toJson(),
      'fontSize': fontSize,
      'useMarkdownByDefault': useMarkdownByDefault,
      'autoSave': autoSave,
      'autoSaveInterval': autoSaveInterval,
      'defaultFontFamily': defaultFontFamily,
      'showWordCount': showWordCount,
      'nightModeAuto': nightModeAuto,
    };
  }

  /// Get the Material ColorSwatch-like Color from stored data
  int get primaryColorValue => primaryColor.toArgb();
  int get accentColorValue => accentColor.toArgb();

  static AppSettings defaultSettings() => const AppSettings();
}

@HiveType(typeId: 6)
class ColorData extends HiveObject {
  @HiveField(0)
  final int r;

  @HiveField(1)
  final int g;

  @HiveField(2)
  final int b;

  @HiveField(3)
  final int a;

  const ColorData(this.r, this.g, this.b, [this.a = 255]);

  factory ColorData.fromJson(Map<String, dynamic> json) {
    return ColorData(
      json['r'] ?? 98,
      json['g'] ?? 0,
      json['b'] ?? 238,
      json['a'] ?? 255,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'r': r,
      'g': g,
      'b': b,
      'a': a,
    };
  }

  int toArgb() {
    return (a << 24) | (r << 16) | (g << 8) | b;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ColorData &&
          runtimeType == other.runtimeType &&
          r == other.r &&
          g == other.g &&
          b == other.b &&
          a == other.a;

  @override
  int get hashCode => Object.hash(r, g, b, a);
}
