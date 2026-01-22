import '../entities/entities.dart'; // Ensure you export the entity

class MyUser {
  final String userId;
  final String email;
  final String name;

  const MyUser({
    required this.userId,
    required this.email,
    required this.name,
  });

  static const empty = MyUser(userId: '', email: '', name: '');

  // Converts Model to Entity to be sent to Firestore
  MyUserEntity toEntity() {
    return MyUserEntity(
      userId: userId,
      email: email,
      name: name,
    );
  }

  // Converts Entity back to Model for the BLoC/UI
  static MyUser fromEntity(MyUserEntity entity) {
    return MyUser(
      userId: entity.userId,
      email: entity.email,
      name: entity.name,
    );
  }
}