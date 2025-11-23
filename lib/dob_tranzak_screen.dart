import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'tranzak_screen.dart';
import 'analitic_screen.dart';
import 'services/transaction_service.dart';
import 'services/auth_service.dart';

class DobTranzakScreen extends StatefulWidget {
  final String? goalId; // ID цели, если транзакция для цели
  final String? goalTitle; // Название цели

  const DobTranzakScreen({super.key, this.goalId, this.goalTitle});

  @override
  State<DobTranzakScreen> createState() => _DobTranzakScreenState();
}

class _DobTranzakScreenState extends State<DobTranzakScreen> {
  final TransactionService _transactionService = TransactionService();
  final AuthService _authService = AuthService();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  int _selectedType = 0; // 0 - Расход, 1 - Доход, 2 - Цель
  bool _isLoading = false;

  // Список категорий
  final List<String> _expenseCategories = [
    'Продукты',
    'Транспорт',
    'Жилье',
    'Развлечения',
    'Здоровье',
    'Одежда',
    'Образование',
    'Другое'
  ];

  final List<String> _incomeCategories = [
    'Зарплата',
    'Инвестиции',
    'Подарок',
    'Возврат',
    'Другое'
  ];

  final List<String> _goalCategories = [
    'Путешествия',
    'Машина',
    'Новый Дом',
    'Свадьба',
    'Образование',
    'Другое'
  ];

  @override
  void initState() {
    super.initState();

    // Если передан goalId, устанавливаем тип "Цель" и предзаполняем данные
    if (widget.goalId != null && widget.goalTitle != null) {
      _selectedType = 2;
      _titleController.text = 'Внесение в цель: ${widget.goalTitle!}';
      _categoryController.text = widget.goalTitle!;
    } else {
      _categoryController.text = _expenseCategories.first;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  List<String> get _currentCategories {
    switch (_selectedType) {
      case 0: return _expenseCategories;
      case 1: return _incomeCategories;
      case 2: return _goalCategories;
      default: return _expenseCategories;
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveTransaction() async {
    if (_titleController.text.isEmpty ||
        _amountController.text.isEmpty ||
        _categoryController.text.isEmpty) {
      _showErrorDialog('Заполните все обязательные поля');
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      _showErrorDialog('Введите корректную сумму');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = _authService.currentUser;
      if (user == null) {
        throw Exception('Пользователь не авторизован');
      }

      // Для целей устанавливаем isExpense = true (расход), isGoal = true
      // Для обычных транзакций: расход (isExpense = true), доход (isExpense = false)
      final bool isExpense = _selectedType == 0 || _selectedType == 2; // Расход или Цель
      final bool isGoal = _selectedType == 2;

      await _transactionService.createTransaction(
        title: _titleController.text.trim(),
        amount: amount,
        category: _categoryController.text.trim(),
        date: _selectedDate,
        description: _descriptionController.text.trim(),
        isExpense: isExpense, // Цель = расход
        isGoal: isGoal, // Только для целей
        userId: user.id,
        goalId: widget.goalId, // ID цели если есть
      );

      if (mounted) {
        // Если это транзакция для цели, возвращаемся на экран цели
        if (widget.goalId != null) {
          Navigator.pop(context); // Просто закрываем текущий экран
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const TranzakScreen()),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Ошибка сохранения: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Ошибка'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь',
      'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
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
                          Navigator.pop(context);
                        },
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.goalId != null ? 'Внесение в цель' : 'Новая транзакция',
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
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24.0, 32.0, 24.0, 24.0),
                    child: Column(
                      children: [
                        // Тип транзакции (Расход/Доход/Цель)
                        if (widget.goalId == null) // Показываем выбор типа только если не для цели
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
                                _buildTypeButton('Расход', 0),
                                _buildTypeButton('Доход', 1),
                                _buildTypeButton('Цель', 2),
                              ],
                            ),
                          ),
                        if (widget.goalId == null) const SizedBox(height: 20),
                        // Поле Название
                        _buildInputField(
                          label: 'Название *',
                          controller: _titleController,
                          hint: widget.goalId != null ? 'Внесение средств' : 'Например: Продукты',
                          readOnly: widget.goalId != null, // Если цель, то нельзя менять
                        ),
                        const SizedBox(height: 20),
                        // Поле Категория с выпадающим списком
                        if (widget.goalId == null) // Для целей категория предустановлена
                          _buildCategoryField(),
                        if (widget.goalId == null) const SizedBox(height: 20),
                        // Поле Дата
                        _buildDateField(),
                        const SizedBox(height: 20),
                        // Поле Сумма
                        _buildInputField(
                          label: 'Сумма *',
                          controller: _amountController,
                          hint: '0',
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 20),
                        // Поле Описание
                        _buildDescriptionField(),
                        const SizedBox(height: 40),
                        // Кнопка Сохранить
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _saveTransaction,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1DE9B6),
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              elevation: 4,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                              ),
                            )
                                : Text(
                              widget.goalId != null ? 'Внести средства' : 'Сохранить',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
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

  Widget _buildTypeButton(String text, int type) {
    final isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedType = type;
          _categoryController.text = _currentCategories.first;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1DE9B6) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: hint,
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            keyboardType: keyboardType,
            readOnly: readOnly,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 8.0, bottom: 8.0),
          child: Text(
            'Категория *',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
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
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _categoryController.text.isNotEmpty ? _categoryController.text : _currentCategories.first,
              isExpanded: true,
              items: _currentCategories.map((String category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(
                    category,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _categoryController.text = newValue!;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 8.0, bottom: 8.0),
          child: Text(
            'Дата',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
        GestureDetector(
          onTap: () => _selectDate(context),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
              children: [
                Text(
                  _formatDate(_selectedDate),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.calendar_today, size: 20, color: Colors.black),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 8.0, bottom: 8.0),
          child: Text(
            'Описание',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
          child: TextField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              hintText: 'Введите описание (необязательно)',
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black,
            ),
            maxLines: 3,
          ),
        ),
      ],
    );
  }
}