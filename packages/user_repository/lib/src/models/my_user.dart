import '../entities/entities.dart';
import 'package:equatable/equatable.dart';

class MyUser extends Equatable {
  final String userId;
  final String email;
  final String name;
  final String? picture;
  final String? phoneNumber;

  const MyUser({
    required this.userId,
    required this.email,
    required this.name,
    this.picture,
    this.phoneNumber,
  });

  /// Represents an unauthenticated or empty user state.
  static const empty = MyUser(
    userId: '',
    email: '',
    name: '',
    picture: '',
    phoneNumber: '',
  );

  /// Helper method to create a new instance with updated fields.
  MyUser copyWith({
    String? userId,
    String? email,
    String? name,
    String? picture,
    String? phoneNumber,
  }) {
    return MyUser(
      userId: userId ?? this.userId,
      email: email ?? this.email,
      name: name ?? this.name,
      picture: picture ?? this.picture,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }

  /// NEW: Creates a MyUser instance from a Supabase Map (JSON).
  /// This matches the column names in your PostgreSQL 'profiles' table.
  factory MyUser.fromMap(Map<String, dynamic> map, {String? email}) {
    return MyUser(
      userId: map['id'] ?? '',
      email:
          email ??
          '', // Email usually comes from Supabase Auth, not the profile table
      name: map['full_name'] ?? '',
      picture: map['avatar_url'],
      phoneNumber: map['phone_number'],
    );
  }

  /// NEW: Converts Model to a Map for Supabase insertion/updates.
  Map<String, dynamic> toMap() {
    return {
      'id': userId,
      'full_name': name,
      'avatar_url': picture,
      'phone_number': phoneNumber,
    };
  }

  /// Converts Model to Entity (Kept for compatibility with your existing structure).
  MyUserEntity toEntity() {
    return MyUserEntity(
      userId: userId,
      email: email,
      name: name,
      picture: picture,
      phoneNumber: phoneNumber,
    );
  }

  /// Converts Entity back to Model for the BLoC/UI.
  static MyUser fromEntity(MyUserEntity entity) {
    return MyUser(
      userId: entity.userId,
      email: entity.email,
      name: entity.name,
      picture: entity.picture,
      phoneNumber: entity.phoneNumber,
    );
  }

  @override
  List<Object?> get props => [userId, email, name, picture, phoneNumber];
}
