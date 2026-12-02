import 'package:flutter/material.dart';

/// A marketplace listing. Until the backend exposes listings, screens use
/// the sample data in [sampleListings] below — clearly marked as samples.
/// Fields match what the Stitch design shows: photo, name, price in ETB,
/// location / distance, seller, star rating, category and type.
class Listing {
  const Listing({
    required this.id,
    required this.name,
    required this.priceEtb,
    required this.location,
    required this.distance,
    required this.seller,
    required this.rating,
    required this.category,
    required this.type,
    required this.description,
    required this.openingHours,
    required this.icon,
  });

  final String id;
  final String name;
  final int priceEtb;
  final String location;
  final String distance;
  final String seller;
  final double rating;
  final String category;
  final String type; // 'Shop', 'Service' or 'Event'
  final String description;
  final String openingHours;
  final IconData icon;

  String get formattedPrice {
    final digits = priceEtb.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return 'ETB $buffer';
  }
}

/// Sample listings for the UI only. Replace with backend data when the
/// listings endpoint exists; do not treat these as real sellers.
const List<Listing> sampleListings = [
  Listing(
    id: 'habesha-kemis',
    name: 'Handwoven Habesha Kemis',
    priceEtb: 4500,
    location: 'Bole Medhanialem',
    distance: '1.2 km away',
    seller: 'Selamawit Craft',
    rating: 4.9,
    category: 'Clothing',
    type: 'Shop',
    description:
        'Handwoven traditional Habesha kemis made by local artisans. '
        'Available in several colours and sizes.',
    openingHours: 'Mon–Sat, 9:00–18:00',
    icon: Icons.checkroom,
  ),
  Listing(
    id: 'macbook-air-m2',
    name: 'MacBook Air M2',
    priceEtb: 124000,
    location: 'Piassa',
    distance: '2.8 km away',
    seller: 'Addis Tech Store',
    rating: 4.7,
    category: 'Electronics',
    type: 'Shop',
    description:
        'MacBook Air M2, 8 GB memory, 256 GB storage. '
        'Tested and working, with charger included.',
    openingHours: 'Mon–Sat, 9:00–19:00',
    icon: Icons.laptop_mac,
  ),
  Listing(
    id: 'yirgacheffe-buna',
    name: 'Yirgacheffe Buna Ceremony Set',
    priceEtb: 2800,
    location: 'Merkato',
    distance: '3.5 km away',
    seller: 'Buna House',
    rating: 4.8,
    category: 'Food',
    type: 'Shop',
    description:
        'Traditional buna ceremony set with jebena, cups and tray, '
        'plus 1 kg of Yirgacheffe coffee beans.',
    openingHours: 'Every day, 8:00–20:00',
    icon: Icons.coffee,
  ),
  Listing(
    id: 'cinema-ticket',
    name: 'Century Cineplex Ticket',
    priceEtb: 350,
    location: 'Bole, Friendship Park',
    distance: '1.8 km away',
    seller: 'Century Cineplex',
    rating: 4.6,
    category: 'Cinema',
    type: 'Event',
    description:
        'Cinema ticket for the latest films at Century Cineplex, '
        'Bole. Evening shows available.',
    openingHours: 'Every day, 10:00–22:00',
    icon: Icons.movie,
  ),
  Listing(
    id: 'car-service',
    name: 'Car Service & Oil Change',
    priceEtb: 3500,
    location: 'Kality',
    distance: '5.0 km away',
    seller: 'Abyssinia Auto Garage',
    rating: 4.5,
    category: 'Cars',
    type: 'Service',
    description:
        'Full car service including oil change, filter check and '
        'brake inspection. Booking by phone.',
    openingHours: 'Mon–Sat, 8:00–17:00',
    icon: Icons.directions_car,
  ),
  Listing(
    id: 'hotel-room',
    name: 'Guest House Room, Bole',
    priceEtb: 2500,
    location: 'Bole, Addis Ababa',
    distance: '2.1 km away',
    seller: 'Bole Guest House',
    rating: 4.4,
    category: 'Hotel & Restaurant',
    type: 'Service',
    description:
        'Clean double room with Wi-Fi and breakfast included, '
        'close to Bole International Airport.',
    openingHours: 'Check-in from 14:00',
    icon: Icons.hotel,
  ),
];

/// In-memory favorites for v1. The backend has no favorites endpoint yet,
/// so saved listings live only for the current app session.
class FavoritesStore {
  static final ValueNotifier<Set<String>> savedIds = ValueNotifier<Set<String>>(
    <String>{},
  );

  static bool isSaved(String id) => savedIds.value.contains(id);

  static void toggle(String id) {
    final next = Set<String>.of(savedIds.value);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    savedIds.value = next;
  }
}
