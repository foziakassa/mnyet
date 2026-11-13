import 'package:flutter/material.dart';

class Category {
  final String name;
  final IconData icon;
  const Category({required this.name, required this.icon});
}

final List<Category> categories = const [
  Category(name: 'Food', icon: Icons.food_bank),
  Category(name: 'Cars', icon: Icons.car_crash),
  Category(name: 'Clothings', icon: Icons.collections_sharp),
  Category(name: 'Beauty and Spa', icon: Icons.spa),
  Category(name: 'Electronics', icon: Icons.electrical_services_sharp),
  Category(name: 'Hotel and Restorant', icon: Icons.hotel),
  Category(name: 'Art and Craft', icon: Icons.architecture),
  Category(name: 'Event', icon: Icons.event),
  Category(name: 'Cinima', icon: Icons.movie),
];
