import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/notion_block.dart';

class NotionBlockSelector extends StatefulWidget {
  final NotionBlockType currentType;
  final Function(NotionBlockType) onTypeChanged;
  final Function(NotionBlockType) onAddBlock;
  final VoidCallback onClose;

  const NotionBlockSelector({super.key, required this.currentType, required this.onTypeChanged, required this.onAddBlock, required this.onClose});

  @override
  State<NotionBlockSelector> createState() => _NotionBlockSelectorState();
}

class _NotionBlockSelectorState extends State<NotionBlockSelector> {
  int _selectedIndex = 0;
  late FocusNode _focusNode;
  late ScrollController _scrollController;
  final List<BlockOption> _blockOptions = [
    BlockOption(type: NotionBlockType.text, title: 'Text', description: 'Just start writing with plain text', icon: LucideIcons.type),
    BlockOption(type: NotionBlockType.heading1, title: 'Heading 1', description: 'Big section heading', icon: LucideIcons.type),
    BlockOption(type: NotionBlockType.heading2, title: 'Heading 2', description: 'Medium section heading', icon: LucideIcons.type),
    BlockOption(type: NotionBlockType.heading3, title: 'Heading 3', description: 'Small section heading', icon: LucideIcons.type),
    BlockOption(type: NotionBlockType.bulletList, title: 'Bulleted list', description: 'Create a simple bulleted list', icon: LucideIcons.list),
    BlockOption(type: NotionBlockType.numberedList, title: 'Numbered list', description: 'Create a list with numbering', icon: LucideIcons.listOrdered),
    BlockOption(type: NotionBlockType.toggle, title: 'Toggle list', description: 'Create a toggleable list', icon: LucideIcons.chevronRight),
    BlockOption(type: NotionBlockType.quote, title: 'Quote', description: 'Capture a quote', icon: LucideIcons.quote),
    BlockOption(type: NotionBlockType.code, title: 'Code', description: 'Create a code block', icon: LucideIcons.code),
    BlockOption(type: NotionBlockType.divider, title: 'Divider', description: 'Visually divide blocks', icon: LucideIcons.minus),
  ];

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _scrollController = ScrollController();
    _selectedIndex = _blockOptions.indexWhere((option) => option.type == widget.currentType);
    if (_selectedIndex == -1) _selectedIndex = 0;

    // Auto focus when widget is created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
      _scrollToSelected();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSelected() {
    if (!_scrollController.hasClients) return;

    const double itemHeight = 72.0; // Altura aproximada de cada ListTile
    final double targetOffset = _selectedIndex * itemHeight;
    final double viewportHeight = _scrollController.position.viewportDimension;
    final double currentOffset = _scrollController.offset;
    final double maxScrollExtent = _scrollController.position.maxScrollExtent;
    final double minScrollExtent = _scrollController.position.minScrollExtent;

    // Verificar se o item está fora da viewport
    if (targetOffset < currentOffset) {
      // Item está acima da viewport, scroll para cima
      final double newOffset = targetOffset.clamp(minScrollExtent, maxScrollExtent);
      _scrollController.animateTo(newOffset, duration: const Duration(milliseconds: 200), curve: Curves.easeInOut);
    } else if (targetOffset + itemHeight > currentOffset + viewportHeight) {
      // Item está abaixo da viewport, scroll para baixo
      final double newOffset = (targetOffset - viewportHeight + itemHeight).clamp(minScrollExtent, maxScrollExtent);
      _scrollController.animateTo(newOffset, duration: const Duration(milliseconds: 200), curve: Curves.easeInOut);
    }
  }

  KeyEventResult _onKeyPressed(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
        setState(() {
          _selectedIndex = (_selectedIndex + 1) % _blockOptions.length;
        });
        _scrollToSelected();
        return KeyEventResult.handled;
      } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
        setState(() {
          _selectedIndex = (_selectedIndex - 1 + _blockOptions.length) % _blockOptions.length;
        });
        _scrollToSelected();
        return KeyEventResult.handled;
      } else if (event.logicalKey == LogicalKeyboardKey.enter) {
        _selectOption(_blockOptions[_selectedIndex]);
        return KeyEventResult.handled;
      } else if (event.logicalKey == LogicalKeyboardKey.escape) {
        widget.onClose();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  void _selectOption(BlockOption option) {
    if (option.type == widget.currentType) {
      widget.onAddBlock(option.type);
    } else {
      widget.onTypeChanged(option.type);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      onKeyEvent: (node, event) => _onKeyPressed(event),
      child: Container(
        width: 280,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 4))]),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(color: Colors.grey[50], borderRadius: const BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(8))),
              child: Row(children: [Icon(LucideIcons.minus, size: 16, color: Colors.grey[600]), const SizedBox(width: 8), Text('Basic blocks', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[600]))]),
            ),

            // Options list
            Container(
              constraints: const BoxConstraints(maxHeight: 300),
              child: ListView.builder(
                controller: _scrollController,
                shrinkWrap: true,
                itemCount: _blockOptions.length,
                itemBuilder: (context, index) {
                  final option = _blockOptions[index];
                  final isSelected = index == _selectedIndex;

                  return Container(
                    decoration: BoxDecoration(color: isSelected ? Colors.blue[50] : Colors.transparent, borderRadius: BorderRadius.circular(4)),
                    child: ListTile(
                      dense: true,
                      leading: Icon(option.icon, size: 20, color: isSelected ? Colors.blue[600] : Colors.grey[600]),
                      title: Text(option.title, style: TextStyle(fontSize: 14, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500, color: isSelected ? Colors.blue[600] : Colors.black)),
                      subtitle: Text(option.description, style: TextStyle(fontSize: 12, color: isSelected ? Colors.blue[500] : Colors.grey[600])),
                      onTap: () => _selectOption(option),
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
}

class BlockOption {
  final NotionBlockType type;
  final String title;
  final String description;
  final IconData icon;

  BlockOption({required this.type, required this.title, required this.description, required this.icon});
}
