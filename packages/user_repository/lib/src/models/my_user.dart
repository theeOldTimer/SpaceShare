import '../entities/entities.dart';

class MyUser {
  final String userId;
  final String email;
  final String name;
  final String? picture; // Added to support profile photos and initials logic

  const MyUser({
    required this.userId,
    required this.email,
    required this.name,
    this.picture, // Optional field
  });

  static const empty = MyUser(userId: '', email: '', name: '', picture: '');

  // Converts Model to Entity to be sent to Firestore
  MyUserEntity toEntity() {
    return MyUserEntity(
      userId: userId,
      email: email,
      name: name,
      picture: picture,
    );
  }

  // Converts Entity back to Model for the BLoC/UI
  static MyUser fromEntity(MyUserEntity entity) {
    return MyUser(
      userId: entity.userId,
      email: entity.email,
      name: entity.name,
      picture: entity.picture,
    );
  }
}
