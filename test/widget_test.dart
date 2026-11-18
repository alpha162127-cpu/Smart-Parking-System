import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_parking_system/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('SmartParkingApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartParkingApp());
    expect(find.byType(SmartParkingApp), findsOneWidget);
  });
}
