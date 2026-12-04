import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/config/app_env.dart';
import '../core/constants/app_colors.dart';
import '../core/widgets/custom_bottom_navigation.dart';

class HomeFlowScreen extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const HomeFlowScreen({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isDesktop =
        AppEnv.enableDesktopPreviewFrame && mediaQuery.size.width > 600;

    if (isDesktop) {
      return Scaffold(
        backgroundColor: AppColors.borderGrey,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Screen Navigation pills for preview testing
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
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
                      _buildNavPill('1. Map Explore', 0),
                      _buildNavPill('2. Search', 1),
                      _buildNavPill('3. Parking Detail', 2),
                      _buildNavPill('4. QR Pass', 3),
                    ],
                  ),
                ),

                // iPhone mobile frame
                Container(
                  width: 390,
                  height: 780,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(44),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.20),
                        blurRadius: 36,
                        offset: const Offset(0, 16),
                      ),
                    ],
                    border: Border.all(color: AppColors.darkText, width: 7),
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(child: navigationShell),
                      Positioned(
                        top: 8,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            width: 110,
                            height: 24,
                            decoration: BoxDecoration(
                              color: AppColors.darkText,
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
      body: navigationShell,
      bottomNavigationBar: CustomBottomNavigation(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }

  Widget _buildNavPill(String title, int index) {
    final isSelected = navigationShell.currentIndex == index;
    return GestureDetector(
      onTap: () => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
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
            color: isSelected ? Colors.white : AppColors.bodyText,
          ),
        ),
      ),
    );
  }
}
