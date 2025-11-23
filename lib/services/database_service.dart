import 'package:supabase_flutter/supabase_flutter.dart';

class DatabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // ============ СОЗДАНИЕ ПРОФИЛЯ ============
  Future<void> createUserProfile({
    required String userId,
    required String email,
    required String username,
    required String mobileNumber,
    required String dateOfBirth,
    required String familyName,
  }) async {
    try {
      print('📝 Создание профиля для пользователя: $userId');

      final response = await _client.from('profiles').insert({
        'id': userId,
        'email': email.trim(),
        'username': username,
        'mobile_number': mobileNumber,
        'date_of_birth': _parseDateOfBirth(dateOfBirth),
        'family_name': familyName,
      }).select();

      print('✅ Профиль создан: $response');
    } catch (e) {
      print('❌ Ошибка создания профиля: $e');
      rethrow;
    }
  }

  // ============ ПОЛУЧЕНИЕ ПРОФИЛЯ ============
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      return response;
    } catch (e) {
      print('❌ Ошибка получения профиля: $e');
      return null;
    }
  }

  // ============ ВСПОМОГАТЕЛЬНЫЕ МЕТОДЫ ============
  String _parseDateOfBirth(String dob) {
    try {
      final parts = dob.split('/').map((part) => part.trim()).toList();
      if (parts.length == 3) {
        final day = parts[0].padLeft(2, '0');
        final month = parts[1].padLeft(2, '0');
        final year = parts[2];
        return '$year-$month-$day';
      }
      return dob;
    } catch (e) {
      return dob;
    }
  }
}