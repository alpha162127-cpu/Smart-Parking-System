import '../models/parking_spot.dart';

/// Local prototype dataset preserved from the initial UI screens.
///
/// Clearly identified as demonstration sample data; will be replaced by
/// remote repository queries in future API integration sprints.
class SampleParkingData {
  const SampleParkingData._();

  static const List<ParkingSpot> spots = [
    ParkingSpot(
      id: 'dlf_cyber',
      name: 'DLF Cyber Parking',
      address: 'DLF Phase 2, Sector 24, Gurugram, Haryana 122022',
      walkTime: '4 mins walk',
      availableSpots: 23,
      totalSpaces: 60,
      ratePerHour: 60,
      dailyRate: 420,
      distanceKm: 0.3,
      openingHours: 'Open 24 Hours',
      description:
          'Prototype sample facility: Multi-level covered parking near Cyber City offices with wide entry lanes and dedicated compact, sedan, and SUV bays.',
      facilities: [
        '24/7 CCTV',
        'Covered Bays',
        'Security Guard',
        'EV Charging',
      ],
      latitudeOffset: 0.0,
      longitudeOffset: 0.0,
      isFavorite: false,
    ),
    ParkingSpot(
      id: 'cyber_hub',
      name: 'Cyber Hub Parking',
      address: 'DLF Cyber City, Sector 25, Gurugram 122002',
      walkTime: '6 mins walk',
      availableSpots: 18,
      totalSpaces: 50,
      ratePerHour: 50,
      dailyRate: 350,
      distanceKm: 0.5,
      openingHours: '06:00 AM - 12:00 AM',
      description:
          'Prototype sample facility: Convenient surface and basement parking adjacent to dining and transit corridors.',
      facilities: [
        '24/7 CCTV',
        'Well Lit',
        'Two-Wheeler Zone',
      ],
      latitudeOffset: 0.25,
      longitudeOffset: 0.22,
      isFavorite: true,
    ),
    ParkingSpot(
      id: 'mall_india',
      name: 'Mall of India Parking',
      address: 'DLF Phase 2, Sector 24, Gurugram, Haryana 122022',
      walkTime: '8 mins walk',
      availableSpots: 45,
      totalSpaces: 120,
      ratePerHour: 70,
      dailyRate: 490,
      distanceKm: 0.7,
      openingHours: '08:00 AM - 11:30 PM',
      description:
          'Prototype sample facility: High-capacity indoor shopping complex garage with elevator access and oversized SUV bays.',
      facilities: [
        'Covered Bays',
        'Elevator Access',
        'EV Charging',
        'Wheelchair Access',
      ],
      latitudeOffset: -0.28,
      longitudeOffset: -0.24,
      isFavorite: false,
    ),
    ParkingSpot(
      id: 'ambience_mall',
      name: 'Ambience Mall Parking',
      address: 'NH 8, Ambience Island, DLF Phase 3, Gurugram 122002',
      walkTime: '9 mins walk',
      availableSpots: 4,
      totalSpaces: 90,
      ratePerHour: 80,
      dailyRate: 560,
      distanceKm: 1.1,
      openingHours: '09:00 AM - 11:00 PM',
      description:
          'Prototype sample facility: Express highway access parking with valet-grade wide bays and shaded two-wheeler slots.',
      facilities: [
        '24/7 CCTV',
        'Covered Bays',
        'Car Wash',
        'Security Guard',
      ],
      supportedVehicleIds: [
        'hatchback',
        'sedan',
        'suv',
        'luxury',
      ],
      latitudeOffset: 0.35,
      longitudeOffset: -0.32,
      isFavorite: false,
    ),
    ParkingSpot(
      id: 'sikanderpur_metro',
      name: 'Sikanderpur Metro Park',
      address: 'MG Road, Sector 26, Gurugram, Haryana 122002',
      walkTime: '3 mins walk',
      availableSpots: 0,
      totalSpaces: 40,
      ratePerHour: 40,
      distanceKm: 0.9,
      openingHours: '05:30 AM - 11:30 PM',
      description:
          'Prototype sample facility: Commuter-focused transit lot next to the metro concourse (currently shown full in sample data to demonstrate full-lot states).',
      facilities: [
        'Two-Wheeler Zone',
        'Security Guard',
      ],
      latitudeOffset: -0.34,
      longitudeOffset: 0.28,
      isFavorite: false,
    ),
  ];
}
