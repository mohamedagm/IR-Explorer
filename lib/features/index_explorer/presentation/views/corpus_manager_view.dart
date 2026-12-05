import 'dart:io' as io;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:docx_to_text/docx_to_text.dart';
import 'package:ir_explorer/core/ir/corpus_manager.dart';
import 'package:ir_explorer/core/widgets/section_header.dart';
import 'package:flutter_animate/flutter_animate.dart';

class CorpusManagerView extends StatefulWidget {
  const CorpusManagerView({super.key});

  @override
  State<CorpusManagerView> createState() => _CorpusManagerViewState();
}

class _CorpusManagerViewState extends State<CorpusManagerView> {
  final TextEditingController _textController = TextEditingController();
  bool _isProcessing = false;

  Future<void> _pickFile() async {
    // In file_picker 11.x, .platform was removed. Use direct static methods.
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['txt', 'docx'],
      );

      if (result != null) {
        if (!mounted) return;
        setState(() => _isProcessing = true);
        
        final path = result.files.single.path;
        if (path == null) throw Exception('File path not available');
        
        final file = io.File(path);
        String content = '';

        if (result.files.single.extension == 'docx') {
          content = docxToText(await file.readAsBytes());
        } else {
          content = await file.readAsString();
        }

        if (content.trim().isNotEmpty) {
          await CorpusManager.instance.addDocument(content);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Document added successfully!')),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showAddManualDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text(
          'Add Document Manually',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: _textController,
          maxLines: 10,
          style: const TextStyle(color: Colors.white70),
          decoration: const InputDecoration(
            hintText: 'Enter document text...',
            hintStyle: TextStyle(color: Colors.white38),
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_textController.text.trim().isNotEmpty) {
                await CorpusManager.instance.addDocument(_textController.text);
                _textController.clear();
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1E),
      appBar: AppBar(
        title: const Text('Knowledge Base Manager'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.restore_rounded),
            onPressed: () => CorpusManager.instance.resetToDefault(),
            tooltip: 'Reset to Defaults',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    label: 'Manual Add',
                    icon: Icons.edit_note_rounded,
                    color: Colors.blueAccent,
                    onTap: _showAddManualDialog,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionButton(
                    label: 'File Import',
                    icon: Icons.upload_file_rounded,
                    color: Colors.purpleAccent,
                    onTap: _pickFile,
                    loading: _isProcessing,
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader(title: 'Active Corpus Documents'),
          Expanded(
            child: ValueListenableBuilder<Map<int, String>>(
              valueListenable: CorpusManager.instance.corpusNotifier,
              builder: (context, corpus, _) {
                final ids = corpus.keys.toList()
                  ..sort((a, b) => b.compareTo(a));

                if (ids.isEmpty) {
                  return const Center(
                    child: Text('Corpus is empty', style: TextStyle(color: Colors.white38)),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: ids.length,
                  itemBuilder: (context, index) {
                    final id = ids[index];
                    final content = corpus[id]!;

                    return Card(
                      color: Colors.white.withValues(alpha: 0.05),
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.description_rounded, color: Colors.white30, size: 32),
                        title: Text(
                          'Document #$id',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white70,
                          ),
                        ),
                        subtitle: Text(
                          content,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 12,
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.redAccent,
                          ),
                          onPressed: () =>
                              CorpusManager.instance.removeDocument(id),
                        ),
                      ),
                    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.05);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool loading;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: loading ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            if (loading)
              const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2))
            else
              Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
