import 'package:equatable/equatable.dart';

class MyUserEntity extends Equatable {
  final String userId;
  final String email;
  final String name;
  final String? picture;
  final String? phoneNumber; // Added field

  const MyUserEntity({
    required this.userId,
    required this.email,
    required this.name,
    this.picture,
    this.phoneNumber,
  });

  // 1. Convert Map (from Firestore) to Entity
  static MyUserEntity fromDocument(Map<String, dynamic> doc) {
    return MyUserEntity(
      userId: doc['userId'] ?? '',
      email: doc['email'] ?? '',
      name: doc['name'] ?? '',
      picture: doc['picture'],
      phoneNumber: doc['phoneNumber'], // Grabs the phone number if it exists
    );
  }

  // 2. Convert Entity to Map (to save into Firestore)
  Map<String, dynamic> toDocument() {
    return {
      'userId': userId,
      'email': email,
      'name': name,
      'picture': picture,
      'phoneNumber': phoneNumber, // Save phone number to Firestore
    };
  }

  @override
  List<Object?> get props => [userId, email, name, picture, phoneNumber];
}