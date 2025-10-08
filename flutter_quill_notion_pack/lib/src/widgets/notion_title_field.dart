import 'package:flutter/material.dart';

class NotionTitleField extends StatefulWidget {
  final String title;
  final Function(String) onTitleChanged;

  const NotionTitleField({super.key, required this.title, required this.onTitleChanged});

  @override
  State<NotionTitleField> createState() => _NotionTitleFieldState();
}

class _NotionTitleFieldState extends State<NotionTitleField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.title);
  }

  @override
  void didUpdateWidget(NotionTitleField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.title != oldWidget.title) {
      _controller.text = widget.title;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged(String text) {
    widget.onTitleChanged(text);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: TextField(
        controller: _controller,
        onChanged: _onTextChanged,
        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.black, height: 1.2),
        decoration: const InputDecoration(hintText: 'Untitled', hintStyle: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.grey), border: InputBorder.none),
      ),
    );
  }
}
