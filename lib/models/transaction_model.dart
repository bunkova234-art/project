import 'package:equatable/equatable.dart';

class TransactionModel extends Equatable {
  final String id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final String description;
  final bool isExpense;
  final bool isGoal;
  final String userId;
  final String? goalId;

  const TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.description,
    required this.isExpense,
    required this.isGoal,
    required this.userId,
    this.goalId,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] ?? '',
      date: DateTime.parse(json['date']),
      description: json['description'] ?? '',
      isExpense: json['is_expense'] ?? true,
      isGoal: json['is_goal'] ?? false,
      userId: json['user_id'] ?? '',
      goalId: json['goal_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'description': description,
      'is_expense': isExpense,
      'is_goal': isGoal,
      'user_id': userId,
      'goal_id': goalId,
    };
  }

  String get formattedDate {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')} – ${_getMonthName(date.month)} ${date.day}';
  }

  String get monthName {
    return _getMonthName(date.month);
  }

  String _getMonthName(int month) {
    switch (month) {
      case 1: return 'Январь';
      case 2: return 'Февраль';
      case 3: return 'Март';
      case 4: return 'Апрель';
      case 5: return 'Май';
      case 6: return 'Июнь';
      case 7: return 'Июль';
      case 8: return 'Август';
      case 9: return 'Сентябрь';
      case 10: return 'Октябрь';
      case 11: return 'Ноябрь';
      case 12: return 'Декабрь';
      default: return '';
    }
  }

  String get formattedAmount {
    return '${amount.toInt()} ₽';
  }

  @override
  List<Object?> get props => [
    id,
    title,
    amount,
    category,
    date,
    description,
    isExpense,
    isGoal,
    userId,
    goalId,
  ];
}