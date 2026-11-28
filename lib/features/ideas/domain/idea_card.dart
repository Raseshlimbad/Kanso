import 'dart:convert';

class IdeaCard {
  const IdeaCard({
    required this.id,
    required this.title,
    this.content = '',
    this.colorHex = '#F6C6A5',
    this.tags = const [],
    this.isPinned = false,
    required this.createdDate,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String content;
  final String colorHex;
  final List<String> tags;
  final bool isPinned;

  /// Canonical YYYY-MM-DD creation date used to auto-link ideas into daily journals.
  final String createdDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  IdeaCard copyWith({
    String? title,
    String? content,
    String? colorHex,
    List<String>? tags,
    bool? isPinned,
    DateTime? updatedAt,
  }) {
    return IdeaCard(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      colorHex: colorHex ?? this.colorHex,
      tags: tags ?? this.tags,
      isPinned: isPinned ?? this.isPinned,
      createdDate: createdDate,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'color_hex': colorHex,
      'tags_json': jsonEncode(tags),
      'is_pinned': isPinned ? 1 : 0,
      'created_date': createdDate,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory IdeaCard.fromMap(Map<String, Object?> map) {
    final decoded = jsonDecode(map['tags_json'] as String? ?? '[]');
    final parsedTags =
        decoded is List
            ? decoded.map((e) => e.toString()).toList()
            : const <String>[];

    return IdeaCard(
      id: map['id']! as String,
      title: map['title']! as String,
      content: map['content'] as String? ?? '',
      colorHex: map['color_hex'] as String? ?? '#F6C6A5',
      tags: parsedTags,
      isPinned: (map['is_pinned'] as int? ?? 0) == 1,
      createdDate: map['created_date']! as String,
      createdAt: DateTime.parse(map['created_at']! as String),
      updatedAt: DateTime.parse(map['updated_at']! as String),
    );
  }
}
