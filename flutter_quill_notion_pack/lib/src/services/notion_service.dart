import 'package:flutter/foundation.dart';
import 'package:flutter_quill/flutter_quill.dart';
import '../models/notion_block.dart';

class NotionService extends ChangeNotifier {
  static final NotionService _instance = NotionService._internal();
  factory NotionService() => _instance;
  NotionService._internal();

  final List<NotionPage> _pages = [];
  NotionPage? _currentPage;

  List<NotionPage> get pages => List.unmodifiable(_pages);
  NotionPage? get currentPage => _currentPage;

  void createPage(String title) {
    final page = NotionPage(title: title);
    _pages.add(page);
    _currentPage = page;

    // Adicionar um bloco vazio inicial se não houver blocos
    if (_currentPage!.blocks.isEmpty) {
      addBlock(NotionBlockType.text);
    }

    notifyListeners();
  }

  void setCurrentPage(String pageId) {
    _currentPage = _pages.firstWhere((page) => page.id == pageId);
    notifyListeners();
  }

  void setCurrentPageDirect(NotionPage page) {
    _currentPage = page;
    notifyListeners();
  }

  String? addBlock(NotionBlockType type, {int? index}) {
    if (_currentPage == null) return null;

    final controller = QuillController.basic();
    final block = NotionBlock(type: type, controller: controller);

    final blocks = List<NotionBlock>.from(_currentPage!.blocks);
    if (index != null && index < blocks.length) {
      blocks.insert(index, block);
    } else {
      blocks.add(block);
    }

    _currentPage = _currentPage!.copyWith(blocks: blocks);
    _updatePage(_currentPage!);
    notifyListeners();

    return block.id;
  }

  void removeBlock(String blockId) {
    if (_currentPage == null) return;

    final blocks = _currentPage!.blocks.where((block) => block.id != blockId).toList();

    // Garantir que sempre tenha pelo menos um bloco vazio
    if (blocks.isEmpty) {
      final controller = QuillController.basic();
      final newBlock = NotionBlock(type: NotionBlockType.text, controller: controller);
      blocks.add(newBlock);
    }

    _currentPage = _currentPage!.copyWith(blocks: blocks);
    _updatePage(_currentPage!);
    notifyListeners();
  }

  void moveBlock(String blockId, int newIndex) {
    if (_currentPage == null) return;

    final blocks = List<NotionBlock>.from(_currentPage!.blocks);
    final blockIndex = blocks.indexWhere((block) => block.id == blockId);

    if (blockIndex == -1) return;

    final block = blocks.removeAt(blockIndex);
    blocks.insert(newIndex, block);

    _currentPage = _currentPage!.copyWith(blocks: blocks);
    _updatePage(_currentPage!);
    notifyListeners();
  }

  void updateBlock(String blockId, NotionBlock updatedBlock) {
    if (_currentPage == null) return;

    final blocks =
        _currentPage!.blocks.map((block) {
          if (block.id == blockId) {
            return updatedBlock;
          }
          return block;
        }).toList();

    _currentPage = _currentPage!.copyWith(blocks: blocks);
    _updatePage(_currentPage!);

    // Se o bloco atualizado tem conteúdo e é o último bloco, adicionar um novo bloco vazio
    final lastBlock = blocks.isNotEmpty ? blocks.last : null;
    if (lastBlock != null && lastBlock.id == blockId && updatedBlock.controller.document.toPlainText().trim().isNotEmpty) {
      // Adicionar novo bloco vazio no final
      final controller = QuillController.basic();
      final newBlock = NotionBlock(type: NotionBlockType.text, controller: controller);
      final updatedBlocks = List<NotionBlock>.from(blocks)..add(newBlock);
      _currentPage = _currentPage!.copyWith(blocks: updatedBlocks);
      _updatePage(_currentPage!);
    }

    notifyListeners();
  }

  void toggleBlockCollapse(String blockId) {
    if (_currentPage == null) return;

    final blocks =
        _currentPage!.blocks.map((block) {
          if (block.id == blockId) {
            return block.copyWith(isCollapsed: !block.isCollapsed);
          }
          return block;
        }).toList();

    _currentPage = _currentPage!.copyWith(blocks: blocks);
    _updatePage(_currentPage!);
    notifyListeners();
  }

  void _updatePage(NotionPage page) {
    final index = _pages.indexWhere((p) => p.id == page.id);
    if (index != -1) {
      _pages[index] = page.copyWith(updatedAt: DateTime.now());
    }
  }

  void clear() {
    _pages.clear();
    _currentPage = null;
    notifyListeners();
  }
}
