class EventModel {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final DateTime eventDate;
  final int notifyBeforeMin;
  final bool isCompleted;
  final bool isDeleted;
  final DateTime createdAt;

  EventModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.eventDate,
    this.notifyBeforeMin = 30,
    this.isCompleted = false,
    this.isDeleted = false,
    required this.createdAt,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      eventDate: DateTime.parse(json['event_date'] as String),
      notifyBeforeMin: json['notify_before_min'] as int? ?? 30,
      isCompleted: json['is_completed'] as bool? ?? false,
      isDeleted: json['is_deleted'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'user_id': userId,
      'title': title,
      if (description != null) 'description': description,
      'event_date': eventDate.toIso8601String(),
      'notify_before_min': notifyBeforeMin,
      'is_completed': isCompleted,
      'is_deleted': isDeleted,
    };
  }
}
