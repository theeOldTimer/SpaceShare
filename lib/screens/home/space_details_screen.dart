import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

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

  // --- REFINED COLOR PALETTE ---
  final Color primaryIndigo = const Color(0xFF1A1A1A);
  final Color accentIndigo = const Color(0xFFC6A052);
  final Color scaffoldBg = const Color(0xFFF8FAFF);
  final Color fieldFill = const Color(0xFFFFFFFF);
  final Color fieldBorder = const Color(0xFFE8EEF9);
  final Color iconCircleBg = const Color(0xFFEDF2FF);

  // --- BOOKING QUESTIONNAIRE ---
  void _showBookingQuestionnaire(BuildContext context) {
    final TextEditingController guestsController = TextEditingController();
    final TextEditingController daysController = TextEditingController(
      text: "1",
    );
    DateTimeRange? selectedRange;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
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
                  color: Colors.black,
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
              _buildInputLabel("Stay Duration"),
              InkWell(
                onTap: () async {
                  final DateTimeRange? picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    builder: (context, child) => Theme(
                      data: ThemeData.light().copyWith(
                        colorScheme: ColorScheme.light(primary: primaryIndigo),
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
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    color: fieldFill,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: fieldBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_month_outlined,
                        color: Colors.blueAccent[700],
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        selectedRange == null
                            ? "Select Stay Dates"
                            : "${DateFormat('MMM d').format(selectedRange!.start)} - ${DateFormat('MMM d').format(selectedRange!.end)}",
                        style: TextStyle(
                          color: selectedRange == null
                              ? Colors.grey[500]
                              : Colors.black,
                          fontWeight: selectedRange == null
                              ? FontWeight.normal
                              : FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _buildInputLabel("Number of Guests"),
              TextField(
                controller: guestsController,
                keyboardType: TextInputType.number,
                style: const TextStyle(
                  color: Colors.black,
                ), // Ensures input text is black
                decoration: _inputDecoration(
                  "e.g. 2 guests",
                  Icons.people_outline,
                ),
              ),
              const SizedBox(height: 25),
              if (selectedRange != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: iconCircleBg,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Total for stay",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        "KSh ${(double.tryParse(widget.spaceData['price'].toString()) ?? 0) * (int.tryParse(daysController.text) ?? 1)}",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: primaryIndigo,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryIndigo,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: _isProcessing
                      ? null
                      : () {
                          if (selectedRange == null ||
                              guestsController.text.isEmpty) {
                            _showErrorSnackBar(
                              "Please select dates and guests",
                            );
                            return;
                          }
                          int duration = int.tryParse(daysController.text) ?? 1;
                          String dateStr =
                              "${DateFormat('d/M').format(selectedRange!.start)} - ${DateFormat('d/M').format(selectedRange!.end)}";
                          Navigator.pop(context);
                          _processMpesaPayment(context, duration, dateStr);
                        },
                  child: const Text(
                    "Pay via M-Pesa",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- UI HELPERS ---
  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[500]),
      prefixIcon: Icon(icon, color: Colors.blueAccent[700], size: 20),
      filled: true,
      fillColor: fieldFill,
      contentPadding: const EdgeInsets.symmetric(vertical: 18),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: fieldBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: primaryIndigo, width: 1.5),
      ),
    );
  }

  // --- REFINED MPESA LOGIC (STRICT INTEGER FIX) ---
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

    try {
      // 1. Precise Phone Formatting
      String rawPhone = user.phoneNumber ?? "";
      String cleanPhone = rawPhone.replaceAll(RegExp(r'\D'), '');

      if (cleanPhone.isEmpty) {
        throw Exception("Phone number missing from profile.");
      }

      String formattedPhone = cleanPhone.startsWith('0')
          ? '254${cleanPhone.substring(1)}'
          : cleanPhone.startsWith('254')
          ? cleanPhone
          : '254$cleanPhone';

      // 2. Strict Integer Conversion for Safaricom (e.g., 3000 instead of 3000.0)
      double unitPrice =
          double.tryParse(widget.spaceData['price'].toString()) ?? 0;
      int totalAmountAsInt = (unitPrice * duration).toInt();

      debugPrint("--- MPESA INITIATION ---");
      debugPrint("Phone: $formattedPhone");
      debugPrint("Int Amount: $totalAmountAsInt");

      if (totalAmountAsInt <= 0) throw Exception("Invalid total price.");

      final String bookingId = "BK-${DateTime.now().millisecondsSinceEpoch}";

      // 3. Trigger STK Push
      String? checkoutId = await MpesaService.triggerStkPush(
        phone: formattedPhone,
        amount: totalAmountAsInt,
      );

      if (checkoutId != null) {
        // 4. Supabase Integration
        final bookingData = {
          'id': bookingId,
          'space_id': widget.spaceData['id']?.toString() ?? '',
          'user_id': user.userId,
          'owner_id':
              widget.spaceData['owner_id']?.toString() ??
              '', // Ensure this exists in your DB
          'title': widget.spaceData['name'] ?? 'Untitled Space',
          'image_url': widget.spaceData['image'] ?? '',
          'booking_date': dateString,
          'total_price': totalAmountAsInt.toDouble(),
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
        throw Exception("STK Push failed to initialize.");
      }
    } catch (e) {
      debugPrint("PAYMENT_ERROR: $e");
      if (mounted) {
        setState(() => _isProcessing = false);
        _showErrorSnackBar("Payment failed: ${e.toString()}");
      }
    }
  }

  void _showLiveStatusDialog(BuildContext context, String bId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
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
            if (status == 'completed' || status == 'success') {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    color: Colors.green,
                    size: 80,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "Booking Confirmed!",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(
                        context,
                      ).popUntil((route) => route.isFirst),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryIndigo,
                      ),
                      child: const Text(
                        "Go to My Activity",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              );
            } else if (status == 'failed') {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cancel_rounded,
                    color: Colors.redAccent,
                    size: 80,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "Payment Failed",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Try Again"),
                  ),
                ],
              );
            } else {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: accentIndigo),
                  const SizedBox(height: 25),
                  const Text(
                    "Waiting for PIN...",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              );
            }
          },
        ),
      ),
    );
  }

  void _showFullMap(LatLng location) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          body: Stack(
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: location,
                  zoom: 16,
                ),
                markers: {
                  Marker(markerId: const MarkerId('prop'), position: location),
                },
                zoomControlsEnabled: false,
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _circularIconButton(
                    Icons.arrow_back_ios_new,
                    () => Navigator.pop(context),
                  ),
                ),
              ),
            ],
          ),
        ),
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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: scaffoldBg,
        appBar: AppBar(
          backgroundColor: scaffoldBg,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.black,
              size: 18,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            widget.spaceData['name'] ?? 'Details',
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Fixed Image Card with Image.network for better reliability
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 10,
                ),
                child: Hero(
                  tag: widget.spaceData['id'] ?? 'space_image',
                  child: Container(
                    height: 280,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.network(
                        widget.spaceData['image'] ?? '',
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: Colors.grey[200],
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: Colors.grey[300],
                          child: const Icon(
                            Icons.broken_image,
                            size: 50,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "KSh ${widget.spaceData['price']}",
                              style: TextStyle(
                                fontSize: 28,
                                color: primaryIndigo,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              "per day total",
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.star_rounded,
                                color: Colors.amber,
                                size: 18,
                              ),
                              Text(
                                " 4.9",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    _sectionLabel("Description"),
                    _formMirrorContainer(
                      icon: Icons.notes_rounded,
                      child: Text(
                        widget.spaceData['description'] ??
                            "Experience unparalleled comfort in this premium space.",
                        style: TextStyle(
                          color: Colors.grey[800],
                          height: 1.6,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    _sectionLabel("Location"),
                    InkWell(
                      onTap: () => _showFullMap(propertyLocation),
                      child: _formMirrorContainer(
                        icon: Icons.location_on_rounded,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.spaceData['address'] ??
                                    "View Exact Location",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios,
                              size: 14,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomSheet: _buildBottomAction(),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 12,
          color: Colors.blueAccent[700],
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _formMirrorContainer({required Widget child, required IconData icon}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: fieldFill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fieldBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconCircleBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.blueAccent[700], size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _circularIconButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 45,
        width: 45,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.black, size: 18),
      ),
    );
  }

  Widget _buildBottomAction() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 35),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SizedBox(
        height: 60,
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryIndigo,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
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
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
