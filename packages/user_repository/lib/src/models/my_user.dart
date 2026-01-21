import '../entities/entities.dart';

class MyUser {
  final String userId; // Add 'final'
  final String email;  // Add 'final'
  final String name;   // Add 'final'

  const MyUser({       // Add 'const' here
    required this.userId,
    required this.email,
    required this.name,
  });
  
  static const empty = MyUser(userId: '', email: '', name: '');
  // ... rest of your code ...


  MyUserEntity toEntity() {
    return MyUserEntity(
      userId: userId,
      email: email,
      name: name,
    );
  }

  static MyUser fromEntity(MyUserEntity entity) {
    return MyUser(
      userId: entity.userId,
      email: entity.email,
      name: entity.name,
    );
  }
}