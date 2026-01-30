import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Service & Repository Imports
import 'package:spaceshare_project/services/mpesa_service.dart';
import 'package:spaceshare_project/services/booking_service.dart';
import 'package:spaceshare_project/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:user_repository/user_repository.dart';

class SpaceDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> spaceData;

  const SpaceDetailsScreen({super.key, required this.spaceData});

  @override
  State<SpaceDetailsScreen> createState() => _SpaceDetailsScreenState();
}

class _SpaceDetailsScreenState extends State<SpaceDetailsScreen> {
  bool _isProcessing = false;
  // Professional Indigo Palette
  final Color primaryIndigo = const Color(0xFF5C6BC0);
  final Color accentIndigo = const Color(0xFF3949AB);

  // --- 1. BOOKING FLOW ---
  void _showBookingQuestionnaire(BuildContext context) {
    final TextEditingController guestsController = TextEditingController();
    final TextEditingController daysController = TextEditingController(
      text: "1",
    );
    DateTimeRange? selectedRange;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 24,
            right: 24,
            top: 15,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Text(
                "Book ${widget.spaceData['name'] ?? 'Space'}",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                "Complete your reservation details below",
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 15),
                child: Divider(),
              ),

              // Date Selection Tile
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: ListTile(
                  leading: Icon(
                    Icons.calendar_today_outlined,
                    color: primaryIndigo,
                  ),
                  title: Text(
                    selectedRange == null
                        ? "Select Stay Dates"
                        : "${selectedRange!.start.toString().split(' ')[0]} to ${selectedRange!.end.toString().split(' ')[0]}",
                    style: TextStyle(
                      color: selectedRange == null
                          ? Colors.grey[700]
                          : Colors.black,
                      fontWeight: selectedRange == null
                          ? FontWeight.normal
                          : FontWeight.bold,
                    ),
                  ),
                  trailing: const Icon(Icons.edit_outlined, size: 18),
                  onTap: () async {
                    final DateTimeRange? picked = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      builder: (context, child) => Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: ColorScheme.light(
                            primary: primaryIndigo,
                            onPrimary: Colors.white,
                            surface: Colors.white,
                            onSurface: Colors.black,
                          ),
                        ),
                        child: child!,
                      ),
                    );
                    if (picked != null) {
                      setModalState(() {
                        selectedRange = picked;
                        daysController.text = (picked.duration.inDays + 1)
                            .toString();
                      });
                    }
                  },
                ),
              ),

              const SizedBox(height: 15),

              // Guests Input
              TextField(
                controller: guestsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "How many guests?",
                  labelStyle: TextStyle(color: Colors.grey[600]),
                  prefixIcon: Icon(Icons.people_outline, color: primaryIndigo),
                  filled: true,
                  fillColor: Colors.grey[50],
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: Colors.grey[200]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: primaryIndigo, width: 2),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // Price Summary
              if (selectedRange != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: primaryIndigo.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total for ${daysController.text} days",
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        "KSh ${(double.tryParse(widget.spaceData['price'].toString()) ?? 0) * (int.tryParse(daysController.text) ?? 1)}",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: accentIndigo,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 25),

              // M-Pesa Button
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryIndigo,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _isProcessing
                      ? null
                      : () {
                          if (selectedRange == null ||
                              guestsController.text.isEmpty) {
                            _showErrorSnackBar(
                              "Please select dates and number of guests",
                            );
                            return;
                          }
                          int duration = int.tryParse(daysController.text) ?? 1;
                          String dateString =
                              "${selectedRange!.start.day}/${selectedRange!.start.month} - ${selectedRange!.end.day}/${selectedRange!.end.month}";

                          Navigator.pop(context);
                          _processMpesaPayment(context, duration, dateString);
                        },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.phone_android),
                      SizedBox(width: 10),
                      Text(
                        "Pay via M-Pesa",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  // --- 2. MPESA & SUPABASE REALTIME INTEGRATION ---
  void _processMpesaPayment(
    BuildContext context,
    int duration,
    String dateString,
  ) async {
    final authState = context.read<AuthenticationBloc>().state;
    final user = authState.user;

    if (user == null) {
      _showErrorSnackBar("Session expired. Please log in again.");
      return;
    }

    setState(() => _isProcessing = true);

    String rawPhone = user.phoneNumber ?? "";
    String cleanPhone = rawPhone.replaceAll(RegExp(r'\D'), '');
    String formattedPhone;

    if (cleanPhone.startsWith('0')) {
      formattedPhone = '254${cleanPhone.substring(1)}';
    } else if (cleanPhone.startsWith('254')) {
      formattedPhone = cleanPhone;
    } else if (cleanPhone.length == 9 &&
        (cleanPhone.startsWith('7') || cleanPhone.startsWith('1'))) {
      formattedPhone = '254$cleanPhone';
    } else {
      setState(() => _isProcessing = false);
      _showErrorSnackBar("Valid Safaricom number required");
      return;
    }

    double unitPrice =
        double.tryParse(widget.spaceData['price'].toString()) ?? 0;
    double totalPrice = unitPrice * duration;
    final String bookingId = "BK-${DateTime.now().millisecondsSinceEpoch}";

    _showStatusSnackBar(
      "Sending STK Push to $formattedPhone...",
      primaryIndigo,
    );

    try {
      String? checkoutId = await MpesaService.triggerStkPush(
        phone: formattedPhone,
        amount: totalPrice.toInt(),
      );

      if (checkoutId != null) {
        final bookingData = {
          'id': bookingId,
          'space_id': widget.spaceData['id'] ?? '',
          'user_id': user.userId,
          'owner_id': widget.spaceData['owner_id'],
          'title': widget.spaceData['name'] ?? 'Untitled Space',
          'image_url': widget.spaceData['image'],
          'booking_date': dateString,
          'total_price': totalPrice,
          'status': 'pending',
          'checkout_request_id': checkoutId,
          'created_at': DateTime.now().toIso8601String(),
        };

        await Supabase.instance.client.from('bookings').insert(bookingData);

        if (mounted) {
          setState(() => _isProcessing = false);
          _showLiveStatusDialog(context, bookingId);
        }
      } else {
        throw Exception("M-Pesa push failed");
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      _showErrorSnackBar("Payment initiation failed. Try again.");
    }
  }

  void _showLiveStatusDialog(BuildContext context, String bId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        content: StreamBuilder<List<Map<String, dynamic>>>(
          stream: Supabase.instance.client
              .from('bookings')
              .stream(primaryKey: ['id'])
              .eq('id', bId),
          builder: (context, snapshot) {
            final data = snapshot.data;
            final status = (data != null && data.isNotEmpty)
                ? data.first['status']
                : 'pending';

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                if (status == 'completed' || status == 'success') ...[
                  const Icon(
                    Icons.verified_rounded,
                    color: Colors.green,
                    size: 80,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "Booking Confirmed!",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    "Pack your bags! Your history is updated.",
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(
                        context,
                      ).popUntil((route) => route.isFirst),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text("Go to My Activity"),
                    ),
                  ),
                ] else if (status == 'failed' || status == 'cancelled') ...[
                  const Icon(
                    Icons.cancel_rounded,
                    color: Colors.redAccent,
                    size: 80,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "Payment Failed",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    "Transaction was not completed.",
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 25),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      "Try Again",
                      style: TextStyle(color: accentIndigo),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 10),
                  CircularProgressIndicator(
                    color: primaryIndigo,
                    strokeWidth: 3,
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    "Waiting for Payment...",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Please enter your M-Pesa PIN on the pop-up appearing on your phone.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
                const SizedBox(height: 10),
              ],
            );
          },
        ),
      ),
    );
  }

  // --- 3. HELPERS & UI BUILDERS ---
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showStatusSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double lat =
        double.tryParse(
          widget.spaceData['latitude']?.toString() ?? '-1.2863',
        ) ??
        -1.2863;
    final double lng =
        double.tryParse(
          widget.spaceData['longitude']?.toString() ?? '36.8172',
        ) ??
        36.8172;
    final LatLng propertyLocation = LatLng(lat, lng);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Image Section
                Stack(
                  children: [
                    Hero(
                      tag: widget.spaceData['id'] ?? 'space_image',
                      child: Image.network(
                        widget.spaceData['image'] ?? '',
                        height: 450,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, _, __) => Container(
                          height: 450,
                          color: Colors.grey[200],
                          child: const Icon(Icons.broken_image, size: 50),
                        ),
                      ),
                    ),
                    Container(
                      height: 450,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.4),
                            Colors.transparent,
                            Colors.black.withOpacity(0.6),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // Content Section
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              widget.spaceData['name'] ?? 'Luxury Suite',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.8,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  color: Colors.amber,
                                  size: 20,
                                ),
                                Text(
                                  " 4.9",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "KSh ${widget.spaceData['price']} / day",
                        style: TextStyle(
                          fontSize: 24,
                          color: accentIndigo,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Divider(height: 50, thickness: 0.8),
                      const Text(
                        "About this space",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.spaceData['description'] ??
                            "Experience unparalleled comfort in this meticulously designed space, perfect for work or relaxation.",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[700],
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 35),
                      const Text(
                        "Location",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: SizedBox(
                          height: 220,
                          child: GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: propertyLocation,
                              zoom: 15,
                            ),
                            markers: {
                              Marker(
                                markerId: const MarkerId('prop'),
                                position: propertyLocation,
                              ),
                            },
                            zoomControlsEnabled: false,
                            myLocationButtonEnabled: false,
                          ),
                        ),
                      ),
                      const SizedBox(height: 140),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Custom Back Button
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: _circularIconButton(
                Icons.arrow_back_ios_new,
                () => Navigator.pop(context),
              ),
            ),
          ),
        ],
      ),
      bottomSheet: _buildBottomAction(),
    );
  }

  Widget _circularIconButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 45,
        width: 45,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10),
          ],
        ),
        child: Icon(icon, color: Colors.black, size: 18),
      ),
    );
  }

  Widget _buildBottomAction() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 15, 24, 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Total Price",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                "KSh ${widget.spaceData['price']}",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(width: 30),
          Expanded(
            child: SizedBox(
              height: 58,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryIndigo,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                onPressed: () => _showBookingQuestionnaire(context),
                child: const Text(
                  "Claim Now",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
