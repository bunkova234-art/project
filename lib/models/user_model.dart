import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String username;
  final String email;
  final String mobileNumber;
  final String dateOfBirth;
  final String familyName; // Добавлено поле для названия семьи
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.mobileNumber,
    required this.dateOfBirth,
    required this.familyName, // Обязательное поле
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      mobileNumber: json['mobile_number'] ?? '',
      dateOfBirth: json['date_of_birth'] ?? '',
      familyName: json['family_name'] ?? '', // Получаем из базы
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'mobile_number': mobileNumber,
      'date_of_birth': dateOfBirth,
      'family_name': familyName, // Сохраняем в базу
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    id,
    username,
    email,
    mobileNumber,
    dateOfBirth,
    familyName, // Добавляем в props
    createdAt,
  ];
}