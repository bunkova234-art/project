import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'profile_screen.dart';
import 'tranzak_screen.dart';
import 'thel_screen.dart';
import 'analitic_screen.dart';
import 'services/auth_service.dart';
import 'services/transaction_service.dart';
import 'models/user_model.dart';
import 'models/transaction_model.dart';

class HalfCircleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.arcTo(
      Rect.fromCircle(center: Offset(size.width / 2, size.height / 2), radius: size.width / 2),
      0,
      -3.14,
      true,
    );
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final AuthService _authService = AuthService();
  final TransactionService _transactionService = TransactionService();

  UserModel? _currentUser;
  List<TransactionModel> _recentTransactions = [];
  double _totalIncome = 0;
  double _totalExpenses = 0;
  double _currentBalance = 0;
  double _lastWeekIncome = 0;
  double _lastWeekExpenses = 0;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        // Загружаем данные пользователя
        final userResponse = await Supabase.instance.client
            .from('profiles')
            .select()
            .eq('id', user.id)
            .single();

        setState(() {
          _currentUser = UserModel.fromJson(userResponse as Map<String, dynamic>);
        });

        // Загружаем транзакции и рассчитываем статистику
        await _loadTransactionsAndStatistics(user.id);
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Ошибка загрузки данных: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadTransactionsAndStatistics(String userId) async {
    try {
      final transactions = await _transactionService.getUserTransactions(userId);

      // Берем 4 последние транзакции
      final recentTransactions = transactions.take(4).toList();

      // Рассчитываем статистику
      double totalIncome = 0;
      double totalExpenses = 0;
      double lastWeekIncome = 0;
      double lastWeekExpenses = 0;

      final now = DateTime.now();
      final oneWeekAgo = now.subtract(const Duration(days: 7));

      for (final transaction in transactions) {
        if (transaction.isExpense) {
          totalExpenses += transaction.amount;
          if (transaction.date.isAfter(oneWeekAgo)) {
            lastWeekExpenses += transaction.amount;
          }
        } else {
          totalIncome += transaction.amount;
          if (transaction.date.isAfter(oneWeekAgo)) {
            lastWeekIncome += transaction.amount;
          }
        }
      }

      setState(() {
        _recentTransactions = recentTransactions;
        _totalIncome = totalIncome;
        _totalExpenses = totalExpenses;
        _currentBalance = totalIncome - totalExpenses;
        _lastWeekIncome = lastWeekIncome;
        _lastWeekExpenses = lastWeekExpenses;
        _isLoading = false;
      });
    } catch (e) {
      print('Ошибка загрузки транзакций: $e');
      setState(() {
        _isLoading = false;
      });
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
    return Scaffold(
      backgroundColor: const Color(0xFF1DE9B6),
      body: Stack(
        children: [
          Column(
            children: [
              // Верхняя часть с изумрудным фоном
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Center(
                        child: Text(
                          'FinWise',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),

                    // Приветствие пользователя
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Text(
                        _isLoading
                            ? 'Загрузка...'
                            : _currentUser != null
                            ? 'Привет, ${_currentUser!.username}!'
                            : 'Добро пожаловать!',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Блок с доходами, расходами и балансом на изумрудном фоне
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(horizontal: 24.0),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          // Доходы и расходы с разделительной чертой
                          Row(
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
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 40,
                                color: Colors.white.withOpacity(0.5),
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
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Общий баланс
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Column(
                                children: [
                                  Text(
                                    'Общий Баланс',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                ],
                              ),
                            ],
                          ),
                          Text(
                            '${_formatCurrency(_currentBalance)} ₽',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Мятный блок до самого низа экрана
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
                        // Блок с экономией, доходом и расходами за неделю
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1DE9B6),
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Stack(
                                      children: [
                                        Container(
                                          width: 60,
                                          height: 60,
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        ClipPath(
                                          clipper: HalfCircleClipper(),
                                          child: Container(
                                            width: 60,
                                            height: 60,
                                            decoration: const BoxDecoration(
                                              color: Colors.blue,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ),
                                        Positioned.fill(
                                          child: Center(
                                            child: Icon(
                                              Icons.savings,
                                              size: 28,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'Экономия',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${_formatCurrency(_currentBalance)} ₽',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 80,
                                color: Colors.white.withOpacity(0.5),
                                margin: const EdgeInsets.symmetric(horizontal: 16),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.arrow_upward,
                                          size: 24,
                                          color: Colors.black,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Доход за неделю',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.black,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${_formatCurrency(_lastWeekIncome)} ₽',
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Container(
                                      height: 1,
                                      width: double.infinity,
                                      color: Colors.white.withOpacity(0.5),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.arrow_downward,
                                          size: 24,
                                          color: Colors.black,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Расходы за неделю',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.black,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${_formatCurrency(_lastWeekExpenses)} ₽',
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        // Заголовок последних транзакций
                        const Row(
                          children: [
                            Text(
                              'Последние транзакции',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Список последних транзакций
                        if (_recentTransactions.isEmpty)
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
                          ..._recentTransactions.map((transaction) =>
                              Column(
                                children: [
                                  _buildTransactionItem(transaction: transaction),
                                  const SizedBox(height: 16),
                                ],
                              ),
                          ).toList(),

                        // Кнопка "Все транзакции"
                        if (_recentTransactions.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 16.0),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(builder: (context) => const TranzakScreen()),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  foregroundColor: const Color(0xFF1DE9B6),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                    side: const BorderSide(
                                      color: Color(0xFF1DE9B6),
                                      width: 2,
                                    ),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  elevation: 0,
                                ),
                                child: const Text(
                                  'Все транзакции',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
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
                    _buildNavItem(
                      icon: Icons.home,
                      isActive: _currentIndex == 0,
                      onTap: () {
                        setState(() => _currentIndex = 0);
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
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const TranzakScreen()),
                        );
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
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const ThelScreen()),
                        );
                      },
                    ),
                    _buildNavItem(
                      icon: Icons.person,
                      isActive: _currentIndex == 4,
                      onTap: () {
                        Navigator.push(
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

          // Информация о транзакции БЕЗ ФОНА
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