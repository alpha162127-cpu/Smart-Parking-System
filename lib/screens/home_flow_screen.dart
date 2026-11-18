import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/parking_spot.dart';
import '../models/booking_model.dart';
import '../models/car_type.dart';
import 'map_explore_screen.dart';
import 'search_screen.dart';
import 'parking_detail_screen.dart';
import 'welcome_gate_sheet.dart';
import 'parking_confirmed_screen.dart';

enum ActiveScreen {
  map,
  search,
  detail,
  confirmed,
}

class HomeFlowScreen extends StatefulWidget {
  const HomeFlowScreen({super.key});

  @override
  State<HomeFlowScreen> createState() => _HomeFlowScreenState();
}

class _HomeFlowScreenState extends State<HomeFlowScreen> {
  ActiveScreen _currentScreen = ActiveScreen.map;

  ParkingSpot _selectedSpot = const ParkingSpot(
    id: 'dlf_cyber',
    name: 'DLF cyber parking',
    address: 'DLF Phase 2, Sector 24, Gurugram, Haryana 122022',
    walkTime: '4 mins walk',
    availableSpots: 23,
    ratePerHour: 60,
    latitudeOffset: 0,
    longitudeOffset: 0,
    isFavorite: false,
  );

  BookingModel _currentBooking = BookingModel(
    bookingId: '4234949',
    parkingName: 'DLF cyber parking',
    parkingAddress: 'DLF Phase 2, Sector 24, Gurugram,\nHaryana 122022',
    date: DateTime(2023, 2, 16),
    arrivalTime: const TimeOfDay(hour: 9, minute: 30),
    durationHours: 4,
    carType: CarType.defaultCarTypes[1], // Sedan
    vehicleNumber: 'DL 04 AS 3422',
    slotNumber: 'A05 1st Floor (Sedan Bay)',
    totalCost: 200,
  );

  void _navigateToDetail(ParkingSpot spot) {
    setState(() {
      _selectedSpot = spot;
      _currentScreen = ActiveScreen.detail;
    });
  }

  void _showWelcomeSheetAndConfirm(BookingModel booking) {
    setState(() {
      _currentBooking = booking;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return WelcomeGateSheet(
          parkingName: booking.parkingName,
          onShowQRCode: () {
            Navigator.pop(context);
            setState(() {
              _currentScreen = ActiveScreen.confirmed;
            });
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isDesktop = mediaQuery.size.width > 600;

    Widget screenContent;
    switch (_currentScreen) {
      case ActiveScreen.map:
        screenContent = MapExploreScreen(
          onBookNow: _navigateToDetail,
          onSearchTap: () {
            setState(() => _currentScreen = ActiveScreen.search);
          },
        );
        break;
      case ActiveScreen.search:
        screenContent = SearchScreen(
          onBack: () => setState(() => _currentScreen = ActiveScreen.map),
          onSelectSpot: (spot) {
            _navigateToDetail(spot);
          },
        );
        break;
      case ActiveScreen.detail:
        screenContent = ParkingDetailScreen(
          spot: _selectedSpot,
          onBack: () => setState(() => _currentScreen = ActiveScreen.map),
          onConfirmBooking: _showWelcomeSheetAndConfirm,
        );
        break;
      case ActiveScreen.confirmed:
        screenContent = ParkingConfirmedScreen(
          booking: _currentBooking,
          onBackToHome: () => setState(() => _currentScreen = ActiveScreen.map),
        );
        break;
    }

    if (isDesktop) {
      // In desktop/browser mode, display inside a phone bezel frame with top switcher tabs
      return Scaffold(
        backgroundColor: const Color(0xFFE5E7EB),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Screen Navigation pills for testing
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildNavPill('1. Map Explore', ActiveScreen.map),
                      _buildNavPill('2. Search', ActiveScreen.search),
                      _buildNavPill('3. Parking Detail', ActiveScreen.detail),
                      _buildNavPill('4. QR Pass', ActiveScreen.confirmed),
                    ],
                  ),
                ),

                // iPhone mobile frame
                Container(
                  width: 390,
                  height: 780,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(44),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.20),
                        blurRadius: 36,
                        offset: const Offset(0, 16),
                      ),
                    ],
                    border: Border.all(color: const Color(0xFF1E2022), width: 7),
                  ),
                  child: Stack(
                    children: [
                      // Screen Body
                      Positioned.fill(child: screenContent),

                      // Top Dynamic Island / Speaker notch mockup
                      Positioned(
                        top: 8,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            width: 110,
                            height: 24,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E2022),
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Native Mobile view
    return Scaffold(
      body: screenContent,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentScreen.index,
          onTap: (index) {
            setState(() {
              _currentScreen = ActiveScreen.values[index];
            });
          },
          selectedItemColor: AppColors.primaryOrange,
          unselectedItemColor: const Color(0xFF9CA3AF),
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.map_rounded),
              label: 'Explore',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search_rounded),
              label: 'Search',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_rounded),
              label: 'Detail',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.qr_code_2_rounded),
              label: 'Pass',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavPill(String title, ActiveScreen screen) {
    final isSelected = _currentScreen == screen;
    return GestureDetector(
      onTap: () => setState(() => _currentScreen = screen),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryOrange : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : const Color(0xFF4B5563),
          ),
        ),
      ),
    );
  }
}
