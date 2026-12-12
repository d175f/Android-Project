import 'package:material_ui/material_ui.dart';

enum ExpenseCategory {
  flights,
  accommodation,
  transport,
  food,
  activities,
  shopping,
  other,
}

extension ExpenseCategoryInfo on ExpenseCategory {
  String get label {
    switch (this) {
      case ExpenseCategory.flights:
        return 'Flights';
      case ExpenseCategory.accommodation:
        return 'Accommodation';
      case ExpenseCategory.transport:
        return 'Transport';
      case ExpenseCategory.food:
        return 'Food';
      case ExpenseCategory.activities:
        return 'Activities';
      case ExpenseCategory.shopping:
        return 'Shopping';
      case ExpenseCategory.other:
        return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case ExpenseCategory.flights:
        return Icons.flight_outlined;
      case ExpenseCategory.accommodation:
        return Icons.bed_outlined;
      case ExpenseCategory.transport:
        return Icons.directions_bus_outlined;
      case ExpenseCategory.food:
        return Icons.restaurant_outlined;
      case ExpenseCategory.activities:
        return Icons.local_activity_outlined;
      case ExpenseCategory.shopping:
        return Icons.shopping_bag_outlined;
      case ExpenseCategory.other:
        return Icons.more_horiz_rounded;
    }
  }

  Color get color {
    switch (this) {
      case ExpenseCategory.flights:
        return const Color(0xFF5B7F95);
      case ExpenseCategory.accommodation:
        return const Color(0xFF7C6FA8);
      case ExpenseCategory.transport:
        return const Color(0xFF4E8C8A);
      case ExpenseCategory.food:
        return const Color(0xFFB86B45);
      case ExpenseCategory.activities:
        return const Color(0xFFC79A3A);
      case ExpenseCategory.shopping:
        return const Color(0xFFB45C7A);
      case ExpenseCategory.other:
        return const Color(0xFF7D8A6E);
    }
  }
}

class Expense {
  const Expense({
    required this.id,
    required this.tripId,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    this.note = '',
  });

  final int id;
  final int tripId;
  final String title;
  final ExpenseCategory category;
  final double amount;
  final DateTime date;
  final String note;

  Expense copyWith({
    String? title,
    ExpenseCategory? category,
    double? amount,
    DateTime? date,
    String? note,
  }) {
    return Expense(
      id: id,
      tripId: tripId,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as int,
      tripId: json['tripId'] as int,
      title: json['title'] as String,
      category: ExpenseCategory.values.firstWhere(
        (ExpenseCategory c) => c.name == json['category'],
        orElse: () => ExpenseCategory.other,
      ),
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      note: json['note'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'tripId': tripId,
    'title': title,
    'category': category.name,
    'amount': amount,
    'date': date.toIso8601String(),
    'note': note,
  };
}
