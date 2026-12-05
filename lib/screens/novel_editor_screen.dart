import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/novel_provider.dart';
import '../models/novel.dart';
import '../models/scene.dart';
import 'scene_editor_screen.dart';
import 'settings_screen.dart';

class NovelEditorScreen extends StatelessWidget {
  final String novelId;

  const NovelEditorScreen({super.key, required this.novelId});

  @override
  Widget build(BuildContext context) {
    return Consumer<NovelProvider>(
      builder: (context, provider, child) {
        final novel = provider.getNovel(novelId);
        if (novel == null) {
          return const Scaffold(
            body: Center(child: Text('Novel not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(novel.title),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_circle),
                onPressed: () => _addSceneDialog(context, provider, novel),
                tooltip: 'New Scene',
              ),
              IconButton(
                icon: const Icon(Icons.share),
                onPressed: () {
                  // Share this novel - trigger import/export service
                },
                tooltip: 'Share novel',
              ),
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
                tooltip: 'Settings',
              ),
            ],
          ),
          body: novel.scenes.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.edit_note, size: 80, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No scenes yet'),
                      Text(
                        'Tap + to add your first scene',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: novel.scenes.length,
                  itemBuilder: (context, index) {
                    final scene = novel.scenes[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.deepPurple.shade100,
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.deepPurple,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          scene.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (scene.synopsis.isNotEmpty)
                              Text(
                                scene.synopsis,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            const SizedBox(height: 4),
                            Text(
                              '${scene.textBlocks.length} blocks • ${scene.status}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => SceneEditorScreen(
                                novelId: novelId,
                                scene: scene,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  void _addSceneDialog(BuildContext context, NovelProvider provider, Novel novel) {
    final titleController = TextEditingController();
    final synopsisController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Scene'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(hintText: 'Scene title'),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: synopsisController,
              decoration: const InputDecoration(hintText: 'Synopsis (optional)'),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.isNotEmpty) {
                final scene = Scene(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleController.text,
                  synopsis: synopsisController.text,
                  textBlocks: [
                    provider.createTextBlock('Start writing your scene here...'),
                  ],
                );
                await provider.addScene(novelId, scene);
                Navigator.pop(context);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
