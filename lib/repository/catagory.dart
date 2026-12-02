import 'package:flutter/material.dart';

class Category {
  final String name;
  final IconData icon;
  const Category({required this.name, required this.icon});
}

final List<Category> categories = const [
  Category(name: 'Food', icon: Icons.food_bank),
  Category(name: 'Cars', icon: Icons.directions_car),
  Category(name: 'Clothing', icon: Icons.checkroom),
  Category(name: 'Beauty and Spa', icon: Icons.spa),
  Category(name: 'Electronics', icon: Icons.devices),
  Category(name: 'Hotel & Restaurant', icon: Icons.hotel),
  Category(name: 'Art and Craft', icon: Icons.architecture),
  Category(name: 'Events', icon: Icons.event),
  Category(name: 'Cinema', icon: Icons.movie),
  Category(name: 'Services', icon: Icons.build),
];
