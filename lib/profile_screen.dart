import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'home_screen.dart';
import 'nastroiki_screen.dart';
import 'tranzak_screen.dart';
import 'thel_screen.dart';
import 'analitic_screen.dart';
import 'services/auth_service.dart';
import 'models/user_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _currentIndex = 4; // Индекс для профиля
  final AuthService _authService = AuthService();
  UserModel? _currentUser;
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
        final response = await Supabase.instance.client
            .from('profiles')
            .select()
            .eq('id', user.id)
            .single();

        setState(() {
          _currentUser = UserModel.fromJson(response as Map<String, dynamic>);
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Ошибка загрузки данных пользователя: $e');
      setState(() {
        _isLoading = false;
      });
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
              // Верхняя часть с заголовком
              Container(
                color: const Color(0xFF1DE9B6),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Row(
                      children: [
                        // Кнопка назад не нужна на главной странице профиля
                        const SizedBox(width: 48), // Занимаем место для выравнивания
                        const Expanded(
                          child: Center(
                            child: Text(
                              'Профиль',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 48), // Занимаем место для выравнивания
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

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
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24.0, 60.0, 24.0, 100.0), // Увеличен нижний отступ
                    child: Column(
                      children: [
                        // Аватар профиля (точно как на странице настроек)
                        Container(
                          width: 80,
                          height: 80,
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.person,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Имя пользователя из базы данных
                        Text(
                          _isLoading
                              ? 'Загрузка...'
                              : _currentUser != null
                              ? _currentUser!.username
                              : 'Пользователь',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Email из базы данных
                        Text(
                          _isLoading
                              ? 'Загрузка...'
                              : _currentUser != null
                              ? _currentUser!.email
                              : 'email@example.com',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),

                        const SizedBox(height: 30),

                        // Меню профиля (без фона и разделителей)
                        _buildProfileMenu(),

                        const SizedBox(height: 80), // Увеличен отступ для навигации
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

                    // 5. Профиль - активна
                    _buildNavItem(
                      icon: Icons.person,
                      isActive: _currentIndex == 4,
                      onTap: () {
                        setState(() => _currentIndex = 4);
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

  // Меню профиля (без фона и разделителей)
  Widget _buildProfileMenu() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          // Редактировать профиль
          _buildMenuItem(
            icon: Icons.edit,
            iconBackground: Colors.blue,
            title: 'Редактировать Профиль',
            onTap: () {
              // Действие при нажатии на редактирование профиля
            },
          ),

          const SizedBox(height: 25),

          // Настройки
          _buildMenuItem(
            icon: Icons.settings,
            iconBackground: Colors.blue,
            title: 'Настройки',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => NastroikiScreen(user: _currentUser)),
              );
            },
          ),

          const SizedBox(height: 25),

          // Выход
          _buildMenuItem(
            icon: Icons.exit_to_app,
            iconBackground: Colors.blue,
            title: 'Выход',
            onTap: () {
              _showLogoutDialog();
            },
          ),
        ],
      ),
    );
  }

  // Элемент меню (без фона и стрелки)
  Widget _buildMenuItem({
    required IconData icon,
    required Color iconBackground,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            // Иконка с синим фоном
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 24,
                color: Colors.white,
              ),
            ),

            const SizedBox(width: 16),

            // Текст
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Диалог выхода
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Выход'),
          content: const Text('Вы уверены, что хотите выйти?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _authService.signOut();
                // Здесь можно добавить навигацию на экран входа
              },
              child: const Text('Выйти'),
            ),
          ],
        );
      },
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