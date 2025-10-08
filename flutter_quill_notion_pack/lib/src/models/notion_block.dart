import 'package:flutter_quill/flutter_quill.dart';
import 'package:uuid/uuid.dart';

enum NotionBlockType {
  title,
  text,
  heading1,
  heading2,
  heading3,
  bulletList,
  numberedList,
  toggle,
  quote,
  code,
  divider,
  image,
  table,
  callout,
}

class NotionBlock {
  final String id;
  final NotionBlockType type;
  final QuillController controller;
  final Map<String, dynamic> properties;
  final bool isCollapsed;
  final List<NotionBlock> children;

  NotionBlock({
    String? id,
    required this.type,
    required this.controller,
    this.properties = const {},
    this.isCollapsed = false,
    this.children = const [],
  }) : id = id ?? const Uuid().v4();

  NotionBlock copyWith({
    String? id,
    NotionBlockType? type,
    QuillController? controller,
    Map<String, dynamic>? properties,
    bool? isCollapsed,
    List<NotionBlock>? children,
  }) {
    return NotionBlock(
      id: id ?? this.id,
      type: type ?? this.type,
      controller: controller ?? this.controller,
      properties: properties ?? this.properties,
      isCollapsed: isCollapsed ?? this.isCollapsed,
      children: children ?? this.children,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'content': controller.document.toDelta().toJson(),
      'properties': properties,
      'isCollapsed': isCollapsed,
      'children': children.map((child) => child.toJson()).toList(),
    };
  }

  factory NotionBlock.fromJson(Map<String, dynamic> json) {
    final controller = QuillController.basic();
    // Simplified JSON handling for now - just use basic controller
    controller.document = Document();
    
    return NotionBlock(
      id: json['id'] as String? ?? const Uuid().v4(),
      type: NotionBlockType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => NotionBlockType.text,
      ),
      controller: controller,
      properties: Map<String, dynamic>.from(json['properties'] ?? {}),
      isCollapsed: json['isCollapsed'] ?? false,
      children: (json['children'] as List<dynamic>?)
          ?.map((child) => NotionBlock.fromJson(child as Map<String, dynamic>))
          .toList() ?? [],
    );
  }
}

class NotionPage {
  final String id;
  final String title;
  final List<NotionBlock> blocks;
  final DateTime createdAt;
  final DateTime updatedAt;

  NotionPage({
    String? id,
    required this.title,
    this.blocks = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  NotionPage copyWith({
    String? id,
    String? title,
    List<NotionBlock>? blocks,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NotionPage(
      id: id ?? this.id,
      title: title ?? this.title,
      blocks: blocks ?? this.blocks,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'blocks': blocks.map((block) => block.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory NotionPage.fromJson(Map<String, dynamic> json) {
    return NotionPage(
      id: json['id'] as String? ?? const Uuid().v4(),
      title: json['title'] as String? ?? 'Untitled',
      blocks: (json['blocks'] as List<dynamic>?)
          ?.map((block) => NotionBlock.fromJson(block as Map<String, dynamic>))
          .toList() ?? [],
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }
}