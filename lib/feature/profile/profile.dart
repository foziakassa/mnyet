import 'package:flutter/material.dart';
import 'package:mnyet/shared/constant/color.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _Profile();
}

class _Profile extends State<Profile> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors['primary'],
        foregroundColor: Colors.white,
        title: const Text('Profile'),
      ),
      body: const Center(child: Text('profile')),
    );
  }
}
