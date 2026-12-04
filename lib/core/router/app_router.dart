import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/home_flow_screen.dart';
import '../../features/booking/presentation/providers/booking_provider.dart';
import '../../features/explore/presentation/screens/map_explore_screen.dart';
import '../../features/parking_details/presentation/screens/parking_detail_screen.dart';
import '../../features/qr_pass/presentation/screens/parking_confirmed_screen.dart';
import '../../features/qr_pass/presentation/widgets/welcome_gate_sheet.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../widgets/custom_bottom_sheet.dart';
import '../widgets/error_state_widget.dart';
import 'app_routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.explore,
    errorBuilder: (context, state) => Scaffold(
      body: ErrorStateWidget(
        title: 'Page not found',
        message: 'We could not find the requested screen (${state.uri}).',
        actionLabel: 'Back to Explore',
        onRetry: () => context.go(AppRoutes.explore),
      ),
    ),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return HomeFlowScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.explore,
                name: 'explore',
                builder: (context, state) {
                  return Consumer(
                    builder: (context, widgetRef, _) {
                      return MapExploreScreen(
                        onSearchTap: () => context.go(AppRoutes.search),
                        onBookNow: (spot) {
                          widgetRef
                              .read(bookingFlowProvider.notifier)
                              .selectSpot(spot);
                          context.go(AppRoutes.parkingDetail);
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.search,
                name: 'search',
                builder: (context, state) {
                  return Consumer(
                    builder: (context, widgetRef, _) {
                      return SearchScreen(
                        onBack: () => context.go(AppRoutes.explore),
                        onSelectSpot: (spot) {
                          widgetRef
                              .read(bookingFlowProvider.notifier)
                              .selectSpot(spot);
                          context.go(AppRoutes.parkingDetail);
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.parkingDetail,
                name: 'detail',
                builder: (context, state) {
                  return Consumer(
                    builder: (context, widgetRef, _) {
                      final selectedSpot = widgetRef.watch(
                        bookingFlowProvider.select((s) => s.selectedSpot),
                      );
                      return ParkingDetailScreen(
                        spot: selectedSpot,
                        onBack: () => context.go(AppRoutes.explore),
                        onConfirmBooking: (booking) {
                          widgetRef
                              .read(bookingFlowProvider.notifier)
                              .setConfirmedBooking(booking);

                          CustomBottomSheet.show<void>(
                            context: context,
                            builder: (sheetContext) {
                              return WelcomeGateSheet(
                                parkingName: booking.parkingName,
                                onShowQRCode: () {
                                  Navigator.of(sheetContext).pop();
                                  context.go(AppRoutes.qrPass);
                                },
                              );
                            },
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.qrPass,
                name: 'pass',
                builder: (context, state) {
                  return Consumer(
                    builder: (context, widgetRef, _) {
                      final currentBooking = widgetRef.watch(
                        bookingFlowProvider.select((s) => s.currentBooking),
                      );
                      return ParkingConfirmedScreen(
                        booking: currentBooking,
                        onBackToHome: () => context.go(AppRoutes.explore),
                        onClearPass: () {
                          widgetRef
                              .read(bookingFlowProvider.notifier)
                              .clearBooking();
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
