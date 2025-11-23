import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/transaction_model.dart';

class TransactionService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<TransactionModel> createTransaction({
    required String title,
    required double amount,
    required String category,
    required DateTime date,
    required String description,
    required bool isExpense,
    required bool isGoal,
    required String userId,
    String? goalId,
  }) async {
    try {
      final transactionData = {
        'title': title,
        'amount': amount,
        'category': category,
        'date': date.toIso8601String(),
        'description': description,
        'is_expense': isExpense,
        'is_goal': isGoal,
        'user_id': userId,
        'goal_id': goalId,
        'created_at': DateTime.now().toIso8601String(),
      };

      final response = await _client
          .from('transactions')
          .insert(transactionData)
          .select()
          .single();

      return TransactionModel.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Ошибка создания транзакции: $e');
    }
  }

  // Получить транзакции для конкретной цели
  Future<List<TransactionModel>> getGoalTransactions(String goalId) async {
    try {
      final response = await _client
          .from('transactions')
          .select()
          .eq('goal_id', goalId)
          .order('date', ascending: false);

      final List<TransactionModel> transactions = [];
      for (final item in response) {
        transactions.add(TransactionModel.fromJson(item as Map<String, dynamic>));
      }
      return transactions;
    } catch (e) {
      throw Exception('Ошибка загрузки транзакций цели: $e');
    }
  }

  // Получить сумму всех транзакций для цели
  Future<double> getGoalTotalAmount(String goalId) async {
    try {
      final response = await _client
          .from('transactions')
          .select('amount')
          .eq('goal_id', goalId)
          .eq('is_goal', true);

      double total = 0;
      for (final item in response) {
        total += (item['amount'] as num).toDouble();
      }
      return total;
    } catch (e) {
      throw Exception('Ошибка расчета суммы цели: $e');
    }
  }

  // Получить все транзакции пользователя
  Future<List<TransactionModel>> getUserTransactions(String userId) async {
    try {
      final response = await _client
          .from('transactions')
          .select()
          .eq('user_id', userId)
          .order('date', ascending: false);

      final List<TransactionModel> transactions = [];
      for (final item in response) {
        transactions.add(TransactionModel.fromJson(item as Map<String, dynamic>));
      }
      return transactions;
    } catch (e) {
      throw Exception('Ошибка загрузки транзакций: $e');
    }
  }

  // Получить транзакции по месяцу
  Future<List<TransactionModel>> getTransactionsByMonth(String userId, int month, int year) async {
    try {
      final startDate = DateTime(year, month, 1);
      final endDate = DateTime(year, month + 1, 0);

      final response = await _client
          .from('transactions')
          .select()
          .eq('user_id', userId)
          .gte('date', startDate.toIso8601String())
          .lte('date', endDate.toIso8601String())
          .order('date', ascending: false);

      final List<TransactionModel> transactions = [];
      for (final item in response) {
        transactions.add(TransactionModel.fromJson(item as Map<String, dynamic>));
      }
      return transactions;
    } catch (e) {
      throw Exception('Ошибка загрузки транзакций: $e');
    }
  }

  // Получить транзакции по категории
  Future<List<TransactionModel>> getTransactionsByCategory(String userId, String category) async {
    try {
      final response = await _client
          .from('transactions')
          .select()
          .eq('user_id', userId)
          .eq('category', category)
          .order('date', ascending: false);

      final List<TransactionModel> transactions = [];
      for (final item in response) {
        transactions.add(TransactionModel.fromJson(item as Map<String, dynamic>));
      }
      return transactions;
    } catch (e) {
      throw Exception('Ошибка загрузки транзакций по категории: $e');
    }
  }

  // Удалить транзакцию
  Future<void> deleteTransaction(String transactionId) async {
    try {
      await _client
          .from('transactions')
          .delete()
          .eq('id', transactionId);
    } catch (e) {
      throw Exception('Ошибка удаления транзакции: $e');
    }
  }
}