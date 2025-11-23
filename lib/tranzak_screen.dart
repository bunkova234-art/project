import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'dob_tranzak_screen.dart';
import 'thel_screen.dart';
import 'analitic_screen.dart';
import 'services/transaction_service.dart';
import 'services/auth_service.dart';
import 'models/transaction_model.dart';

class TranzakScreen extends StatefulWidget {
  const TranzakScreen({super.key});

  @override
  State<TranzakScreen> createState() => _TranzakScreenState();
}

class _TranzakScreenState extends State<TranzakScreen> {
  int _currentIndex = 2;
  final TransactionService _transactionService = TransactionService();
  final AuthService _authService = AuthService();

  List<TransactionModel> _transactions = [];
  double _totalIncome = 0;
  double _totalExpenses = 0;
  double _currentBalance = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTransactionsAndStatistics();
  }

  Future<void> _loadTransactionsAndStatistics() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        final transactions = await _transactionService.getUserTransactions(user.id);

        // Рассчитываем статистику
        double totalIncome = 0;
        double totalExpenses = 0;

        for (final transaction in transactions) {
          if (transaction.isExpense) {
            totalExpenses += transaction.amount;
          } else {
            totalIncome += transaction.amount;
          }
        }

        setState(() {
          _transactions = transactions;
          _totalIncome = totalIncome;
          _totalExpenses = totalExpenses;
          _currentBalance = totalIncome - totalExpenses;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Ошибка загрузки транзакций: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Группировка транзакций по месяцам
  Map<String, List<TransactionModel>> _groupTransactionsByMonth(List<TransactionModel> transactions) {
    final Map<String, List<TransactionModel>> grouped = {};

    for (final transaction in transactions) {
      final monthKey = '${transaction.date.year}-${transaction.date.month}';
      if (!grouped.containsKey(monthKey)) {
        grouped[monthKey] = [];
      }
      grouped[monthKey]!.add(transaction);
    }

    return grouped;
  }

  String _getMonthName(String monthKey) {
    final parts = monthKey.split('-');
    final month = int.parse(parts[1]);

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

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]} ',
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Продукты':
        return Icons.shopping_cart;
      case 'Транспорт':
        return Icons.directions_car;
      case 'Жилье':
        return Icons.home;
      case 'Развлечения':
        return Icons.movie;
      case 'Здоровье':
        return Icons.local_hospital;
      case 'Одежда':
        return Icons.shopping_bag;
      case 'Образование':
        return Icons.school;
      case 'Бензин':
        return Icons.local_gas_station;
      case 'Ресторан':
        return Icons.restaurant;
      case 'Зарплата':
        return Icons.work;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final groupedTransactions = _groupTransactionsByMonth(_transactions);
    final sortedMonths = groupedTransactions.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      backgroundColor: const Color(0xFF1DE9B6),
      body: Stack(
        children: [
          Column(
            children: [
              const SizedBox(height: 40),
              const Padding(
                padding: EdgeInsets.all(24.0),
                child: Center(
                  child: Text(
                    'Транзакции',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
              // Блок с балансом, доходами и расходами
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 24.0),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Общий баланс в прямоугольнике с закругленными углами
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Общий Баланс',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${_formatCurrency(_currentBalance)} ₽',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Доходы и расходы с разделительной чертой
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                const Text(
                                  'Общие Доходы',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_formatCurrency(_totalIncome)} ₽',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 40,
                            color: Colors.grey.withOpacity(0.3),
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                const Text(
                                  'Общие Расходы',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_formatCurrency(_totalExpenses)} ₽',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Основной мятный блок с транзакциями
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
                    padding: const EdgeInsets.fromLTRB(24.0, 32.0, 24.0, 100.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Заголовок с кнопкой плюс
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Все транзакции',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            // Кнопка плюс на изумрудном фоне
                            Container(
                              width: 40,
                              height: 40,
                              decoration: const BoxDecoration(
                                color: Color(0xFF1DE9B6),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: const Icon(
                                  Icons.add,
                                  size: 20,
                                  color: Colors.white,
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const DobTranzakScreen()),
                                  ).then((_) => _loadTransactionsAndStatistics());
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Список транзакций по месяцам
                        if (groupedTransactions.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(40),
                            child: const Column(
                              children: [
                                Icon(
                                  Icons.receipt_long,
                                  size: 50,
                                  color: Colors.black26,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'Нет транзакций',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.black54,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Добавьте первую транзакцию',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black38,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...sortedMonths.map((monthKey) {
                            final monthTransactions = groupedTransactions[monthKey]!;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _getMonthName(monthKey),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ...monthTransactions.map((transaction) =>
                                    Column(
                                      children: [
                                        _buildTransactionItem(transaction: transaction),
                                        const SizedBox(height: 12),
                                      ],
                                    )
                                ).toList(),
                                const SizedBox(height: 24),
                              ],
                            );
                          }).toList(),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Навигационная панель
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                color: const Color(0xFFC8E6C9),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(
                      icon: Icons.home,
                      isActive: _currentIndex == 0,
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const HomeScreen()),
                        );
                      },
                    ),
                    _buildNavItem(
                      icon: Icons.search,
                      isActive: _currentIndex == 1,
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const AnaliticScreen()),
                        );
                      },
                    ),
                    _buildCustomNavItem(
                      child: const Icon(
                        Icons.compare_arrows,
                        size: 24,
                      ),
                      isActive: _currentIndex == 2,
                      onTap: () {
                        setState(() => _currentIndex = 2);
                      },
                    ),
                    _buildCustomNavItem(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.rotate(
                            angle: 0.785,
                            child: const Icon(
                              Icons.square,
                              size: 18,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            width: 20,
                            height: 2,
                            color: Colors.black,
                          ),
                          const SizedBox(height: 1),
                          Container(
                            width: 20,
                            height: 2,
                            color: Colors.black,
                          ),
                        ],
                      ),
                      isActive: _currentIndex == 3,
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const ThelScreen()),
                        );
                      },
                    ),
                    _buildNavItem(
                      icon: Icons.person,
                      isActive: _currentIndex == 4,
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const ProfileScreen()),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem({required TransactionModel transaction}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Иконка категории
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: transaction.isExpense ? Colors.blue : const Color(0xFF1DE9B6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getCategoryIcon(transaction.category),
              size: 24,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          // Информация о транзакции
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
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
          // Сумма с бирюзовым разделителем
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
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: transaction.isExpense ? Colors.blue : const Color(0xFF1DE9B6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1DE9B6) : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 24,
          color: isActive ? Colors.white : Colors.black,
        ),
      ),
    );
  }

  Widget _buildCustomNavItem({
    required Widget child,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1DE9B6) : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: child,
      ),
    );
  }
}