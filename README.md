# Novelist - Novel Writing App with Markdown Support

A Flutter-based novel writing application with Markdown support for scenes and text blocks.

## Features

- **Multiple novels** - Create and manage multiple novel projects
- **Scenes** - Organize each novel into scenes with titles and synopses
- **Markdown writing** - Each text block can be written in Markdown or plain text
- **Rich text rendering** - Markdown blocks render with proper formatting (bold, italic, headers, lists, code)
- **Block-based editing** - Write scene content as individual text blocks
- **Local storage** - All data stored locally using Hive database
- **Import/Export** - Export novels to `.novelist`/`.json`, import from `.novelist`, `.json`, or `.nov` files
- **Share** - Share novels via Android share sheet
- **Settings** - Theme mode (light/dark/system), primary/accent colors, font size, auto-save, Markdown default
- **Export ready** - Built with clean architecture for easy extension

## Markdown Support

Each text block in a scene can toggle between:
- **Plain text** - Simple text entry
- **Markdown** - Full Markdown rendering with:
  - Headers (`#`, `##`, `###`)
  - Bold (`**text**`) and italic (`*text*`)
  - Lists (`- item`, `1. item`)
  - Code blocks (```code```)
  - Links (`[text](url)`)
  - Blockquotes (`> text`)

## Import / Export

| Format | Description |
|--------|-------------|
| `.novelist` | Native Novelist export format (JSON) |
| `.json` | Standard JSON import/export |
| `.nov` | Original Novelist sample format |

### Export
- **Single novel**: Exports one novel with all its scenes and text blocks
- **All novels**: Creates a complete backup bundle of every novel

### Import
- Uses Android system file picker
- Supports `.novelist`, `.json`, and `.nov` extensions
- Imported novels get a new ID to avoid conflicts

## Project Structure

```
lib/
  main.dart                 # App entry point
  models/
    text_block.dart         # Text block with Markdown support
    text_block.g.dart       # Hive type adapter
    scene.dart              # Scene model with text blocks
    scene.g.dart            # Hive type adapter
    novel.dart              # Novel model with scenes
    novel.g.dart            # Hive type adapter
    app_settings.dart       # App settings (theme, colors, etc.)
    app_settings.g.dart     # Hive type adapter
  providers/
    novel_provider.dart     # State management (novels, import)
  screens/
    novel_list_screen.dart  # List of all novels + settings access
    novel_editor_screen.dart # Novel detail with scenes
    scene_editor_screen.dart # Scene editor with Markdown writing
    settings_screen.dart    # App settings + import/export
  services/
    import_export_service.dart  # Import/export logic + file picker
  widgets/
    # Custom widgets
  services/
    # Data services
```

## Getting Started

### Prerequisites

- Flutter SDK 3.10.0 or higher
- Android SDK (for building APK)

### Local Development

```bash
# Clone the repository
git clone <your-repo-url>
cd novelist-repo/flutter_app

# Get dependencies
flutter pub get

# Run on device/emulator
flutter run

# Analyze code
flutter analyze

# Build release APK
flutter build apk --release --split-per-abi
```

### GitHub Actions CI/CD

Push to `main` or `master` branch to trigger automatic APK builds. The APK artifact will be available in the Actions tab.

1. Push your code to GitHub
2. Go to **Actions** tab in your repository
3. Select **Build Novelist APK** workflow
4. Download the APK artifact from the completed run

### local.properties

Create `android/local.properties` with your Flutter SDK path:

```properties
flutter.sdk=/path/to/flutter
flutterVersionCode=250
flutterVersionName=1.19
```

## Assets

All original assets from the Novelist APK are included:
- Images: logos, illustrations, backgrounds
- JSON: FAQs in 12 languages, novel templates
- HTML: Privacy policy, terms, quickstart guides
- Fonts: Material Icons

## License

MIT
