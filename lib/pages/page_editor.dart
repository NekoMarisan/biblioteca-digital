import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class PageEditor extends StatefulWidget {
  final int notebookIndex;
  final int pageIndex;

  PageEditor({required this.notebookIndex, required this.pageIndex});

  @override
  _PageEditorState createState() => _PageEditorState();
}

class _PageEditorState extends State<PageEditor> {
  final box = Hive.box('notebooks');
  late TextEditingController controller;

  @override
  void initState() {
    super.initState();
    final notebook = box.get('list')[widget.notebookIndex];
    final page = notebook['pages'][widget.pageIndex];
    controller = TextEditingController(text: page['content']);
  }

  void saveContent(String text) {
    final notebooks = box.get('list');
    notebooks[widget.notebookIndex]['pages'][widget.pageIndex]['content'] = text;
    box.put('list', notebooks);
  }

  @override
  Widget build(BuildContext context) {
    final notebook = box.get('list')[widget.notebookIndex];
    final page = notebook['pages'][widget.pageIndex];

    return Scaffold(
      appBar: AppBar(title: Text(page['title'])),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: TextField(
          controller: controller,
          onChanged: saveContent,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Escribe aquí tu texto...',
          ),
        ),
      ),
    );
  }
}
