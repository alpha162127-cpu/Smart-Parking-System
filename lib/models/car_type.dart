import 'package:flutter/material.dart';

class CarType {
  final String id;
  final String name;
  final String sizeSubtitle;
  final double priceMultiplier;
  final IconData icon;

  const CarType({
    required this.id,
    required this.name,
    required this.sizeSubtitle,
    required this.priceMultiplier,
    required this.icon,
  });

  static const List<CarType> defaultCarTypes = [
    CarType(
      id: 'hatchback',
      name: 'Hatchback',
      sizeSubtitle: 'Compact (Swift, i20)',
      priceMultiplier: 0.8,
      icon: Icons.directions_car_rounded,
    ),
    CarType(
      id: 'sedan',
      name: 'Sedan',
      sizeSubtitle: 'Standard (City, Verna)',
      priceMultiplier: 1.0,
      icon: Icons.directions_car_filled_rounded,
    ),
    CarType(
      id: 'suv',
      name: 'SUV / MUV',
      sizeSubtitle: 'Large (Creta, Harrier)',
      priceMultiplier: 1.3,
      icon: Icons.airport_shuttle_rounded,
    ),
    CarType(
      id: 'luxury',
      name: 'Luxury / EV',
      sizeSubtitle: 'Premium (BMW, Tesla)',
      priceMultiplier: 1.6,
      icon: Icons.electric_car_rounded,
    ),
  ];
}
