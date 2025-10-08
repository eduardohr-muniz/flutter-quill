import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/notion_block.dart';
import '../services/notion_service.dart';
import 'notion_block_widget.dart';
import 'notion_title_field.dart';

class NotionEditor extends StatefulWidget {
  final NotionPage? page;
  final Function(NotionPage)? onPageChanged;

  const NotionEditor({super.key, this.page, this.onPageChanged});

  @override
  State<NotionEditor> createState() => _NotionEditorState();
}

class _NotionEditorState extends State<NotionEditor> {
  late NotionService _notionService;
  late NotionPage _currentPage;

  @override
  void initState() {
    super.initState();
    _notionService = NotionService();
    _currentPage = widget.page ?? NotionPage(title: 'Untitled');
    if (widget.page == null) {
      _notionService.createPage(_currentPage.title);
      _currentPage = _notionService.currentPage ?? _currentPage;
    } else {
      _notionService.setCurrentPageDirect(_currentPage);
    }
  }

  @override
  void didUpdateWidget(NotionEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.page != null && widget.page != oldWidget.page) {
      _currentPage = widget.page!;
    }
  }

  void _addBlock(NotionBlockType type, {int? index}) {
    setState(() {
      _notionService.addBlock(type, index: index);
      _currentPage = _notionService.currentPage ?? _currentPage;
    });
    widget.onPageChanged?.call(_currentPage);
  }

  void _addNewBlock(NotionBlockType type) {
    setState(() {
      _notionService.addBlock(type);
      _currentPage = _notionService.currentPage ?? _currentPage;
    });
    widget.onPageChanged?.call(_currentPage);
  }

  void _removeBlock(String blockId) {
    setState(() {
      _notionService.removeBlock(blockId);
      _currentPage = _notionService.currentPage ?? _currentPage;
    });
    widget.onPageChanged?.call(_currentPage);
  }

  void _moveBlock(String blockId, int newIndex) {
    setState(() {
      _notionService.moveBlock(blockId, newIndex);
      _currentPage = _notionService.currentPage ?? _currentPage;
    });
    widget.onPageChanged?.call(_currentPage);
  }

  void _updateBlock(String blockId, NotionBlock updatedBlock) {
    setState(() {
      _notionService.updateBlock(blockId, updatedBlock);
      _currentPage = _notionService.currentPage ?? _currentPage;
    });
    widget.onPageChanged?.call(_currentPage);
  }

  void _toggleBlockCollapse(String blockId) {
    setState(() {
      _notionService.toggleBlockCollapse(blockId);
      _currentPage = _notionService.currentPage ?? _currentPage;
    });
    widget.onPageChanged?.call(_currentPage);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _notionService,
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            // Title Field
            NotionTitleField(
              title: _currentPage.title,
              onTitleChanged: (title) {
                setState(() {
                  _currentPage = _currentPage.copyWith(title: title);
                });
                widget.onPageChanged?.call(_currentPage);
              },
            ),

            // Blocks
            Expanded(
              child: Consumer<NotionService>(
                builder: (context, notionService, child) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 8),

                        // Add first block button if no blocks exist
                        if (_currentPage.blocks.isEmpty)
                          _buildAddFirstBlockButton()
                        else
                          // Blocks list
                          ReorderableListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _currentPage.blocks.length,
                            onReorder: (oldIndex, newIndex) {
                              if (oldIndex < newIndex) {
                                newIndex -= 1;
                              }
                              _moveBlock(_currentPage.blocks[oldIndex].id, newIndex);
                            },
                            itemBuilder: (context, index) {
                              final block = _currentPage.blocks[index];
                              return NotionBlockWidget(
                                key: ValueKey(block.id),
                                block: block,
                                onRemove: () => _removeBlock(block.id),
                                onUpdate: (updatedBlock) => _updateBlock(block.id, updatedBlock),
                                onToggleCollapse: () => _toggleBlockCollapse(block.id),
                                onAddBlock: (type, insertIndex) => _addBlock(type, index: insertIndex),
                                onAddNewBlock: _addNewBlock,
                              );
                            },
                          ),

                        const SizedBox(height: 100), // Bottom padding
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddFirstBlockButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24.0),
      child: Column(
        children: [
          Text('Start typing or press / for commands', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _addBlock(NotionBlockType.text),
            icon: const Icon(Icons.add, size: 20),
            label: const Text('Add a block'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[100], foregroundColor: Colors.grey[700], elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
          ),
        ],
      ),
    );
  }
}
