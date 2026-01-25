import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> seedSpaces() async {
  final CollectionReference spaces = FirebaseFirestore.instance.collection('spaces');

  List<Map<String, dynamic>> dummyData = [
    {"name": "Luxury Beachfront Villa", "price": 450, "location": "Malibu", "image": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=800&q=80"},
    {"name": "Modern Studio Apartment", "price": 120, "location": "New York", "image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=800&q=80"},
    {"name": "Mountain Escape Cabin", "price": 200, "location": "Aspen", "image": "https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?auto=format&fit=crop&w=800&q=80"},
    {"name": "Penthouse Suite", "price": 800, "location": "Dubai", "image": "https://images.unsplash.com/photo-1512918728675-ed5a9ecdebfd?auto=format&fit=crop&w=800&q=80"},
    {"name": "Historic Loft", "price": 150, "location": "Rome", "image": "https://images.unsplash.com/photo-1560448204-603b3fc33ddc?auto=format&fit=crop&w=800&q=80"},
    {"name": "Eco-Friendly Treehouse", "price": 180, "location": "Costa Rica", "image": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=800&q=80"},
    {"name": "Desert Oasis Villa", "price": 350, "location": "Palm Springs", "image": "https://images.unsplash.com/photo-1582268611958-ebfd161ef9cf?auto=format&fit=crop&w=800&q=80"},
    {"name": "Countryside Manor", "price": 300, "location": "Cotswolds", "image": "https://images.unsplash.com/photo-1518780664697-55e3ad937233?auto=format&fit=crop&w=800&q=80"},
    {"name": "Urban Micro-Unit", "price": 95, "location": "Tokyo", "image": "https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?auto=format&fit=crop&w=800&q=80"},
  ];

  for (var space in dummyData) {
    await spaces.add(space);
  }
  print("Database Seeded Successfully!");
}