import 'package:equatable/equatable.dart';

class AppNotification extends Equatable {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
  });

  AppNotification copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? createdAt,
    bool? isRead,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
    );
  }

  factory AppNotification.fromJson(
    Map<String, dynamic> json, {
    String? idOverride,
  }) {
    DateTime parsedDate = DateTime.now();
    final rawDate = json['createdAt'] ?? json['timestamp'];
    if (rawDate is DateTime) {
      parsedDate = rawDate;
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else if (rawDate != null) {
      try {
        final dynamic converted = rawDate.toDate();
        if (converted is DateTime) parsedDate = converted;
      } catch (_) {}
    }

    final rawRead = json['isRead'];
    final read = rawRead is bool
        ? rawRead
        : rawRead is num
        ? rawRead != 0
        : rawRead?.toString().toLowerCase() == 'true';

    return AppNotification(
      id: (idOverride ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      createdAt: parsedDate,
      isRead: read,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'createdAt': createdAt.toIso8601String(),
    'isRead': isRead,
  };

  factory AppNotification.fromMap(Map<String, dynamic> map) =>
      AppNotification.fromJson(map);

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'body': body,
    'createdAt': createdAt.toIso8601String(),
    'isRead': isRead ? 1 : 0,
  };

  @override
  List<Object?> get props => [id, title, body, createdAt, isRead];
}
