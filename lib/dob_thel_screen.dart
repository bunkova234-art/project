import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'thel_screen.dart';
import 'analitic_screen.dart';
import 'dob_tranzak_screen.dart';
import 'services/transaction_service.dart';
import 'services/auth_service.dart';
import 'models/transaction_model.dart';

class DobThelScreen extends StatefulWidget {
  final String goalTitle;
  final double goalAmount;
  final String goalId;

  const DobThelScreen({
    super.key,
    required this.goalTitle,
    required this.goalAmount,
    required this.goalId,
  });

  @override
  State<DobThelScreen> createState() => _DobThelScreenState();
}

class _DobThelScreenState extends State<DobThelScreen> {
  final TransactionService _transactionService = TransactionService();
  final AuthService _authService = AuthService();

  List<TransactionModel> _goalTransactions = [];
  double _savedAmount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGoalData();
  }

  Future<void> _loadGoalData() async {
    try {
      // Загружаем транзакции для этой цели
      final transactions = await _transactionService.getGoalTransactions(widget.goalId);

      // Рассчитываем накопленную сумму
      double savedAmount = 0;
      for (final transaction in transactions) {
        savedAmount += transaction.amount;
      }

      setState(() {
        _goalTransactions = transactions;
        _savedAmount = savedAmount;
        _isLoading = false;
      });
    } catch (e) {
      print('Ошибка загрузки данных цели: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  IconData _getGoalIcon(String goalTitle) {
    switch (goalTitle) {
      case 'Путешествия':
        return Icons.beach_access;
      case 'Машина':
        return Icons.directions_car;
      case 'Новый Дом':
        return Icons.home;
      case 'Свадьба':
        return Icons.favorite;
      case 'Образование':
        return Icons.school;
      default:
        return Icons.flag;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1DE9B6),
      body: Stack(
        children: [
          Column(
            children: [
              const SizedBox(height: 40),
              Container(
                color: const Color(0xFF1DE9B6),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.black),
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const ThelScreen()),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.goalTitle,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE0F2F1),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: _isLoading
                      ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1DE9B6)),
                    ),
                  )
                      : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24.0, 32.0, 24.0, 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Блок с информацией о цели
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              // Левая часть: текстовая информация
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Цель
                                    const Text(
                                      'Цель',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${widget.goalAmount.toInt()} ₽',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    // Накопленная сумма
                                    const Text(
                                      'Накопленная сумма',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${_savedAmount.toInt()} ₽',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1DE9B6),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    // Прогресс
                                    const Text(
                                      'Прогресс',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${((_savedAmount / widget.goalAmount) * 100).toStringAsFixed(1)}%',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    // Осталось накопить
                                    const Text(
                                      'Осталось накопить',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${(widget.goalAmount - _savedAmount).toInt()} ₽',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Правая часть: картинка цели
                              Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Icon(
                                  _getGoalIcon(widget.goalTitle),
                                  size: 35,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        // Заголовок истории внесений
                        const Text(
                          'История внесений',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Список внесений средств
                        if (_goalTransactions.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(40),
                            child: const Column(
                              children: [
                                Icon(
                                  Icons.savings,
                                  size: 50,
                                  color: Colors.black26,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'Нет внесений средств',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.black54,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Начните накапливать на свою цель',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black38,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ..._goalTransactions.map((transaction) =>
                              Column(
                                children: [
                                  _buildContributionItem(transaction: transaction),
                                  const SizedBox(height: 16),
                                ],
                              ),
                          ).toList(),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Виджет для элемента внесения средств
  Widget _buildContributionItem({required TransactionModel transaction}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Иконка с синим фоном
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getGoalIcon(widget.goalTitle),
              size: 24,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          // Информация о взносе
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Внесение средств',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  transaction.formattedDate,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
          // Сумма с бирюзовой разделительной чертой
          Container(
            padding: const EdgeInsets.only(left: 16),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: const Color(0xFF1DE9B6),
                  width: 2,
                ),
              ),
            ),
            child: Text(
              transaction.formattedAmount,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}