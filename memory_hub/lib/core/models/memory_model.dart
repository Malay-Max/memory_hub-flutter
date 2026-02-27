class MemoryModel {
  final String id;
  final String userId;
  final String content;
  final List<String> tags;
  final bool isPinned;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  MemoryModel({
    required this.id,
    required this.userId,
    required this.content,
    this.tags = const [],
    this.isPinned = false,
    this.isDeleted = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MemoryModel.fromJson(Map<String, dynamic> json) {
    return MemoryModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      content: json['content'] as String,
      tags: List<String>.from(json['tags'] ?? []),
      isPinned: json['is_pinned'] as bool? ?? false,
      isDeleted: json['is_deleted'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'user_id': userId,
      'content': content,
      'tags': tags,
      'is_pinned': isPinned,
      'is_deleted': isDeleted,
    };
  }
}
