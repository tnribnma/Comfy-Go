import 'package:flutter/material.dart';

class Expense {
  const Expense({
    required this.id,
    required this.tripId,
    required this.title,
    required this.amount,
    required this.date,
    this.category = 'Other',
    this.notes = '',
  });

  final String id;
  final String tripId;
  final String title;
  final double amount;
  final DateTime date;
  final String category;
  final String notes;

  IconData get icon => switch (category) {
    'Food' => Icons.restaurant_outlined,
    'Transport' => Icons.directions_bus_outlined,
    'Stay' => Icons.hotel_outlined,
    'Activities' => Icons.local_activity_outlined,
    'Shopping' => Icons.shopping_bag_outlined,
    _ => Icons.receipt_long_outlined,
  };

  Expense copyWith({
    String? id,
    String? tripId,
    String? title,
    double? amount,
    DateTime? date,
    String? category,
    String? notes,
  }) {
    return Expense(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      category: category ?? this.category,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'tripId': tripId,
    'title': title,
    'amount': amount,
    'date': date.toIso8601String(),
    'category': category,
    'notes': notes,
  };

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id:
          json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      tripId: json['tripId'] as String? ?? '',
      title: json['title'] as String? ?? 'Expense',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      category: json['category'] as String? ?? 'Other',
      notes: json['notes'] as String? ?? '',
    );
  }
}
