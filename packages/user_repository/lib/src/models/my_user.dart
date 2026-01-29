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
    phoneNumber: ''
  );

  /// Helper method to create a new instance with updated fields.
  /// This fixes the "copyWith isn't defined" error in ProfileScreen.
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

  /// Converts Model to Entity to be sent to Firestore.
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