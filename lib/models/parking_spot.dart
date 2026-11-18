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
  });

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
    );
  }
}
