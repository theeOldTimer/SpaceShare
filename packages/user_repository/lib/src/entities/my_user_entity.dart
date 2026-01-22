import 'package:equatable/equatable.dart';

class MyUserEntity extends Equatable {
  final String userId;
  final String email;
  final String name;

  const MyUserEntity({
    required this.userId,
    required this.email,
    required this.name,
  });

  // 1. Convert Map (from Firestore) to Entity
  static MyUserEntity fromDocument(Map<String, dynamic> doc) {
    return MyUserEntity(
      userId: doc['userId'] ?? '',
      email: doc['email'] ?? '',
      name: doc['name'] ?? '',
    );
  }

  // 2. Convert Entity to Map (to save into Firestore)
  Map<String, dynamic> toDocument() {
    return {
      'userId': userId,
      'email': email,
      'name': name,
    };
  }

  @override
  List<Object?> get props => [userId, email, name];
}