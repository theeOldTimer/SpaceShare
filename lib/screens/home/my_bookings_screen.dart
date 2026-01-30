import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  // UI Constants
  static const Color _bgDark = Colors.black;
  static const Color _accent = Colors.indigoAccent;
  static const Color _cardBg = Color(
    0xFF121212,
  ); // Slightly lighter than pure black

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final userId = supabase.auth.currentUser?.id;

    return Scaffold(
      backgroundColor: _bgDark,
      appBar: AppBar(
        title: const Text(
          "MY BOOKINGS",
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: _bgDark,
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
                        child: CircularProgressIndicator(color: _accent),
                      );
                    }

                    if (snapshot.hasError) {
                      return _buildErrorState();
                    }

                    final bookings = snapshot.data ?? [];
                    if (bookings.isEmpty) return _buildEmptyState();

                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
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
          color: _accent.withOpacity(0.08),
          border: Border.all(color: _accent.withOpacity(0.05), width: 1),
        ),
      ),
    );
  }

  Widget _buildLoginPrompt() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.lock_person_outlined, color: Colors.white12, size: 80),
          SizedBox(height: 16),
          Text(
            "Access Restricted",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            "Please log in to manage your spaces",
            style: TextStyle(color: Colors.white38, fontSize: 14),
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
          color: Colors.redAccent.withOpacity(0.6),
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
            color: _accent.withOpacity(0.2),
          ),
          const SizedBox(height: 20),
          const Text(
            "No active bookings",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Your upcoming experiences will live here",
            style: TextStyle(color: Colors.white30, fontSize: 14),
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
        border: Border.all(color: Colors.white.withOpacity(0.05)),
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
                                color: Colors.white,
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
                        child: Divider(color: Colors.white10, height: 1),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Investment",
                            style: TextStyle(
                              color: Colors.white24,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            "KSh ${booking['total_price']}",
                            style: const TextStyle(
                              color: _accent,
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
        return Colors.greenAccent;
      case 'confirmed':
        return Colors.blueAccent;
      case 'pending':
        return Colors.orangeAccent;
      default:
        return Colors.redAccent;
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
        Icon(icon, size: 14, color: _accent.withOpacity(0.7)),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
