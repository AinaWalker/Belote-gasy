import 'package:belote_protocol/belote_protocol.dart';

/// The phone side of a connection to a game host, whatever the transport.
abstract interface class HostConnection {
  /// Messages from the host. The stream ends when the connection closes.
  Stream<HostMessage> get messages;

  void send(ClientMessage message);

  Future<void> close();
}

/// The host could not be reached.
class HostUnreachable implements Exception {
  HostUnreachable([this.message = '']);

  final String message;

  @override
  String toString() => 'HostUnreachable: $message';
}
