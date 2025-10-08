import 'package:flutter/material.dart';
import 'package:flutter_quill_notion_pack/flutter_quill_notion_pack.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Flutter Quill Notion Pack', theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue), useMaterial3: true), home: const NotionDemoPage());
  }
}

class NotionDemoPage extends StatefulWidget {
  const NotionDemoPage({super.key});

  @override
  State<NotionDemoPage> createState() => _NotionDemoPageState();
}

class _NotionDemoPageState extends State<NotionDemoPage> {
  NotionPage? _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPage = NotionPage(title: 'Bem-vindo ao Editor Notion-style');
  }

  void _onPageChanged(NotionPage page) {
    setState(() {
      _currentPage = page;
    });
  }

  void _showInstructions() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Como usar'),
            content: const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('• Digite "/" para abrir o seletor de blocos'),
                Text('• Use ↑↓ para navegar no seletor'),
                Text('• Pressione Enter para selecionar um bloco'),
                Text('• Passe o mouse sobre blocos para ver o ícone de arrastar'),
                Text('• Delete todo o texto de um bloco para removê-lo'),
                Text('• Clique no botão + para adicionar o primeiro bloco'),
              ],
            ),
            actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK'))],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Notion-style Editor'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.help_outline), onPressed: _showInstructions, tooltip: 'Instruções'),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Página salva!')));
            },
            tooltip: 'Salvar',
          ),
        ],
      ),
      body: _currentPage != null ? NotionEditor(page: _currentPage, onPageChanged: _onPageChanged) : const Center(child: CircularProgressIndicator()),
    );
  }
}
