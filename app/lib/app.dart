import 'package:flutter/material.dart';

import 'game/table_controller.dart';
import 'ui/strings.dart';
import 'ui/table_screen.dart';

class BeloteGasyApp extends StatelessWidget {
  const BeloteGasyApp({super.key, required this.controller});

  final TableController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: Strings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
        useMaterial3: true,
      ),
      home: TableScreen(controller: controller),
    );
  }
}
