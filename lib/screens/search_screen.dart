import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/parking_spot.dart';

class SearchScreen extends StatefulWidget {
  final VoidCallback onBack;
  final Function(ParkingSpot spot) onSelectSpot;

  const SearchScreen({
    super.key,
    required this.onBack,
    required this.onSelectSpot,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late TextEditingController _controller;

  final List<ParkingSpot> _allSpots = [
    const ParkingSpot(
      id: 'mall_india',
      name: 'Mall of India',
      address: 'DLF Phase 2, Sector 24, Gurugram, Haryana 122022',
      walkTime: '4 mins walk',
      availableSpots: 32,
      ratePerHour: 60,
      latitudeOffset: 0,
      longitudeOffset: 0,
    ),
    const ParkingSpot(
      id: 'dlf_cyber',
      name: 'DLF cyber parking',
      address: 'DLF Phase 2, Sector 24, Gurugram, Haryana 122022',
      walkTime: '4 mins walk',
      availableSpots: 23,
      ratePerHour: 60,
      latitudeOffset: 0,
      longitudeOffset: 0,
    ),
    const ParkingSpot(
      id: 'cyber_hub',
      name: 'DLF Cyber Hub',
      address: 'DLF Cyber City, DLF Phase 3, Gurugram 122002',
      walkTime: '6 mins walk',
      availableSpots: 18,
      ratePerHour: 50,
      latitudeOffset: 0.1,
      longitudeOffset: 0.1,
    ),
    const ParkingSpot(
      id: 'ambience_mall',
      name: 'Ambience Mall Parking',
      address: 'NH 8, Ambience Island, DLF Phase 3, Gurugram 122002',
      walkTime: '9 mins walk',
      availableSpots: 84,
      ratePerHour: 80,
      latitudeOffset: 0.2,
      longitudeOffset: -0.1,
    ),
  ];

  late List<ParkingSpot> _filteredSpots;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: 'Mall of India');
    _filter('Mall of India');
  }

  void _filter(String query) {
    setState(() {
      if (query.trim().isEmpty) {
        _filteredSpots = _allSpots;
      } else {
        _filteredSpots = _allSpots
            .where((s) =>
                s.name.toLowerCase().contains(query.toLowerCase()) ||
                s.address.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top Search Input Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F8FA),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFE5E7EB),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Color(0xFF1E2022),
                      ),
                      onPressed: widget.onBack,
                    ),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        onChanged: _filter,
                        autofocus: true,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E2022),
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Search parking...',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    if (_controller.text.isNotEmpty)
                      IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Color(0xFF9CA3AF),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                        onPressed: () {
                          _controller.clear();
                          _filter('');
                        },
                      ),
                  ],
                ),
              ),
            ),

            const Divider(color: Color(0xFFF1F3F6), thickness: 1, height: 1),

            // Search Results List
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 12),
                itemCount: _filteredSpots.length,
                separatorBuilder: (context, index) => const Divider(
                  color: Color(0xFFF5F6F8),
                  height: 1,
                  indent: 68,
                ),
                itemBuilder: (context, index) {
                  final spot = _filteredSpots[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF1F3F6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: Color(0xFF9CA3AF),
                        size: 22,
                      ),
                    ),
                    title: Text(
                      spot.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E2022),
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        spot.address,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryOrange.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '₹${spot.ratePerHour.toInt()}/hr',
                        style: const TextStyle(
                          color: AppColors.primaryOrange,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    onTap: () => widget.onSelectSpot(spot),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
