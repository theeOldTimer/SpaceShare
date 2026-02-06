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

  static const empty = MyUser(
    userId: '',
    email: '',
    name: '',
    picture: '',
    phoneNumber: '',
  );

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

  /// UPDATED: Matches your Supabase 'profiles' table columns
  factory MyUser.fromMap(Map<String, dynamic> map, {String? email}) {
    return MyUser(
      userId: map['id'] ?? '',
      email: email ?? '',
      name: map['full_name'] ?? '',
      picture: map['avatar_url'], // Maps avatar_url -> picture
      phoneNumber: map['phone'], // Maps phone -> phoneNumber
    );
  }

  /// UPDATED: Converts Model to Map for Supabase
  Map<String, dynamic> toMap() {
    return {
      'id': userId,
      'full_name': name,
      'avatar_url': picture,
      'phone': phoneNumber, // Uses 'phone' as the key for the DB
    };
  }

  MyUserEntity toEntity() {
    return MyUserEntity(
      userId: userId,
      email: email,
      name: name,
      picture: picture,
      phoneNumber: phoneNumber,
    );
  }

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
