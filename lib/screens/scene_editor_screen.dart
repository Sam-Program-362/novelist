import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import '../providers/novel_provider.dart';
import '../models/novel.dart';
import '../models/scene.dart';
import '../models/text_block.dart';

class SceneEditorScreen extends StatefulWidget {
  final String novelId;
  final Scene scene;

  const SceneEditorScreen({super.key, required this.novelId, required this.scene});

  @override
  State<SceneEditorScreen> createState() => _SceneEditorScreenState();
}

class _SceneEditorScreenState extends State<SceneEditorScreen> {
  late List<TextBlock> _blocks;
  int _editingBlockIndex = -1;
  final TextEditingController _editController = TextEditingController();
  bool _useMarkdown = true;
  bool _hasUnsavedChanges = false;

  @override
  void initState() {
    super.initState();
    _blocks = List<TextBlock>.from(widget.scene.textBlocks);
  }

  @override
  void dispose() {
    _editController.dispose();
    super.dispose();
  }

  void _startEditing(int index) {
    setState(() {
      _editingBlockIndex = index;
      _useMarkdown = _blocks[index].isMarkdown;
      _editController.text = _blocks[index].text;
    });
  }

  void _stopEditing() {
    setState(() {
      _editingBlockIndex = -1;
      _editController.clear();
    });
  }

  void _saveBlock() {
    if (_editingBlockIndex == -1) return;

    final updatedBlock = TextBlock(
      id: _blocks[_editingBlockIndex].id,
      type: _blocks[_editingBlockIndex].type,
      text: _editController.text,
      align: _blocks[_editingBlockIndex].align,
      isMarkdown: _useMarkdown,
      spans: _blocks[_editingBlockIndex].spans,
      embeds: _blocks[_editingBlockIndex].embeds,
    );

    setState(() {
      _blocks[_editingBlockIndex] = updatedBlock;
      _editingBlockIndex = -1;
      _editController.clear();
      _hasUnsavedChanges = true;
    });
  }

  void _addBlock() {
    final block = TextBlock(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: 'text',
      text: '',
      align: 'left',
      isMarkdown: _useMarkdown,
    );

    setState(() {
      _blocks.add(block);
      _editingBlockIndex = _blocks.length - 1;
      _useMarkdown = block.isMarkdown;
      _editController.text = '';
      _hasUnsavedChanges = true;
    });
  }

  void _deleteBlock(int index) {
    setState(() {
      _blocks.removeAt(index);
      if (_editingBlockIndex == index) {
        _editingBlockIndex = -1;
        _editController.clear();
      } else if (_editingBlockIndex > index) {
        _editingBlockIndex--;
      }
      _hasUnsavedChanges = true;
    });
  }

  Future<void> _saveScene() async {
    final provider = context.read<NovelProvider>();
    final updatedScene = Scene(
      id: widget.scene.id,
      title: widget.scene.title,
      synopsis: widget.scene.synopsis,
      textBlocks: _blocks,
      status: widget.scene.status,
      ranking: widget.scene.ranking,
      createdAt: widget.scene.createdAt,
      updatedAt: DateTime.now(),
    );
    await provider.updateScene(widget.novelId, widget.scene.id, updatedScene);
    if (mounted) {
      setState(() => _hasUnsavedChanges = false);
    }
  }

  Future<void> _onWillPop() async {
    if (_hasUnsavedChanges) {
      await _saveScene();
    }
    return true;
  }

  Widget _buildBlockEditor(int index, TextBlock block) {
    final isEditing = _editingBlockIndex == index;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Block header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).dividerColor.withOpacity(0.3),
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  block.isMarkdown ? Icons.text_fields : Icons.text_snippet,
                  size: 16,
                  color: Colors.deepPurple,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Block ${index + 1}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
                Switch(
                  value: block.isMarkdown,
                  onChanged: (_) {
                    setState(() {
                      _blocks[index] = TextBlock(
                        id: block.id,
                        type: block.type,
                        text: block.text,
                        align: block.align,
                        isMarkdown: !block.isMarkdown,
                        spans: block.spans,
                        embeds: block.embeds,
                      );
                      _hasUnsavedChanges = true;
                    });
                  },
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                  onPressed: () => _deleteBlock(index),
                  tooltip: 'Delete block',
                ),
              ],
            ),
          ),

          // Content area
          if (isEditing)
            _buildEditingArea(index, block)
          else
            _buildViewArea(block),
        ],
      ),
    );
  }

  Widget _buildEditingArea(int index, TextBlock block) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _editController,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    hintText: 'Write your text here...',
                    border: OutlineInputBorder(),
                  ),
                  autofocus: true,
                ),
              ),
              const SizedBox(width: 8),
              Switch(
                value: _useMarkdown,
                onChanged: (val) => setState(() => _useMarkdown = val),
              ),
              const Text('Markdown', style: TextStyle(fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => setState(() => _editingBlockIndex = -1),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _saveBlock,
                child: const Text('Save'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildViewArea(TextBlock block) {
    final blockIndex = _blocks.indexOf(block);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: InkWell(
        onTap: () => _startEditing(blockIndex),
        child: block.isMarkdown
            ? MarkdownBody(
                data: block.text,
                styleSheet: MarkdownStyleSheet(
                  p: const TextStyle(fontSize: 16, height: 1.6),
                  h1: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                  h2: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                  h3: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  strong: const TextStyle(fontWeight: FontWeight.bold),
                  em: const TextStyle(fontStyle: FontStyle.italic),
                  code: const TextStyle(
                    fontFamily: 'monospace',
                    backgroundColor: Colors.grey.shade100,
                  ),
                  codeblockPadding: const EdgeInsets.all(16),
                  listBullet: const TextStyle(fontSize: 16),
                  listIndent: const TextStyle(fontSize: 16),
                ),
                onTapLink: (text, href, title) {
                  // Handle link taps
                },
              )
            : Text(
                block.text,
                style: const TextStyle(fontSize: 16, height: 1.6),
                textAlign: block.align == 'center'
                    ? TextAlign.center
                    : block.align == 'right'
                        ? TextAlign.right
                        : TextAlign.left,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.scene.title),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _addBlock,
              tooltip: 'Add text block',
            ),
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: () async {
                await _saveScene();
                if (mounted) Navigator.pop(context);
              },
              tooltip: 'Save and exit',
            ),
          ],
        ),
        body: Consumer<NovelProvider>(
          builder: (context, provider, child) {
            return Column(
              children: [
                // Scene info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceVariant,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.scene.synopsis.isNotEmpty
                            ? widget.scene.synopsis
                            : 'No synopsis',
                        style: const TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Chip(
                            label: Text(widget.scene.status.toUpperCase()),
                            backgroundColor: widget.scene.status == 'done'
                                ? Colors.green.shade100
                                : Colors.blue.shade100,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${_blocks.length} blocks',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          if (_hasUnsavedChanges) ...[
                            const SizedBox(width: 12),
                            const Icon(Icons.sync, size: 16, color: Colors.orange),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),

                // Blocks list
                Expanded(
                  child: _blocks.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.edit_note, size: 64, color: Colors.grey),
                              SizedBox(height: 16),
                              Text(
                                'No content yet. Tap + to add a text block.',
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _blocks.length,
                          itemBuilder: (context, index) =>
                              _buildBlockEditor(index, _blocks[index]),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
