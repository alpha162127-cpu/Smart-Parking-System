class ParkingSpot {
  final String id;
  final String name;
  final String address;
  final String walkTime;
  final int availableSpots;
  final double ratePerHour;
  final double latitudeOffset;
  final double longitudeOffset;
  final bool isFavorite;

  // Optional enriched prototype metadata (rendered only when available)
  final String? description;
  final double? dailyRate;
  final int? totalSpaces;
  final double? distanceKm;
  final String? openingHours;
  final List<String> facilities;
  final List<String> supportedVehicleIds;

  const ParkingSpot({
    required this.id,
    required this.name,
    required this.address,
    required this.walkTime,
    required this.availableSpots,
    required this.ratePerHour,
    required this.latitudeOffset,
    required this.longitudeOffset,
    this.isFavorite = false,
    this.description,
    this.dailyRate,
    this.totalSpaces,
    this.distanceKm,
    this.openingHours,
    this.facilities = const [],
    this.supportedVehicleIds = const [
      'two_wheeler',
      'hatchback',
      'sedan',
      'suv',
      'luxury',
    ],
  });

  bool supportsVehicle(String carTypeId) {
    return supportedVehicleIds.contains(carTypeId);
  }

  ParkingSpot copyWith({
    String? id,
    String? name,
    String? address,
    String? walkTime,
    int? availableSpots,
    double? ratePerHour,
    double? latitudeOffset,
    double? longitudeOffset,
    bool? isFavorite,
    String? description,
    double? dailyRate,
    int? totalSpaces,
    double? distanceKm,
    String? openingHours,
    List<String>? facilities,
    List<String>? supportedVehicleIds,
  }) {
    return ParkingSpot(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      walkTime: walkTime ?? this.walkTime,
      availableSpots: availableSpots ?? this.availableSpots,
      ratePerHour: ratePerHour ?? this.ratePerHour,
      latitudeOffset: latitudeOffset ?? this.latitudeOffset,
      longitudeOffset: longitudeOffset ?? this.longitudeOffset,
      isFavorite: isFavorite ?? this.isFavorite,
      description: description ?? this.description,
      dailyRate: dailyRate ?? this.dailyRate,
      totalSpaces: totalSpaces ?? this.totalSpaces,
      distanceKm: distanceKm ?? this.distanceKm,
      openingHours: openingHours ?? this.openingHours,
      facilities: facilities ?? this.facilities,
      supportedVehicleIds: supportedVehicleIds ?? this.supportedVehicleIds,
    );
  }
}
