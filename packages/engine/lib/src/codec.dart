import 'card.dart';
import 'game_mode.dart';
import 'negotiation.dart';
import 'seat.dart';

String cardCode(Card card) => throw UnimplementedError();
Card cardFromCode(String code) => throw UnimplementedError();
String seatCode(Seat seat) => throw UnimplementedError();
Seat seatFromCode(String code) => throw UnimplementedError();
Map<String, Object?> bidToJson(BidAction action) => throw UnimplementedError();
BidAction bidFromJson(Seat seat, Map<String, Object?> json) =>
    throw UnimplementedError();
GameMode modeFromName(String name) => throw UnimplementedError();
