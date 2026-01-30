import 'package:equatable/equatable.dart';

class MyUserEntity extends Equatable {
  final String userId;
  final String email;
  final String name;
  final String? picture;
  final String? phoneNumber;

  const MyUserEntity({
    required this.userId,
    required this.email,
    required this.name,
    this.picture,
    this.phoneNumber,
  });

  /// 1. Convert Map (from Supabase/PostgreSQL) to Entity
  /// This maps PostgreSQL snake_case columns to Dart camelCase.
  static MyUserEntity fromMap(Map<String, dynamic> data) {
    return MyUserEntity(
      userId: data['id'] ?? '', // Primary key in your SQL script
      email: data['email'] ?? '',
      name: data['full_name'] ?? '', // Maps from SQL 'full_name'
      picture: data['avatar_url'], // Maps from SQL 'avatar_url'
      phoneNumber: data['phone_number'],
    );
  }

  /// 2. Convert Entity to Map (to save into Supabase)
  /// Use this for .insert() or .update() calls.
  Map<String, dynamic> toMap() {
    return {
      'id': userId,
      'full_name': name,
      'avatar_url': picture,
      'phone_number': phoneNumber,
      // Note: email is usually handled by Supabase Auth,
      // not stored directly in the profiles table.
    };
  }

  @override
  List<Object?> get props => [userId, email, name, picture, phoneNumber];
}
