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
  final VoidCallback? onClearSlash;

  const NotionBlockEditor({super.key, required this.block, required this.focusNode, required this.onTextChanged, required this.onShowBlockSelector, required this.onRemove, required this.onToggleCollapse, this.onAddNewBlock, this.onClearSlash});

  @override
  State<NotionBlockEditor> createState() => _NotionBlockEditorState();
}

class _NotionBlockEditorState extends State<NotionBlockEditor> {
  late QuillController _controller;
  bool _isShowingSlashMenu = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.block.controller;
    _controller.addListener(_onTextChanged);
    _initializeBlockStyle();
  }

  @override
  void didUpdateWidget(NotionBlockEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.block != widget.block) {
      oldWidget.block.controller.removeListener(_onTextChanged);
      _controller = widget.block.controller;
      _controller.addListener(_onTextChanged);

      // Inicializar estilo após o build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _initializeBlockStyle();
      });
    }
  }

  void _initializeBlockStyle() {
    // Aplicar estilo de lista se necessário
    if (widget.block.type == NotionBlockType.bulletList) {
      final delta = _controller.document.toDelta();
      if (delta.length <= 1 || !_controller.document.toDelta().toList().any((op) => op.attributes?['list'] == 'bullet')) {
        _controller.formatSelection(Attribute.ul);
      }
    } else if (widget.block.type == NotionBlockType.numberedList) {
      final delta = _controller.document.toDelta();
      if (delta.length <= 1 || !_controller.document.toDelta().toList().any((op) => op.attributes?['list'] == 'ordered')) {
        _controller.formatSelection(Attribute.ol);
      }
    } else if (widget.block.type == NotionBlockType.heading1) {
      _controller.formatSelection(Attribute.h1);
    } else if (widget.block.type == NotionBlockType.heading2) {
      _controller.formatSelection(Attribute.h2);
    } else if (widget.block.type == NotionBlockType.heading3) {
      _controller.formatSelection(Attribute.h3);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    widget.onTextChanged();
  }

  void _onKeyPressed(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.enter) {
        // Apenas para headings, Enter cria um novo bloco de texto e foca nele
        if (widget.block.type == NotionBlockType.heading1 || widget.block.type == NotionBlockType.heading2 || widget.block.type == NotionBlockType.heading3) {
          // Prevenir o comportamento padrão do Enter
          widget.onAddNewBlock?.call(NotionBlockType.text);
          return;
        }
      } else if (event.logicalKey == LogicalKeyboardKey.slash) {
        // Se a linha estiver vazia, mostrar menu
        if (_controller.document.toPlainText().trim().isEmpty || _controller.document.toPlainText().trim() == '/') {
          widget.onShowBlockSelector();
          setState(() {
            _isShowingSlashMenu = true;
          });
        }
      } else if (event.logicalKey == LogicalKeyboardKey.backspace) {
        if (_controller.document.toPlainText().isEmpty) {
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

  Widget _buildQuillEditor({bool singleLine = false}) {
    return QuillEditor.basic(controller: _controller, focusNode: widget.focusNode);
  }

  Widget _buildBlockContent() {
    switch (widget.block.type) {
      case NotionBlockType.divider:
        return Container(height: 1, color: Colors.grey[300], margin: const EdgeInsets.symmetric(vertical: 16.0));

      case NotionBlockType.heading1:
      case NotionBlockType.heading2:
      case NotionBlockType.heading3:
        // Headings são single line
        return _buildQuillEditor(singleLine: true);

      case NotionBlockType.bulletList:
      case NotionBlockType.numberedList:
        return _buildQuillEditor();

      case NotionBlockType.toggle:
        return Row(children: [GestureDetector(onTap: widget.onToggleCollapse, child: Icon(widget.block.isCollapsed ? LucideIcons.chevronRight : LucideIcons.chevronDown, size: 16, color: Colors.grey[600])), const SizedBox(width: 8), Expanded(child: _buildQuillEditor())]);

      case NotionBlockType.quote:
        return Container(padding: const EdgeInsets.only(left: 16.0), decoration: BoxDecoration(border: Border(left: BorderSide(color: Colors.grey[300]!, width: 4))), child: _buildQuillEditor());

      case NotionBlockType.code:
        return Container(padding: const EdgeInsets.all(12.0), decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)), child: _buildQuillEditor());

      default:
        return _buildQuillEditor();
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(focusNode: FocusNode(), onKeyEvent: (event) => _onKeyPressed(event), child: Container(padding: const EdgeInsets.symmetric(vertical: 4.0), child: _buildBlockContent()));
  }
}
