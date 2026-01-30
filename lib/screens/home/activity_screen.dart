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
  final Color _primaryColor = const Color(0xFF3F51B5); // Deep Indigo
  final Color _backgroundColor = const Color(0xFFF8F9FA); // Off-white
  final Color _textPrimary = const Color(0xFF2D3436); // Charcoal
  final Color _textSecondary = const Color(0xFF636E72); // Slate Grey

  void _toggleSelection(String id) {
    HapticFeedback.lightImpact(); // Added for a premium feel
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
            backgroundColor: _textPrimary,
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
          backgroundColor: Colors.white,
          elevation: 0.5, // Subtle shadow for separation
          systemOverlayStyle:
              SystemUiOverlayStyle.dark, // Makes status bar icons visible
          title: Text(
            _isSelectionMode
                ? "${_selectedIds.length} Selected"
                : "My Activity",
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: _textPrimary,
              fontSize: 20,
            ),
          ),
          leading: _isSelectionMode
              ? IconButton(
                  icon: Icon(Icons.close, color: _textPrimary),
                  onPressed: () => setState(() {
                    _isSelectionMode = false;
                    _selectedIds.clear();
                  }),
                )
              : null,
          actions: [
            if (_isSelectionMode)
              Builder(
                builder: (innerContext) {
                  return IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.redAccent,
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
            indicatorColor: _primaryColor,
            indicatorWeight: 3,
            labelColor: _primaryColor,
            unselectedLabelColor: _textSecondary,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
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
              Tab(text: "Bookings"),
              Tab(text: "My Listings"),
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
    final userField = isBooking ? 'user_id' : 'owner_id';

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _supabase
          .from(table)
          .stream(primaryKey: ['id'])
          .eq(userField, userId ?? '')
          .order('created_at'),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color: _primaryColor));
        }

        final data = snapshot.data ?? [];

        if (data.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isBooking ? Icons.calendar_today : Icons.storefront_outlined,
                  size: 64,
                  color: _textSecondary.withOpacity(0.2),
                ),
                const SizedBox(height: 16),
                Text(
                  isBooking ? "No bookings yet" : "No listings yet",
                  style: TextStyle(color: _textSecondary, fontSize: 16),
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
                        ? _primaryColor.withOpacity(0.05)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? _primaryColor : Colors.transparent,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 75,
                        height: 75,
                        decoration: BoxDecoration(
                          color: _backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: item['image_url'] != null
                              ? Image.network(
                                  item['image_url'],
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Icon(
                                        Icons.broken_image,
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
                              item['title'] ?? item['name'] ?? 'Untitled',
                              style: TextStyle(
                                color: _textPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isBooking
                                  ? "Date: ${item['booking_date'] ?? 'N/A'}"
                                  : "Price: KSh ${item['price']}/day",
                              style: TextStyle(
                                color: _textSecondary,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_isSelectionMode)
                        Icon(
                          isSelected
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: _primaryColor,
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
