import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';
import 'notebook_page.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final box = Hive.box('notebooks');
    bool selectionMode = false;
    Set<int> selectedIndexes = {};

  void addNotebook() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      final title = await showDialog<String>(
        context: context,
        builder: (context) {
          final controller = TextEditingController();
          return AlertDialog(
            title: Text('Nombre del cuaderno'),
            content: TextField(controller: controller),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancelar')),
              TextButton(onPressed: () => Navigator.pop(context, controller.text), child: Text('Guardar')),
            ],
          );
        },
      );

      if (title != null && title.isNotEmpty) {
        final notebooks = box.get('list', defaultValue: []) as List;
        //notebooks.add({'title': title, 'image': picked.path, 'notes': ''});
        notebooks.add({'title': title, 'image': picked.path, 'pages': []});
        box.put('list', notebooks);
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final notebooks = box.get('list', defaultValue: []) as List;

    return Scaffold(
      appBar: AppBar(
  title: Text(selectionMode ? 'Selecciona cuadernos' : 'Todos los cuadernos'),
  backgroundColor: Colors.deepPurple,
  foregroundColor: Colors.white,
  actions: [
    if (!selectionMode)
      IconButton(
        icon: Icon(Icons.delete),
        tooltip: 'Eliminar cuadernos',
        onPressed: () {
          setState(() {
            selectionMode = true;
            selectedIndexes.clear();
          });
        },
      ),
    if (selectionMode)
      IconButton(
        icon: Icon(Icons.check),
        tooltip: 'Confirmar eliminación',
        onPressed: () async {
          if (selectedIndexes.isEmpty) return;

          final confirm = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              title: Text('¿Eliminar seleccionados?'),
              content: Text('Se eliminarán ${selectedIndexes.length} cuadernos.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text('Cancelar')),
                TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text('Eliminar')),
              ],
            ),
          );

          if (confirm == true) {
            final notebooks = List.from(box.get('list', defaultValue: []));
            selectedIndexes.toList()
              ..sort((a, b) => b.compareTo(a))
              ..forEach((i) => notebooks.removeAt(i));
            await box.put('list', notebooks);
          }

          setState(() {
            selectionMode = false;
            selectedIndexes.clear();
          });
        },
      )
  ],
),
),
},
},