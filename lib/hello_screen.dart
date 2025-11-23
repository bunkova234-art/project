import 'package:flutter/material.dart';
import 'registration_screen.dart'; // Импортируем страницу регистрации
import 'auth_screen.dart';
class HelloScreen extends StatelessWidget {
  const HelloScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE0F2F1), // Мятный цвет фона
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Кастомный логотип с тремя блоками и ломаной линией-стрелкой
                Container(
                  width: 150, // Еще больше увеличенный размер логотипа
                  height: 150, // Еще больше увеличенный размер логотипа
                  child: CustomPaint(
                    painter: _FinWiseLogoPainter(),
                  ),
                ),

                const SizedBox(height: 25),

                // Название приложения
                const Text(
                  'FinWise',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1DE9B6), // Новый цвет для названия
                  ),
                ),

                const SizedBox(height: 60),

                // Кнопка Зарегистрироваться - ведет на registration_screen.dart
                SizedBox(
                  width: 250, // Новая длина кнопки
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const RegistrationScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1DE9B6), // Новый цвет для кнопки
                      foregroundColor: Colors.black, // Черный текст для контраста
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 4,
                    ),
                    child: const Text(
                      'Зарегистрироваться',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Кнопка Войти - ведет на auth_screen.dart
                SizedBox(
                  width: 250, // Новая длина кнопки
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const AuthScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC8E6C9), // Новый цвет для кнопки
                      foregroundColor: Colors.black, // Черный текст для контраста
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 4,
                    ),
                    child: const Text(
                      'Войти',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Кастомный painter для рисования логотипа с тремя блоками и ломаной линией
class _FinWiseLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final blockPaint = Paint()
      ..color = const Color(0xFF1DE9B6) // Цвет блоков как у названия
      ..style = PaintingStyle.fill;

    final linePaint = Paint()
      ..color = const Color(0xFF1DE9B6) // Цвет линии как у блоков
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5 // Толще для большего логотипа
      ..strokeCap = StrokeCap.round;

    final double blockWidth = size.width * 0.22;
    final double blockHeight = size.height * 0.45; // Значительно более высокие блоки
    final double spacing = size.width * 0.16;

    // Рисуем три блока разной высоты
    final double block1Height = blockHeight * 0.5;
    final double block2Height = blockHeight * 0.75;
    final double block3Height = blockHeight * 1.0;

    final double startX = (size.width - (blockWidth * 3 + spacing * 2)) / 2;
    final double baseY = size.height * 0.9;

    // Первый блок (самый низкий)
    canvas.drawRect(
      Rect.fromPoints(
        Offset(startX, baseY - block1Height),
        Offset(startX + blockWidth, baseY),
      ),
      blockPaint,
    );

    // Второй блок (средний)
    canvas.drawRect(
      Rect.fromPoints(
        Offset(startX + blockWidth + spacing, baseY - block2Height),
        Offset(startX + blockWidth * 2 + spacing, baseY),
      ),
      blockPaint,
    );

    // Третий блок (самый высокий)
    canvas.drawRect(
      Rect.fromPoints(
        Offset(startX + (blockWidth + spacing) * 2, baseY - block3Height),
        Offset(startX + (blockWidth + spacing) * 2 + blockWidth, baseY),
      ),
      blockPaint,
    );

    // Рисуем ломаную линию-стрелку с изломом на втором блоке
    final path = Path();

    // Начинаем от первого блока
    final point1X = startX + blockWidth / 2;
    final point1Y = baseY - block1Height;

    // Переходим ко второму блоку (излом здесь)
    final point2X = startX + blockWidth + spacing + blockWidth / 2;
    final point2Y = baseY - block2Height;

    // Переходим к третьему блоку
    final point3X = startX + (blockWidth + spacing) * 2 + blockWidth / 2;
    final point3Y = baseY - block3Height;

    // Завершаем стрелкой вверх от третьего блока
    final arrowTopY = point3Y - 20;

    // Рисуем ломаную линию с явным изломом
    path.moveTo(point1X, point1Y);
    path.lineTo(point2X, point2Y); // Первый отрезок до второго блока
    path.lineTo(point3X, point3Y); // Второй отрезок до третьего блока
    path.lineTo(point3X, arrowTopY); // Вертикальная линия вверх

    // Рисуем саму линию
    canvas.drawPath(path, linePaint);

    // Рисуем стрелку на конце (еще больше для большего логотипа)
    final arrowPath = Path();
    arrowPath.moveTo(point3X, arrowTopY);
    arrowPath.lineTo(point3X - 8, arrowTopY + 10);
    arrowPath.lineTo(point3X + 8, arrowTopY + 10);
    arrowPath.close();

    canvas.drawPath(arrowPath, blockPaint);

    // Добавляем маленькие кружки в точках излома для акцента
    final circlePaint = Paint()
      ..color = const Color(0xFF1DE9B6)
      ..style = PaintingStyle.fill;

    // Кружок на втором блоке (точка излома)
    canvas.drawCircle(Offset(point2X, point2Y), 4, circlePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}