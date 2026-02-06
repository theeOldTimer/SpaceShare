import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  // UI Constants - Adjusted to High-Contrast Blue Theme
  static const Color _primaryBlue = Color(0xFF1E88E5);
  static const Color _bgLight = Color(0xFFF8F9FA);
  static const Color _cardBg = Colors.white;
  static const Color _textPrimary = Color(0xFF1A1A1A);
  static const Color _textSecondary = Color(0xFF636E72);

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final userId = supabase.auth.currentUser?.id;

    return Scaffold(
      backgroundColor: _bgLight,
      appBar: AppBar(
        title: const Text(
          "MY BOOKINGS",
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        elevation: 2,
        backgroundColor: _primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: userId == null
          ? _buildLoginPrompt()
          : Stack(
              children: [
                _buildBackgroundGlow(),
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: supabase
                      .from('bookings')
                      .stream(primaryKey: ['id'])
                      .eq('user_id', userId)
                      .order('booking_date', ascending: false),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: _primaryBlue),
                      );
                    }

                    if (snapshot.hasError) {
                      return _buildErrorState();
                    }

                    final bookings = snapshot.data ?? [];
                    if (bookings.isEmpty) return _buildEmptyState();

                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                      itemCount: bookings.length,
                      physics: const BouncingScrollPhysics(),
                      itemBuilder: (context, index) =>
                          _buildBookingCard(bookings[index]),
                    );
                  },
                ),
              ],
            ),
    );
  }

  Widget _buildBackgroundGlow() {
    return Positioned(
      bottom: -100,
      right: -50,
      child: Container(
        height: 300,
        width: 300,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _primaryBlue.withOpacity(0.05),
        ),
      ),
    );
  }

  Widget _buildLoginPrompt() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.lock_person_outlined, color: Colors.grey, size: 80),
          SizedBox(height: 16),
          Text(
            "Access Restricted",
            style: TextStyle(
              color: _textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            "Please log in to manage your spaces",
            style: TextStyle(color: _textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Text(
        "Unable to sync bookings.\nCheck your connection.",
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.redAccent.withOpacity(0.8),
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_busy_outlined,
            size: 80,
            color: _primaryBlue.withOpacity(0.2),
          ),
          const SizedBox(height: 20),
          const Text(
            "No active bookings",
            style: TextStyle(
              color: _textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Your upcoming experiences will live here",
            style: TextStyle(color: _textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> booking) {
    final String status = (booking['status'] ?? 'pending')
        .toString()
        .toLowerCase();
    final DateTime bookingDate =
        DateTime.tryParse(booking['booking_date'] ?? '') ?? DateTime.now();

    final Color statusColor = _getStatusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(width: 6, color: statusColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              booking['space_name'] ?? "Private Sanctuary",
                              style: const TextStyle(
                                fontSize: 18,
                                color: _textPrimary,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          _buildStatusBadge(status, statusColor),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildInfoChip(
                            Icons.calendar_month,
                            DateFormat('EEE, MMM dd').format(bookingDate),
                          ),
                          const SizedBox(width: 16),
                          _buildInfoChip(
                            Icons.schedule,
                            DateFormat('hh:mm a').format(bookingDate),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Divider(color: Color(0xFFEEEEEE), height: 1),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Investment",
                            style: TextStyle(
                              color: _textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            "KSh ${booking['total_price']}",
                            style: const TextStyle(
                              color: _primaryBlue,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return Colors.green;
      case 'confirmed':
        return _primaryBlue;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  Widget _buildStatusBadge(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 14, color: _primaryBlue.withOpacity(0.7)),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: _textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
