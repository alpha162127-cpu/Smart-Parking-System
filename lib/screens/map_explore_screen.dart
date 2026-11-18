import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/parking_spot.dart';
import '../widgets/custom_map_view.dart';

class MapExploreScreen extends StatefulWidget {
  final Function(ParkingSpot spot) onBookNow;
  final VoidCallback onSearchTap;

  const MapExploreScreen({
    super.key,
    required this.onBookNow,
    required this.onSearchTap,
  });

  @override
  State<MapExploreScreen> createState() => _MapExploreScreenState();
}

class _MapExploreScreenState extends State<MapExploreScreen> {
  late PageController _pageController;
  int _currentPage = 0;

  final List<ParkingSpot> _parkingLots = [
    const ParkingSpot(
      id: 'dlf_cyber',
      name: 'DLF cyber parking',
      address: 'DLF Phase 2, Sector 24, Gurugram...',
      walkTime: '4 mins walk',
      availableSpots: 23,
      ratePerHour: 60,
      latitudeOffset: 0,
      longitudeOffset: 0,
      isFavorite: false,
    ),
    const ParkingSpot(
      id: 'cyber_hub',
      name: 'Cyber Hub Parking',
      address: 'DLF Cyber City, Sector 25, Gurugram...',
      walkTime: '6 mins walk',
      availableSpots: 18,
      ratePerHour: 50,
      latitudeOffset: 0.1,
      longitudeOffset: 0.1,
      isFavorite: true,
    ),
    const ParkingSpot(
      id: 'mall_india',
      name: 'Mall of India Parking',
      address: 'DLF Phase 2, Sector 24, Gurugram...',
      walkTime: '8 mins walk',
      availableSpots: 45,
      ratePerHour: 70,
      latitudeOffset: -0.1,
      longitudeOffset: -0.05,
      isFavorite: false,
    ),
  ];

  late List<bool> _favorites;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.88);
    _favorites = _parkingLots.map((e) => e.isFavorite).toList();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Map View
        Positioned.fill(
          child: CustomMapView(
            onLocatePressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Centered on current vehicle location'),
                  duration: Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ),

        // Top Booking Filter Card
        Positioned(
          top: MediaQuery.of(context).padding.top + 12,
          left: 16,
          right: 16,
          child: GestureDetector(
            onTap: widget.onSearchTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'BOOKING FOR',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 0.8,
                            fontWeight: FontWeight.w700,
                            color: Colors.grey.shade500,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Today 10:00 PM - 12:00 PM',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E2022),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // "2 hours" pill tag
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF2ED),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primaryOrange.withOpacity(0.3),
                      ),
                    ),
                    child: const Text(
                      '2 hours',
                      style: TextStyle(
                        color: AppColors.primaryOrange,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Filter icon button
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F5F8),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.tune_rounded,
                      color: Color(0xFF4B5563),
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Bottom Carousel of Parking Cards
        Positioned(
          left: 0,
          right: 0,
          bottom: 24,
          height: 195,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _parkingLots.length,
            onPageChanged: (idx) {
              setState(() => _currentPage = idx);
            },
            itemBuilder: (context, index) {
              final lot = _parkingLots[index];
              final isFav = _favorites[index];

              return AnimatedPadding(
                duration: const Duration(milliseconds: 250),
                padding: EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: _currentPage == index ? 0 : 6,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Title & Favorite button
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  lot.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF1E2022),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  lot.address,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _favorites[index] = !_favorites[index];
                              });
                            },
                            child: Icon(
                              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              color: isFav ? const Color(0xFFEF4444) : Colors.grey.shade400,
                              size: 22,
                            ),
                          ),
                        ],
                      ),

                      // Walk time & spots count
                      Row(
                        children: [
                          const Icon(
                            Icons.directions_walk_rounded,
                            size: 16,
                            color: Color(0xFF6B7280),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            lot.walkTime,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            '•',
                            style: TextStyle(
                              color: Color(0xFF9CA3AF),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${lot.availableSpots} spots',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),

                      // Price and Book Now button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '₹${lot.ratePerHour.toInt()}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF1E2022),
                                ),
                              ),
                              const Text(
                                '/hr',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                          ElevatedButton(
                            onPressed: () => widget.onBookNow(lot),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryOrange,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                            ),
                            child: const Text(
                              'Book Now',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
