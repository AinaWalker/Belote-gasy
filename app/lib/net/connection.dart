import 'package:belote_protocol/belote_protocol.dart';

abstract interface class HostConnection {
  Stream<HostMessage> get messages;
  void send(ClientMessage message);
  Future<void> close();
}

class HostUnreachable implements Exception {}
