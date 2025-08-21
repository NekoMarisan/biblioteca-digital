import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'page_editor.dart';

class NotebookPage extends StatefulWidget {
  final int index;
  NotebookPage(this.index);

  @override
  State<NotebookPage> createState() => _NotebookPageState();
}

class _NotebookPageState extends State<NotebookPage> {
  final box = Hive.box('notebooks');

  void addPage() async {
    final titleController = TextEditingController();

    final title = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Título de la hoja'),
        content: TextField(controller: titleController),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, titleController.text), child: Text('Crear')),
        ],
      ),
    );

    if (title != null && title.trim().isNotEmpty) {
      final notebooks = box.get('list');
      notebooks[widget.index]['pages'].add({
        'title': title,
        'content': '',
      });
      await box.put('list', notebooks);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final notebook = box.get('list')[widget.index];
    final pages = notebook['pages'] as List;

    return Scaffold(
      appBar: AppBar(
        title: Text(notebook['title']),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: addPage,
            tooltip: 'Nueva hoja',
          )
        ],
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(12),
        itemCount: pages.length,
        itemBuilder: (context, i) {
          final page = pages[i];
          return GestureDetector(
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PageEditor(
          notebookIndex: widget.index,
          pageIndex: i,
        ),
      ),
    ).then((_) => setState(() {}));
  },
  onLongPress: () async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('¿Eliminar hoja?'),
        content: Text('Esta acción no se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text('Eliminar')),
        ],
      ),
    );

    if (confirm == true) {
      final notebooks = box.get('list');
      notebooks[widget.index]['pages'].removeAt(i);
      box.put('list', notebooks);
      setState(() {});
    }
  },
  child: Card(
              color: Colors.grey[900],
              margin: EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      page['title'],
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    SizedBox(height: 8),
                    Text(
                      (page['content'] as String).trim().isEmpty
                          ? "Sin contenido aún..."
                          : (page['content'] as String).split('\n').first,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white70, fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
