import 'dart:math';

import 'package:flutter/material.dart';

import 'app.dart';
import 'game/table_controller.dart';
import 'game/table_game.dart';

void main() {
  runApp(BeloteGasyApp(
    controller: TableController(game: TableGame(random: Random())),
  ));
}
