import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'tranzak_screen.dart';
import 'thel_screen.dart';
import 'services/transaction_service.dart';
import 'services/auth_service.dart';
import 'models/transaction_model.dart';

class AnaliticScreen extends StatefulWidget {
  const AnaliticScreen({super.key});

  @override
  State<AnaliticScreen> createState() => _AnaliticScreenState();
}

class _AnaliticScreenState extends State<AnaliticScreen> {
  int _currentIndex = 1;
  final TransactionService _transactionService = TransactionService();
  final AuthService _authService = AuthService();

  List<TransactionModel> _transactions = [];
  double _totalIncome = 0;
  double _totalExpenses = 0;
  double _currentBalance = 0;
  Map<String, double> _categoryExpenses = {};
  Map<String, double> _categoryIncomes = {};
  List<DailyData> _weeklyData = [];
  bool _isLoading = true;

  // Периоды для фильтрации
  final List<String> _periods = ['Daily', 'Weekly', 'Monthly', 'Year'];
  String _selectedPeriod = 'Weekly';

  @override
  void initState() {
    super.initState();
    _loadAnalyticsData();
  }

  Future<void> _loadAnalyticsData() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        final transactions = await _transactionService.getUserTransactions(user.id);

        // Рассчитываем общую статистику
        double totalIncome = 0;
        double totalExpenses = 0;
        Map<String, double> categoryExpenses = {};
        Map<String, double> categoryIncomes = {};

        for (final transaction in transactions) {
          if (transaction.isExpense) {
            totalExpenses += transaction.amount;
            categoryExpenses.update(
              transaction.category,
                  (value) => value + transaction.amount,
              ifAbsent: () => transaction.amount,
            );
          } else {
            totalIncome += transaction.amount;
            categoryIncomes.update(
              transaction.category,
                  (value) => value + transaction.amount,
              ifAbsent: () => transaction.amount,
            );
          }
        }

        // Генерируем недельные данные на основе реальных транзакций
        final weeklyData = _generateWeeklyData(transactions);

        setState(() {
          _transactions = transactions;
          _totalIncome = totalIncome;
          _totalExpenses = totalExpenses;
          _currentBalance = totalIncome - totalExpenses;
          _categoryExpenses = categoryExpenses;
          _categoryIncomes = categoryIncomes;
          _weeklyData = weeklyData;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Ошибка загрузки аналитики: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<DailyData> _generateWeeklyData(List<TransactionModel> transactions) {
    final now = DateTime.now();
    final weekData = List.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));
      return DailyData(
        day: _getDayAbbreviation(date.weekday),
        income: 0,
        expenses: 0,
      );
    });

    // Заполняем реальными данными за последние 7 дней
    final oneWeekAgo = now.subtract(const Duration(days: 7));

    for (final transaction in transactions) {
      if (transaction.date.isAfter(oneWeekAgo)) {
        final dayIndex = 6 - (now.difference(transaction.date).inDays);
        if (dayIndex >= 0 && dayIndex < 7) {
          if (transaction.isExpense) {
            weekData[dayIndex].expenses += transaction.amount;
          } else {
            weekData[dayIndex].income += transaction.amount;
          }
        }
      }
    }

    return weekData;
  }

  String _getDayAbbreviation(int weekday) {
    switch (weekday) {
      case 1: return 'ПН';
      case 2: return 'ВТ';
      case 3: return 'СР';
      case 4: return 'ЧТ';
      case 5: return 'ПТ';
      case 6: return 'СБ';
      case 7: return 'ВС';
      default: return '';
    }
  }

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]} ',
    );
  }

  double get _maxChartValue {
    if (_weeklyData.isEmpty) return 1000;
    final maxIncome = _weeklyData.map((e) => e.income).reduce(max);
    final maxExpenses = _weeklyData.map((e) => e.expenses).reduce(max);
    return (maxIncome > maxExpenses ? maxIncome : maxExpenses) * 1.2;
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
              const Padding(
                padding: EdgeInsets.all(24.0),
                child: Center(
                  child: Text(
                    'Аналитика',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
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
                        // Периоды (Daily, Weekly, Monthly, Year)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFC8E6C9),
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              ..._periods.map((period) =>
                                  _buildPeriodItem(
                                      period,
                                      isActive: period == _selectedPeriod
                                  )
                              ).toList(),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        // Income & Expenses
                        const Text(
                          'Income & Expenses',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 20),
                        // График с вертикальными значениями
                        Container(
                          height: 220,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFC8E6C9),
                            borderRadius: BorderRadius.circular(25),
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
                              // Вертикальные значения и столбцы
                              Expanded(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Вертикальные подписи
                                    Column(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('${_formatCurrency(_maxChartValue)}', style: const TextStyle(fontSize: 10, color: Colors.black54)),
                                        Text('${_formatCurrency(_maxChartValue * 0.66)}', style: const TextStyle(fontSize: 10, color: Colors.black54)),
                                        Text('${_formatCurrency(_maxChartValue * 0.33)}', style: const TextStyle(fontSize: 10, color: Colors.black54)),
                                        const Text('0', style: TextStyle(fontSize: 10, color: Colors.black54)),
                                      ],
                                    ),
                                    const SizedBox(width: 10),
                                    // Столбцы графика
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Expanded(
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                                              children: [
                                                ..._weeklyData.map((dayData) =>
                                                    _buildChartColumn(dayData)
                                                ).toList(),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Дни недели
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  ..._weeklyData.map((dayData) =>
                                      Text(dayData.day, style: const TextStyle(fontSize: 12, color: Colors.black54))
                                  ).toList(),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        // Доход и расход (без фона, со стрелками)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              // Доход со стрелкой вверх
                              Column(
                                children: [
                                  // Стрелка вверх зеленого цвета
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF1DE9B6),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.arrow_upward,
                                      size: 20,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Доход',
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
                              // Расход со стрелкой вниз синего цвета
                              Column(
                                children: [
                                  // Стрелка вниз синего цвета
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: const BoxDecoration(
                                      color: Colors.blue,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.arrow_downward,
                                      size: 20,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Расход',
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
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        // Распределение по категориям
                        const Text(
                          'Расходы по категориям',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Категории расходов
                        ..._buildCategoryExpenses(),
                        const SizedBox(height: 30),
                        // Мои цели
                        const Text(
                          'Мои Цели',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Прогресс целей с синим фоном и заполнением
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildGoalProgress(
                              percentage: _totalIncome > 0 ? ((_totalIncome - _totalExpenses) / _totalIncome * 100).clamp(0, 100).toInt() : 0,
                              title: 'Накопления',
                            ),
                            _buildGoalProgress(
                              percentage: _categoryExpenses.isNotEmpty
                                  ? ((_categoryExpenses['Продукты'] ?? 0) / _totalExpenses * 100).clamp(0, 100).toInt()
                                  : 0,
                              title: 'Экономия',
                            ),
                          ],
                        ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Навигационная панель поверх контента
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
                    // 1. Дом - ведет на HomeScreen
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

                    // 2. Лупа - активна
                    _buildNavItem(
                      icon: Icons.search,
                      isActive: _currentIndex == 1,
                      onTap: () {
                        setState(() => _currentIndex = 1);
                      },
                    ),

                    // 3. Две стрелки (импорт/экспорт) - ведет на TranzakScreen
                    _buildCustomNavItem(
                      child: const Icon(
                        Icons.compare_arrows,
                        size: 24,
                      ),
                      isActive: _currentIndex == 2,
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const TranzakScreen()),
                        );
                      },
                    ),

                    // 4. Ромб с линиями - ведет на TselScreen
                    _buildCustomNavItem(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Ромб
                          Transform.rotate(
                            angle: 0.785,
                            child: const Icon(
                              Icons.square,
                              size: 18,
                            ),
                          ),
                          const SizedBox(height: 2),
                          // Две линии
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

                    // 5. Профиль - ведет на ProfileScreen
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

  Widget _buildPeriodItem(String text, {bool isActive = false}) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPeriod = text;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1DE9B6) : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isActive ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildChartColumn(DailyData dayData) {
    final maxHeight = 120.0;
    final incomeHeight = dayData.income / _maxChartValue * maxHeight;
    final expensesHeight = dayData.expenses / _maxChartValue * maxHeight;

    return Column(
      children: [
        // Столбцы доходов и расходов
        Container(
          height: maxHeight,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // Доходы (бирюзовый)
              if (incomeHeight > 0)
                Container(
                  width: 12,
                  height: incomeHeight,
                  margin: const EdgeInsets.only(bottom: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1DE9B6),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              // Расходы (синий)
              if (expensesHeight > 0)
                Container(
                  width: 12,
                  height: expensesHeight,
                  margin: const EdgeInsets.only(bottom: 2),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildCategoryExpenses() {
    if (_categoryExpenses.isEmpty) {
      return [
        const Center(
          child: Text(
            'Нет данных о расходах',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
        ),
      ];
    }

    final sortedCategories = _categoryExpenses.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sortedCategories.take(4).map((entry) {
      final percentage = _totalExpenses > 0 ? (entry.value / _totalExpenses * 100) : 0;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFC8E6C9),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            children: [
              // Название категории
              Expanded(
                child: Text(
                  entry.key,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ),
              // Процент
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 16),
              // Сумма
              Text(
                '${_formatCurrency(entry.value)} ₽',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget _buildGoalProgress({required int percentage, required String title}) {
    return Column(
      children: [
        // Круг прогресса с синим фоном и заполнением
        Stack(
          alignment: Alignment.center,
          children: [
            // Синий фон круга
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
            ),
            // Заполнение прогресса (белый сектор)
            SizedBox(
              width: 80,
              height: 80,
              child: CustomPaint(
                painter: _ProgressPainter(percentage: percentage),
              ),
            ),
            // Процент текста
            Text(
              '$percentage%',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ],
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

// Модель для дневных данных
class DailyData {
  final String day;
  double income;
  double expenses;

  DailyData({
    required this.day,
    required this.income,
    required this.expenses,
  });
}

// Кастомный painter для отрисовки прогресса круга
class _ProgressPainter extends CustomPainter {
  final int percentage;

  _ProgressPainter({required this.percentage});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Рисуем сектор прогресса
    final path = Path()
      ..moveTo(center.dx, center.dy)
      ..lineTo(center.dx, center.dy - radius)
      ..arcTo(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        -2 * pi * (percentage / 100),
        true,
      )
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}