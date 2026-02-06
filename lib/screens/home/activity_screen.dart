import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Selection Logic
  bool _isSelectionMode = false;
  final Set<String> _selectedIds = {};

  // Color Palette
  final Color _primaryBlue = const Color(0xFF1E88E5);
  final Color _backgroundColor = const Color(0xFFF8F9FA);
  final Color _textPrimary = const Color(0xFF1A1A1A);
  final Color _textSecondary = const Color(0xFF636E72);

  void _toggleSelection(String id) {
    HapticFeedback.lightImpact();
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) _isSelectionMode = false;
      } else {
        _selectedIds.add(id);
        _isSelectionMode = true;
      }
    });
  }

  Future<void> _deleteSelected(String table) async {
    try {
      final confirm = await _showDeleteConfirm();
      if (confirm != true) return;

      await _supabase
          .from(table)
          .delete()
          .inFilter('id', _selectedIds.toList());

      setState(() {
        _selectedIds.clear();
        _isSelectionMode = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Successfully removed"),
            backgroundColor: _primaryBlue,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: $e"),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<bool?> _showDeleteConfirm() {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Confirm Delete",
          style: TextStyle(color: _textPrimary, fontWeight: FontWeight.bold),
        ),
        content: Text(
          "Are you sure you want to remove ${_selectedIds.length} item(s)?",
          style: TextStyle(color: _textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text("Cancel", style: TextStyle(color: _textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: _backgroundColor,
        appBar: AppBar(
          elevation: 2,
          backgroundColor: _primaryBlue,
          centerTitle: true,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(
            _isSelectionMode
                ? "${_selectedIds.length} SELECTED"
                : "MY ACTIVITY",
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 2,
              fontSize: 18,
            ),
          ),
          leading: _isSelectionMode
              ? IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => setState(() {
                    _isSelectionMode = false;
                    _selectedIds.clear();
                  }),
                )
              : IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
          actions: [
            if (_isSelectionMode)
              Builder(
                builder: (innerContext) {
                  return IconButton(
                    icon: const Icon(
                      Icons.delete_sweep_rounded,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      final tabIndex = DefaultTabController.of(
                        innerContext,
                      ).index;
                      _deleteSelected(tabIndex == 0 ? 'bookings' : 'spaces');
                    },
                  );
                },
              ),
          ],
          bottom: TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 4,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              letterSpacing: 1,
            ),
            onTap: (index) {
              if (_isSelectionMode) {
                setState(() {
                  _isSelectionMode = false;
                  _selectedIds.clear();
                });
              }
            },
            tabs: const [
              Tab(text: "BOOKINGS"),
              Tab(text: "LISTINGS"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildListStream('bookings', isBooking: true),
            _buildListStream('spaces', isBooking: false),
          ],
        ),
      ),
    );
  }

  Widget _buildListStream(String table, {required bool isBooking}) {
    final userId = _supabase.auth.currentUser?.id;
    // Updated mapping: Listings use 'owner_id' to match our Property model
    final userField = isBooking ? 'user_id' : 'owner_id';

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _supabase
          .from(table)
          .stream(primaryKey: ['id'])
          .eq(userField, userId ?? '')
          .order('created_at', ascending: false),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color: _primaryBlue));
        }

        final data = snapshot.data ?? [];

        if (data.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isBooking
                      ? Icons.calendar_today_rounded
                      : Icons.maps_home_work_outlined,
                  size: 64,
                  color: _textSecondary.withOpacity(0.2),
                ),
                const SizedBox(height: 16),
                Text(
                  isBooking ? "No active bookings" : "No spaces listed yet",
                  style: TextStyle(
                    color: _textSecondary,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          itemCount: data.length,
          itemBuilder: (context, index) {
            final item = data[index];
            final id = item['id'].toString();
            final isSelected = _selectedIds.contains(id);

            // Unified data extraction
            final String displayTitle =
                item['title'] ?? item['name'] ?? 'Premium Space';
            final String? imageUrl = item['image_url']?.toString();

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: GestureDetector(
                onLongPress: () => _toggleSelection(id),
                onTap: () {
                  if (_isSelectionMode) {
                    _toggleSelection(id);
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? _primaryBlue.withOpacity(0.08)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? _primaryBlue : Colors.transparent,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: _backgroundColor,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: imageUrl != null && imageUrl.isNotEmpty
                              ? Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Icon(
                                        Icons.broken_image_outlined,
                                        color: _textSecondary.withOpacity(0.3),
                                      ),
                                )
                              : Icon(
                                  Icons.image_outlined,
                                  color: _textSecondary.withOpacity(0.3),
                                ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: _textPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isBooking
                                  ? "Date: ${item['booking_date'] ?? 'Pending'}"
                                  : "Price: KSh ${item['price']}/day",
                              style: TextStyle(
                                color: isBooking
                                    ? _primaryBlue
                                    : _textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_isSelectionMode)
                        Icon(
                          isSelected
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: _primaryBlue,
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
