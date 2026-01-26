import 'package:equatable/equatable.dart';

class MyUserEntity extends Equatable {
  final String userId;
  final String email;
  final String name;
  final String? picture; // Added to store the profile image URL

  const MyUserEntity({
    required this.userId,
    required this.email,
    required this.name,
    this.picture, // Optional
  });

  // 1. Convert Map (from Firestore) to Entity
  static MyUserEntity fromDocument(Map<String, dynamic> doc) {
    return MyUserEntity(
      userId: doc['userId'] ?? '',
      email: doc['email'] ?? '',
      name: doc['name'] ?? '',
      picture: doc['picture'], // Grabs the URL if it exists
    );
  }

  // 2. Convert Entity to Map (to save into Firestore)
  Map<String, dynamic> toDocument() {
    return {
      'userId': userId,
      'email': email,
      'name': name,
      'picture': picture,
    };
  }

  @override
  List<Object?> get props => [userId, email, name, picture];
}