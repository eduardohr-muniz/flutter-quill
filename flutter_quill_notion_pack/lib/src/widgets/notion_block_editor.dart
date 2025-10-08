import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/notion_block.dart';

class NotionBlockEditor extends StatefulWidget {
  final NotionBlock block;
  final FocusNode focusNode;
  final VoidCallback onTextChanged;
  final VoidCallback onShowBlockSelector;
  final VoidCallback onRemove;
  final VoidCallback onToggleCollapse;
  final Function(NotionBlockType)? onAddNewBlock;

  const NotionBlockEditor({super.key, required this.block, required this.focusNode, required this.onTextChanged, required this.onShowBlockSelector, required this.onRemove, required this.onToggleCollapse, this.onAddNewBlock});

  @override
  State<NotionBlockEditor> createState() => _NotionBlockEditorState();
}

class _NotionBlockEditorState extends State<NotionBlockEditor> {
  late TextEditingController _controller;
  bool _isShowingSlashMenu = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.block.controller.document.toPlainText());
  }

  @override
  void didUpdateWidget(NotionBlockEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.block != widget.block) {
      _controller.text = widget.block.controller.document.toPlainText();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged(String text) {
    // Update the QuillController document with the new text
    final document = Document()..insert(0, text);
    widget.block.controller.document = document;
    widget.onTextChanged();
  }

  void _onKeyPressed(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.enter) {
        // Se a linha estiver vazia, criar novo bloco
        if (_controller.text.trim().isEmpty) {
          widget.onAddNewBlock?.call(NotionBlockType.text);
          return;
        }

        // Se tem texto, criar novo bloco após o atual
        widget.onAddNewBlock?.call(NotionBlockType.text);
      } else if (event.logicalKey == LogicalKeyboardKey.slash) {
        // Se a linha estiver vazia, mostrar menu
        if (_controller.text.trim().isEmpty || _controller.text.trim() == '/') {
          widget.onShowBlockSelector();
          setState(() {
            _isShowingSlashMenu = true;
          });
        }
      } else if (event.logicalKey == LogicalKeyboardKey.backspace) {
        if (_controller.text.isEmpty) {
          widget.onRemove();
        }
      } else if (event.logicalKey == LogicalKeyboardKey.escape) {
        if (_isShowingSlashMenu) {
          setState(() {
            _isShowingSlashMenu = false;
          });
        }
      }
    }
  }

  TextStyle _getTextStyle() {
    switch (widget.block.type) {
      case NotionBlockType.title:
        return const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.black, height: 1.2);
      case NotionBlockType.heading1:
        return const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.black, height: 1.3);
      case NotionBlockType.heading2:
        return const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black, height: 1.3);
      case NotionBlockType.heading3:
        return const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black, height: 1.3);
      case NotionBlockType.quote:
        return TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: Colors.grey[700], height: 1.5, fontStyle: FontStyle.italic);
      case NotionBlockType.code:
        return TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Colors.grey[800], height: 1.4, fontFamily: 'monospace');
      default:
        return const TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: Colors.black, height: 1.5);
    }
  }

  String _getPlaceholder() {
    switch (widget.block.type) {
      case NotionBlockType.text:
        return 'Type \'/\' for commands or press Enter for new block';
      case NotionBlockType.heading1:
        return 'Heading 1';
      case NotionBlockType.heading2:
        return 'Heading 2';
      case NotionBlockType.heading3:
        return 'Heading 3';
      case NotionBlockType.bulletList:
        return 'List item';
      case NotionBlockType.numberedList:
        return 'List item';
      case NotionBlockType.toggle:
        return 'Toggle';
      case NotionBlockType.quote:
        return 'Quote';
      case NotionBlockType.code:
        return 'Code';
      default:
        return 'Type \'/\' for commands or press Enter for new block';
    }
  }

  Widget _buildBlockContent() {
    switch (widget.block.type) {
      case NotionBlockType.divider:
        return Container(height: 1, color: Colors.grey[300], margin: const EdgeInsets.symmetric(vertical: 16.0));

      case NotionBlockType.toggle:
        return Row(
          children: [
            GestureDetector(onTap: widget.onToggleCollapse, child: Icon(widget.block.isCollapsed ? LucideIcons.chevronRight : LucideIcons.chevronDown, size: 16, color: Colors.grey[600])),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: widget.focusNode,
                onChanged: _onTextChanged,
                style: _getTextStyle(),
                decoration: InputDecoration(hintText: _getPlaceholder(), hintStyle: TextStyle(fontSize: 16, color: Colors.grey[400]), border: InputBorder.none),
              ),
            ),
          ],
        );

      case NotionBlockType.quote:
        return Container(
          padding: const EdgeInsets.only(left: 16.0),
          decoration: BoxDecoration(border: Border(left: BorderSide(color: Colors.grey[300]!, width: 4))),
          child: TextField(controller: _controller, focusNode: widget.focusNode, onChanged: _onTextChanged, style: _getTextStyle(), decoration: InputDecoration(hintText: _getPlaceholder(), hintStyle: TextStyle(fontSize: 16, color: Colors.grey[400]), border: InputBorder.none)),
        );

      case NotionBlockType.code:
        return Container(
          padding: const EdgeInsets.all(12.0),
          decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
          child: TextField(controller: _controller, focusNode: widget.focusNode, onChanged: _onTextChanged, style: _getTextStyle(), decoration: InputDecoration(hintText: _getPlaceholder(), hintStyle: TextStyle(fontSize: 14, color: Colors.grey[400]), border: InputBorder.none)),
        );

      default:
        return TextField(controller: _controller, focusNode: widget.focusNode, onChanged: _onTextChanged, style: _getTextStyle(), decoration: InputDecoration(hintText: _getPlaceholder(), hintStyle: TextStyle(fontSize: 16, color: Colors.grey[400]), border: InputBorder.none));
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(focusNode: FocusNode(), onKeyEvent: (event) => _onKeyPressed(event), child: Container(padding: const EdgeInsets.symmetric(vertical: 4.0), child: _buildBlockContent()));
  }
}
