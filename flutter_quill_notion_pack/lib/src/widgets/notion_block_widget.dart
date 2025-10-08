import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/notion_block.dart';
import 'notion_block_editor.dart';
import 'notion_block_selector.dart';

class NotionBlockWidget extends StatefulWidget {
  final NotionBlock block;
  final VoidCallback onRemove;
  final Function(NotionBlock) onUpdate;
  final VoidCallback onToggleCollapse;
  final Function(NotionBlockType, int?) onAddBlock;
  final Function(NotionBlockType)? onAddNewBlock;

  const NotionBlockWidget({super.key, required this.block, required this.onRemove, required this.onUpdate, required this.onToggleCollapse, required this.onAddBlock, this.onAddNewBlock});

  @override
  State<NotionBlockWidget> createState() => _NotionBlockWidgetState();
}

class _NotionBlockWidgetState extends State<NotionBlockWidget> {
  bool _isHovered = false;
  bool _showBlockSelector = false;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    widget.onUpdate(widget.block);
  }

  void _onBlockTypeChanged(NotionBlockType newType) {
    // Limpar o texto do bloco (remover o "/")
    final document = Document();
    widget.block.controller.document = document;

    final updatedBlock = widget.block.copyWith(type: newType);
    widget.onUpdate(updatedBlock);
    setState(() {
      _showBlockSelector = false;
    });

    // Focar no bloco após selecionar
    Future.delayed(const Duration(milliseconds: 100), () {
      _focusNode.requestFocus();
    });
  }

  void _onAddBlock(NotionBlockType type) {
    widget.onAddBlock(type, widget.block.id.hashCode % 1000); // Simple index calculation
    setState(() {
      _showBlockSelector = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            if (_isHovered) Container(width: 24, height: 24, margin: const EdgeInsets.only(right: 8.0, top: 4.0), child: Icon(LucideIcons.gripVertical, size: 16, color: Colors.grey[400])) else const SizedBox(width: 32),

            // Block content
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Block editor
                      NotionBlockEditor(
                        block: widget.block,
                        focusNode: _focusNode,
                        onTextChanged: _onTextChanged,
                        onShowBlockSelector: () => setState(() => _showBlockSelector = true),
                        onRemove: widget.onRemove,
                        onToggleCollapse: widget.onToggleCollapse,
                        onAddNewBlock: widget.onAddNewBlock,
                      ),

                      // Children blocks (for toggle, etc.)
                      if (widget.block.children.isNotEmpty && !widget.block.isCollapsed)
                        Container(
                          margin: const EdgeInsets.only(left: 24.0),
                          child: Column(
                            children:
                                widget.block.children.map((child) {
                                  return NotionBlockWidget(key: ValueKey(child.id), block: child, onRemove: () => widget.onRemove(), onUpdate: (updatedChild) => widget.onUpdate(widget.block), onToggleCollapse: () => widget.onToggleCollapse(), onAddBlock: widget.onAddBlock);
                                }).toList(),
                          ),
                        ),
                    ],
                  ),

                  // Block selector as overlay (when showing)
                  if (_showBlockSelector)
                    Positioned(
                      left: 0,
                      top: 32,
                      child: TapRegion(
                        onTapOutside: (event) => setState(() => _showBlockSelector = false),
                        child: NotionBlockSelector(currentType: widget.block.type, onTypeChanged: _onBlockTypeChanged, onAddBlock: _onAddBlock, onClose: () => setState(() => _showBlockSelector = false)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
