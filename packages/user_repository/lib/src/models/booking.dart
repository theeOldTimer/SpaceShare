class Booking {
  final String id;
  final String spaceId;
  final String userId;
  final String spaceName;
  final double totalPrice;
  final String status;
  // This links the M-Pesa transaction to this specific booking
  final String? checkoutRequestId;

  Booking({
    required this.id,
    required this.spaceId,
    required this.userId,
    required this.spaceName,
    required this.totalPrice,
    required this.status,
    this.checkoutRequestId,
  });

  /// Converts the Booking object into a Map for Supabase.
  /// The keys here MUST match your Supabase table column names.
  Map<String, dynamic> toDocument() {
    return {
      'id': id,
      'space_id': spaceId,
      'user_id': userId,
      'space_name': spaceName,
      'total_price': totalPrice,
      'status': status,
      'checkout_request_id': checkoutRequestId, // Matches DB column
    };
  }

  /// Creates a Booking object from a Supabase row.
  static Booking fromDocument(Map<String, dynamic> doc) {
    return Booking(
      id: doc['id']?.toString() ?? '',
      spaceId: doc['space_id']?.toString() ?? '',
      userId: doc['user_id']?.toString() ?? '',
      spaceName: doc['space_name'] ?? 'Unknown Space',
      totalPrice: (doc['total_price'] ?? 0).toDouble(),
      status: doc['status'] ?? 'pending',
      checkoutRequestId: doc['checkout_request_id']?.toString(),
    );
  }

  /// Helper to create a new Booking instance with updated fields
  Booking copyWith({
    String? id,
    String? spaceId,
    String? userId,
    String? spaceName,
    double? totalPrice,
    String? status,
    String? checkoutRequestId,
  }) {
    return Booking(
      id: id ?? this.id,
      spaceId: spaceId ?? this.spaceId,
      userId: userId ?? this.userId,
      spaceName: spaceName ?? this.spaceName,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      checkoutRequestId: checkoutRequestId ?? this.checkoutRequestId,
    );
  }
}
