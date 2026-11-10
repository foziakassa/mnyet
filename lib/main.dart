import 'package:flutter/material.dart';
import 'package:mnyet/shared/constant/font.dart';

import 'shared/constant/constant.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'mnYet', // ?? 'mnYet'
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: colors['primary']!),
        fontFamily: fonts['islandMoments'],
        textTheme: TextTheme(
          headlineMedium: TextStyle(fontFamily: fonts['islandMoments']),
        ),
      ),
      home: const MyHomePage(title: 'mnYet'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(child: Column(children: [])),
    );
  }
}
