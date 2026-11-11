import 'package:flutter/material.dart';

class Activity {
  const Activity({
    required this.id,
    required this.title,
    required this.date,
    this.location = '',
    this.category = 'Sightseeing',
    this.time,
    this.notes = '',
  });

  final String id;
  final String title;
  final DateTime date;
  final String location;
  final String category;
  final TimeOfDay? time;
  final String notes;

  String get timeLabel {
    final value = time;
    if (value == null) return 'Anytime';
    final hour = value.hourOfPeriod == 0 ? 12 : value.hourOfPeriod;
    final minute = value.minute.toString().padLeft(2, '0');
    final period = value.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  IconData get icon => switch (category) {
    'Food' => Icons.restaurant_outlined,
    'Transport' => Icons.directions_bus_outlined,
    'Stay' => Icons.hotel_outlined,
    'Adventure' => Icons.hiking_outlined,
    'Culture' => Icons.museum_outlined,
    'Shopping' => Icons.shopping_bag_outlined,
    _ => Icons.place_outlined,
  };

  Activity copyWith({
    String? id,
    String? title,
    DateTime? date,
    String? location,
    String? category,
    TimeOfDay? time,
    bool clearTime = false,
    String? notes,
  }) {
    return Activity(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      location: location ?? this.location,
      category: category ?? this.category,
      time: clearTime ? null : (time ?? this.time),
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'date': date.toIso8601String(),
    'location': location,
    'category': category,
    'time': time == null
        ? null
        : '${time!.hour.toString().padLeft(2, '0')}:'
              '${time!.minute.toString().padLeft(2, '0')}',
    'notes': notes,
  };

  factory Activity.fromJson(Map<String, dynamic> json) {
    TimeOfDay? parsedTime;
    final rawTime = json['time'] as String?;
    if (rawTime != null && rawTime.contains(':')) {
      final parts = rawTime.split(':');
      parsedTime = TimeOfDay(
        hour: int.tryParse(parts.first) ?? 0,
        minute: int.tryParse(parts.last) ?? 0,
      );
    }

    return Activity(
      id:
          json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: json['title'] as String? ?? 'Activity',
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      location: json['location'] as String? ?? '',
      category: json['category'] as String? ?? 'Sightseeing',
      time: parsedTime,
      notes: json['notes'] as String? ?? '',
    );
  }
}
