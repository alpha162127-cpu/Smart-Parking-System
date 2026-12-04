import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_parking_system/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  void configureMobileSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('MapExplore renders simulated prototype and opens detail screen',
      (WidgetTester tester) async {
    configureMobileSurface(tester);

    await tester.pumpWidget(
      const ProviderScope(
        child: SmartParkingApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Simulated Map Prototype'), findsOneWidget);
    expect(find.text('DLF Cyber Parking'), findsOneWidget);
    expect(find.text('Book Now'), findsWidgets);

    await tester.tap(find.text('Book Now').first);
    await tester.pumpAndSettle();

    expect(find.text('Parking details'), findsOneWidget);
    expect(find.text('DLF Cyber Parking'), findsOneWidget);
  });

  testWidgets('Search filters by name/location and handles empty state',
      (WidgetTester tester) async {
    configureMobileSurface(tester);

    await tester.pumpWidget(
      const ProviderScope(
        child: SmartParkingApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('BOOKING FOR'));
    await tester.pumpAndSettle();

    expect(find.text('RECENT SEARCHES (LOCAL)'), findsOneWidget);
    expect(find.text('Mall of India Parking'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'MG Road');
    await tester.pumpAndSettle();

    expect(find.text('Sikanderpur Metro Park'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'NonExistentParkingLotXYZ');
    await tester.pumpAndSettle();

    expect(find.text('No parking spots found'), findsOneWidget);
  });

  testWidgets(
      'Detail pricing uses selected spot ratePerHour and QR pass handles empty & active states',
      (WidgetTester tester) async {
    configureMobileSurface(tester);

    await tester.pumpWidget(
      const ProviderScope(
        child: SmartParkingApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify QR Pass empty state before any booking via BottomNavigationBar
    await tester.tap(find.text('Pass'));
    await tester.pumpAndSettle();
    expect(find.text('No active parking ticket'), findsOneWidget);

    // Navigate to Search and pick Mall of India Parking (ratePerHour = 70)
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Mall of India');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Book Now').first);
    await tester.pumpAndSettle();

    // 70/hr * 1.0 (Sedan) * 2 hrs = 140
    expect(find.text('Book Now • ₹140'), findsOneWidget);
    expect(find.text('₹490/day'), findsOneWidget);

    await tester.tap(find.text('Book Now • ₹140'));
    await tester.pumpAndSettle();

    expect(find.text('Show QR Pass'), findsOneWidget);
    await tester.tap(find.text('Show QR Pass'));
    await tester.pumpAndSettle();

    expect(find.text('Parking Pass'), findsOneWidget);
    expect(find.text('Prototype Pass'), findsOneWidget);
    expect(
      find.text(
        'Local demonstration QR code only. Not backend-verified or valid for real gate access.',
      ),
      findsOneWidget,
    );
  });
}
