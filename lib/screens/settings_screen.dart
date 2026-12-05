import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:provider/provider.dart';
import '../providers/novel_provider.dart';
import '../models/app_settings.dart';
import '../services/import_export_service.dart';
import 'scene_editor_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppSettings _settings;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _settings = AppSettings.defaultSettings();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NovelProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Settings'),
            actions: [
              IconButton(
                icon: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                onPressed: _isSaving ? null : _saveSettings,
                tooltip: 'Save settings',
              ),
            ],
          ),
          body: ListView(
            children: [
              // Theme section
              _buildSectionHeader('Appearance'),
              _buildThemeModeSelector(),
              const Divider(height: 1),
              _buildPrimaryColorPicker(),
              const Divider(height: 1),
              _buildAccentColorPicker(),
              const Divider(height: 1),
              _buildFontSizeSlider(),
              const Divider(height: 1),
              _buildDefaultFontFamily(),

              const SizedBox(height: 24),

              // Writing section
              _buildSectionHeader('Writing'),
              _buildMarkdownToggle(),
              const Divider(height: 1),
              _buildAutoSaveToggle(),
              const Divider(height: 1),
              _buildAutoSaveInterval(),
              const Divider(height: 1),
              _buildShowWordCountToggle(),

              const SizedBox(height: 24),

              // Import/Export section
              _buildSectionHeader('Import & Export'),
              _buildExportAllButton(),
              const Divider(height: 1),
              _buildImportButton(),
              const Divider(height: 1),
              _buildBackupInfo(),

              const SizedBox(height: 24),

              // About section
              _buildSectionHeader('About'),
              _buildAppInfo(),
              const Divider(height: 1),
              _buildPrivacyPolicy(),
              const Divider(height: 1),
              _buildTermsAndConditions(),

              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildThemeModeSelector() {
    return ListTile(
      leading: const Icon(Icons.color_lens),
      title: const Text('Theme Mode'),
      subtitle: const Text('Choose light, dark, or system theme'),
      trailing: DropdownButton<String>(
        value: _settings.themeMode,
        items: const [
          DropdownMenuItem(value: 'system', child: Text('System')),
          DropdownMenuItem(value: 'light', child: Text('Light')),
          DropdownMenuItem(value: 'dark', child: Text('Dark')),
        ],
        onChanged: (val) {
          if (val != null) {
            setState(() {
              _settings = AppSettings(
                themeMode: val,
                primaryColor: _settings.primaryColor,
                accentColor: _settings.accentColor,
                fontSize: _settings.fontSize,
                useMarkdownByDefault: _settings.useMarkdownByDefault,
                autoSave: _settings.autoSave,
                autoSaveInterval: _settings.autoSaveInterval,
                defaultFontFamily: _settings.defaultFontFamily,
                showWordCount: _settings.showWordCount,
                nightModeAuto: _settings.nightModeAuto,
              );
            });
          }
        },
      ),
    );
  }

  Widget _buildPrimaryColorPicker() {
    return ListTile(
      leading: const Icon(Icons.colorize, color: Colors.deepPurple),
      title: const Text('Primary Color'),
      subtitle: const Text('Main brand color'),
      trailing: GestureDetector(
        onTap: () => _showColorPicker('primary'),
        child: Container(
          width: 40,
          height: 24,
          decoration: BoxDecoration(
            color: Color.fromARGB(
              _settings.primaryColor.a,
              _settings.primaryColor.r,
              _settings.primaryColor.g,
              _settings.primaryColor.b,
            ),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey.shade300),
          ),
        ),
      ),
    );
  }

  Widget _buildAccentColorPicker() {
    return ListTile(
      leading: const Icon(Icons.colorize, color: Colors.teal),
      title: const Text('Accent Color'),
      subtitle: const Text('Secondary highlight color'),
      trailing: GestureDetector(
        onTap: () => _showColorPicker('accent'),
        child: Container(
          width: 40,
          height: 24,
          decoration: BoxDecoration(
            color: Color.fromARGB(
              _settings.accentColor.a,
              _settings.accentColor.r,
              _settings.accentColor.g,
              _settings.accentColor.b,
            ),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey.shade300),
          ),
        ),
      ),
    );
  }

  Widget _buildFontSizeSlider() {
    return ListTile(
      leading: const Icon(Icons.text_fields),
      title: const Text('Default Font Size'),
      subtitle: Text('${_settings.fontSize.round()} px'),
      trailing: SizedBox(
        width: 200,
        child: Slider(
          value: _settings.fontSize,
          min: 12,
          max: 24,
          divisions: 12,
          label: '${_settings.fontSize.round()} px',
          onChanged: (val) {
            setState(() {
              _settings = AppSettings(
                themeMode: _settings.themeMode,
                primaryColor: _settings.primaryColor,
                accentColor: _settings.accentColor,
                fontSize: val,
                useMarkdownByDefault: _settings.useMarkdownByDefault,
                autoSave: _settings.autoSave,
                autoSaveInterval: _settings.autoSaveInterval,
                defaultFontFamily: _settings.defaultFontFamily,
                showWordCount: _settings.showWordCount,
                nightModeAuto: _settings.nightModeAuto,
              );
            });
          },
        ),
      ),
    );
  }

  Widget _buildDefaultFontFamily() {
    return ListTile(
      leading: const Icon(Icons.font_download),
      title: const Text('Default Font'),
      subtitle: const Text('Choose the default writing font'),
      trailing: const DropdownButton<String>(
        value: 'System',
        items: [
          DropdownMenuItem(value: 'System', child: Text('System Default')),
          DropdownMenuItem(value: 'Serif', child: Text('Serif')),
          DropdownMenuItem(value: 'Monospace', child: Text('Monospace')),
        ],
        onChanged: null, // Placeholder - extend as needed
      ),
    );
  }

  Widget _buildMarkdownToggle() {
    return SwitchListTile(
      secondary: const Icon(Icons.text_fields),
      title: const Text('Use Markdown by Default'),
      subtitle: const Text('New text blocks start in Markdown mode'),
      value: _settings.useMarkdownByDefault,
      onChanged: (val) {
        setState(() {
          _settings = AppSettings(
            themeMode: _settings.themeMode,
            primaryColor: _settings.primaryColor,
            accentColor: _settings.accentColor,
            fontSize: _settings.fontSize,
            useMarkdownByDefault: val,
            autoSave: _settings.autoSave,
            autoSaveInterval: _settings.autoSaveInterval,
            defaultFontFamily: _settings.defaultFontFamily,
            showWordCount: _settings.showWordCount,
            nightModeAuto: _settings.nightModeAuto,
          );
        });
      },
    );
  }

  Widget _buildAutoSaveToggle() {
    return SwitchListTile(
      secondary: const Icon(Icons.save),
      title: const Text('Auto Save'),
      subtitle: const Text('Automatically save changes'),
      value: _settings.autoSave,
      onChanged: (val) {
        setState(() {
          _settings = AppSettings(
            themeMode: _settings.themeMode,
            primaryColor: _settings.primaryColor,
            accentColor: _settings.accentColor,
            fontSize: _settings.fontSize,
            useMarkdownByDefault: _settings.useMarkdownByDefault,
            autoSave: val,
            autoSaveInterval: _settings.autoSaveInterval,
            defaultFontFamily: _settings.defaultFontFamily,
            showWordCount: _settings.showWordCount,
            nightModeAuto: _settings.nightModeAuto,
          );
        });
      },
    );
  }

  Widget _buildAutoSaveInterval() {
    if (!_settings.autoSave) return const SizedBox.shrink();
    return ListTile(
      leading: const Icon(Icons.timer),
      title: const Text('Auto Save Interval'),
      subtitle: Text('Save every ${_settings.autoSaveInterval} seconds'),
      trailing: DropdownButton<int>(
        value: _settings.autoSaveInterval,
        items: const [
          DropdownMenuItem(value: 10, child: Text('10s')),
          DropdownMenuItem(value: 30, child: Text('30s')),
          DropdownMenuItem(value: 60, child: Text('1 min')),
          DropdownMenuItem(value: 300, child: Text('5 min')),
        ],
        onChanged: (val) {
          if (val != null) {
            setState(() {
              _settings = AppSettings(
                themeMode: _settings.themeMode,
                primaryColor: _settings.primaryColor,
                accentColor: _settings.accentColor,
                fontSize: _settings.fontSize,
                useMarkdownByDefault: _settings.useMarkdownByDefault,
                autoSave: _settings.autoSave,
                autoSaveInterval: val,
                defaultFontFamily: _settings.defaultFontFamily,
                showWordCount: _settings.showWordCount,
                nightModeAuto: _settings.nightModeAuto,
              );
            });
          }
        },
      ),
    );
  }

  Widget _buildShowWordCountToggle() {
    return SwitchListTile(
      secondary: const Icon(Icons.format_list_numbered),
      title: const Text('Show Word Count'),
      value: _settings.showWordCount,
      onChanged: (val) {
        setState(() {
          _settings = AppSettings(
            themeMode: _settings.themeMode,
            primaryColor: _settings.primaryColor,
            accentColor: _settings.accentColor,
            fontSize: _settings.fontSize,
            useMarkdownByDefault: _settings.useMarkdownByDefault,
            autoSave: _settings.autoSave,
            autoSaveInterval: _settings.autoSaveInterval,
            defaultFontFamily: _settings.defaultFontFamily,
            showWordCount: val,
            nightModeAuto: _settings.nightModeAuto,
          );
        });
      },
    );
  }

  Widget _buildExportAllButton() {
    return ListTile(
      leading: const Icon(Icons.cloud_download, color: Colors.green),
      title: const Text('Export All Novels'),
      subtitle: const Text('Create a backup of all your novels'),
      trailing: const Icon(Icons.chevron_right),
      onTap: _exportAllNovels,
    );
  }

  Widget _buildImportButton() {
    return ListTile(
      leading: const Icon(Icons.cloud_upload, color: Colors.blue),
      title: const Text('Import Novel'),
      subtitle: const Text('Import from .novelist, .json, or .nov file'),
      trailing: const Icon(Icons.chevron_right),
      onTap: _importNovel,
    );
  }

  Widget _buildBackupInfo() {
    return ListTile(
      leading: const Icon(Icons.info_outline),
      title: const Text('Backup Location'),
      subtitle: const Text('Exports are saved to app documents directory'),
      trailing: const Icon(Icons.chevron_right),
      onTap: _showExportFiles,
    );
  }

  Widget _buildAppInfo() {
    return ListTile(
      leading: const Icon(Icons.info),
      title: const Text('Version'),
      subtitle: const Text('Novelist 1.19 (Build 250)'),
    );
  }

  Widget _buildPrivacyPolicy() {
    return ListTile(
      leading: const Icon(Icons.privacy_tip),
      title: const Text('Privacy Policy'),
      trailing: const Icon(Icons.chevron_right),
      onTap: _openPrivacyPolicy,
    );
  }

  Widget _buildTermsAndConditions() {
    return ListTile(
      leading: const Icon(Icons.description),
      title: const Text('Terms and Conditions'),
      trailing: const Icon(Icons.chevron_right),
      onTap: _openTerms,
    );
  }

  void _showColorPicker(String type) {
    Color pickerColor = type == 'primary'
        ? Color.fromARGB(
            _settings.primaryColor.a,
            _settings.primaryColor.r,
            _settings.primaryColor.g,
            _settings.primaryColor.b,
          )
        : Color.fromARGB(
            _settings.accentColor.a,
            _settings.accentColor.r,
            _settings.accentColor.g,
            _settings.accentColor.b,
          );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Pick ${type == 'primary' ? 'Primary' : 'Accent'} Color'),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: pickerColor,
            onColorChanged: (color) {
              pickerColor = color;
            },
            displayThumbColor: true,
            showLabel: true,
            paletteType: PaletteType.hslWithHueAndValue,
            pickerAreaHeightPercent: 0.8,
            enableAlpha: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                final colorData = ColorData(
                  pickerColor.red,
                  pickerColor.green,
                  pickerColor.blue,
                  pickerColor.alpha,
                );
                if (type == 'primary') {
                  _settings = AppSettings(
                    themeMode: _settings.themeMode,
                    primaryColor: colorData,
                    accentColor: _settings.accentColor,
                    fontSize: _settings.fontSize,
                    useMarkdownByDefault: _settings.useMarkdownByDefault,
                    autoSave: _settings.autoSave,
                    autoSaveInterval: _settings.autoSaveInterval,
                    defaultFontFamily: _settings.defaultFontFamily,
                    showWordCount: _settings.showWordCount,
                    nightModeAuto: _settings.nightModeAuto,
                  );
                } else {
                  _settings = AppSettings(
                    themeMode: _settings.themeMode,
                    primaryColor: _settings.primaryColor,
                    accentColor: colorData,
                    fontSize: _settings.fontSize,
                    useMarkdownByDefault: _settings.useMarkdownByDefault,
                    autoSave: _settings.autoSave,
                    autoSaveInterval: _settings.autoSaveInterval,
                    defaultFontFamily: _settings.defaultFontFamily,
                    showWordCount: _settings.showWordCount,
                    nightModeAuto: _settings.nightModeAuto,
                  );
                }
              });
            },
            child: const Text('Select'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);
    try {
      // Save settings to Hive
      await Hive.box('settings').put('app_settings', _settings);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings saved')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _exportAllNovels() async {
    try {
      final file = await ImportExportService.exportAllNovels();
      await ImportExportService.shareAllNovels();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup exported: ${file.path}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  Future<void> _importNovel() async {
    try {
      final novel = await ImportExportService.pickAndImportNovel();
      if (novel == null) return; // User cancelled

      final provider = context.read<NovelProvider>();
      await provider.createNovelFromImport(novel);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Imported: ${novel.title}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import failed: $e')),
        );
      }
    }
  }

  Future<void> _showExportFiles() async {
    try {
      final files = await ImportExportService.listExportFiles();
      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Export Files'),
          content: files.isEmpty
              ? const Text('No export files found')
              : SizedBox(
                  width: double.maxFinite,
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: files.length,
                    itemBuilder: (context, index) {
                      final file = files[index];
                      return ListTile(
                        leading: const Icon(Icons.insert_drive_file),
                        title: Text(file.path.split('/').last),
                        subtitle: Text(
                          '${(file.length() / 1024).toStringAsFixed(1)} KB',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await ImportExportService.deleteExportFile(file);
                            if (mounted) setState(() {});
                          },
                        ),
                      );
                    },
                  ),
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to list files: $e')),
        );
      }
    }
  }

  void _openPrivacyPolicy() {
    // Load from assets
    // In a real app, this would open the HTML from assets
    showDialog(
      context: context,
      builder: (context) => const AlertDialog(
        title: Text('Privacy Policy'),
        content: Text('Privacy policy content loaded from assets/privacy_policy.html'),
      ),
    );
  }

  void _openTerms() {
    showDialog(
      context: context,
      builder: (context) => const AlertDialog(
        title: Text('Terms and Conditions'),
        content: Text('Terms content loaded from assets/terms_and_conditions.html'),
      ),
    );
  }
}
