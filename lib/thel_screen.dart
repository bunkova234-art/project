import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math'; // Добавлен импорт для pi
import 'home_screen.dart';
import 'profile_screen.dart';
import 'tranzak_screen.dart';
import 'dob_thel_screen.dart';
import 'analitic_screen.dart';
import 'services/auth_service.dart';
import 'services/transaction_service.dart';

class ThelScreen extends StatefulWidget {
  const ThelScreen({super.key});

  @override
  State<ThelScreen> createState() => _ThelScreenState();
}

class _ThelScreenState extends State<ThelScreen> {
  int _currentIndex = 3; // Индекс для ромба с линиями
  final AuthService _authService = AuthService();
  final TransactionService _transactionService = TransactionService();

  // Список целей с реальными данными
  final List<Goal> _goals = [
    Goal(
      id: 'goal-1',
      title: 'Путешествия',
      targetAmount: 100000,
      icon: Icons.beach_access,
    ),
    Goal(
      id: 'goal-2',
      title: 'Новый Дом',
      targetAmount: 5000000,
      icon: Icons.home,
    ),
    Goal(
      id: 'goal-3',
      title: 'Машина',
      targetAmount: 1500000,
      icon: Icons.directions_car,
    ),
    Goal(
      id: 'goal-4',
      title: 'Свадьба',
      targetAmount: 300000,
      icon: Icons.favorite,
    ),
  ];

  Map<String, double> _goalProgress = {}; // Прогресс по целям
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGoalsProgress();
  }

  Future<void> _loadGoalsProgress() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        // Загружаем транзакции для расчета прогресса целей
        final transactions = await _transactionService.getUserTransactions(user.id);

        // Рассчитываем прогресс для каждой цели
        final Map<String, double> progress = {};

        for (final goal in _goals) {
          double savedAmount = 0;

          // Суммируем все транзакции для этой цели
          for (final transaction in transactions) {
            if (transaction.isGoal && transaction.category == goal.title) {
              savedAmount += transaction.amount;
            }
          }

          progress[goal.id] = savedAmount;
        }

        setState(() {
          _goalProgress = progress;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Ошибка загрузки прогресса целей: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Расчет процента выполнения цели
  int _calculatePercentage(String goalId) {
    final goal = _goals.firstWhere((g) => g.id == goalId);
    final savedAmount = _goalProgress[goalId] ?? 0;
    final percentage = (savedAmount / goal.targetAmount * 100).clamp(0, 100).toInt();
    return percentage;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1DE9B6),
      body: Stack(
        children: [
          Column(
            children: [
              // Увеличен отступ сверху для смещения заголовка вниз
              const SizedBox(height: 40),

              // Заголовок смещен ниже
              const Padding(
                padding: EdgeInsets.all(24.0),
                child: Center(
                  child: Text(
                    'Цели',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10), // Уменьшен отступ между заголовком и контентом

              // Основной мятный блок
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
                      children: [
                        // Первая строка целей
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Путешествия
                            _buildGoalItem(_goals[0]),
                            _buildGoalItem(_goals[1]),
                            _buildGoalItem(_goals[2]),
                          ],
                        ),

                        const SizedBox(height: 30),

                        // Вторая строка целей
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            _buildGoalItem(_goals[3]),
                          ],
                        ),

                        const SizedBox(height: 50),

                        // Кнопка Добавить цель
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              _showAddGoalDialog();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1DE9B6),
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              elevation: 4,
                            ),
                            child: const Text(
                              'Добавить цель',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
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

                    // 2. Лупа - ведет на AnaliticScreen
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

                    // 4. Ромб с линиями - активна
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
                        setState(() => _currentIndex = 3);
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

  // Виджет для элемента цели
  Widget _buildGoalItem(Goal goal) {
    final percentage = _calculatePercentage(goal.id);
    final savedAmount = _goalProgress[goal.id] ?? 0;

    return GestureDetector(
      onTap: () {
        // Переход на страницу конкретной цели
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DobThelScreen(
              goalTitle: goal.title,
              goalAmount: goal.targetAmount,
              goalId: goal.id,
            ),
          ),
        ).then((_) => _loadGoalsProgress()); // Обновляем прогресс после возвращения
      },
      child: Column(
        children: [
          // Иконка с синим фоном и прогрессом
          Stack(
            alignment: Alignment.center,
            children: [
              // Фоновый круг прогресса
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: CustomPaint(
                  painter: _GoalProgressPainter(percentage: percentage),
                ),
              ),
              // Основная иконка
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  goal.icon,
                  size: 35,
                  color: Colors.white,
                ),
              ),
              // Процент в углу
              if (percentage > 0)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFF1DE9B6),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$percentage%',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          // Название цели
          Text(
            goal.title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          // Прогресс текстом
          Text(
            '${savedAmount.toInt()}/${goal.targetAmount.toInt()} ₽',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  // Диалог добавления новой цели
  void _showAddGoalDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final TextEditingController titleController = TextEditingController();
        final TextEditingController amountController = TextEditingController();

        return AlertDialog(
          title: const Text('Новая цель'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Название цели',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Сумма цели (₽)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () {
                final title = titleController.text.trim();
                final amount = double.tryParse(amountController.text);

                if (title.isNotEmpty && amount != null && amount > 0) {
                  // Здесь можно добавить логику сохранения новой цели в базу
                  // Пока просто закрываем диалог
                  Navigator.of(context).pop();
                  _showSuccessMessage('Цель "$title" добавлена!');
                } else {
                  _showErrorMessage('Заполните все поля корректно');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1DE9B6),
                foregroundColor: Colors.black,
              ),
              child: const Text('Добавить'),
            ),
          ],
        );
      },
    );
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Виджет для элемента навигации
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

  // Виджет для кастомного элемента навигации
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

// Модель цели
class Goal {
  final String id;
  final String title;
  final double targetAmount;
  final IconData icon;

  const Goal({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.icon,
  });
}

// Кастомный painter для отрисовки прогресса цели
class _GoalProgressPainter extends CustomPainter {
  final int percentage;

  _GoalProgressPainter({required this.percentage});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1DE9B6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;

    // Рисуем дугу прогресса - исправленная строка с использованием pi из dart:math
    final sweepAngle = 2 * pi * (percentage / 100);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}