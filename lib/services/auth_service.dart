import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../config/supabase_config.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<UserModel?> signUp({
    required String username,
    required String email,
    required String mobileNumber,
    required String dateOfBirth,
    required String password,
    required String familyName,
  }) async {
    try {
      print('Начало регистрации для: $email');

      // 1. Регистрация в Supabase Auth
      final AuthResponse authResponse = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'username': username,
          'mobile_number': mobileNumber,
          'family_name': familyName,
        },
      );

      if (authResponse.user == null) {
        throw Exception('Ошибка регистрации: пользователь не создан');
      }

      print('Пользователь создан: ${authResponse.user!.id}');

      // 2. Создание записи в таблице profiles
      final userData = {
        'id': authResponse.user!.id,
        'username': username,
        'email': email,
        'mobile_number': mobileNumber,
        'date_of_birth': dateOfBirth,
        'family_name': familyName,
        'created_at': DateTime.now().toIso8601String(),
      };

      final response = await _client
          .from('profiles')
          .insert(userData)
          .select();

      if (response.isEmpty) {
        throw Exception('Ошибка создания профиля');
      }

      print('Профиль создан успешно');

      return UserModel.fromJson(response.first as Map<String, dynamic>);
    } catch (e) {
      print('Ошибка регистрации: $e');
      throw Exception('Ошибка регистрации: $e');
    }
  }

  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      print('Попытка входа для: $email');

      final AuthResponse authResponse = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (authResponse.user == null) {
        throw Exception('Неверный email или пароль');
      }

      print('Вход успешен: ${authResponse.user!.id}');

      // Получение данных пользователя
      final response = await _client
          .from('profiles')
          .select()
          .eq('id', authResponse.user!.id)
          .single();

      if (response == null) {
        throw Exception('Профиль пользователя не найден');
      }

      return UserModel.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      print('Ошибка входа: $e');
      throw Exception('Ошибка входа: $e');
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  User? get currentUser => _client.auth.currentUser;

  Stream<User?> get userStream => _client.auth.onAuthStateChange.map(
        (event) => event.session?.user,
  );
}