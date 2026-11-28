import 'dart:async';

import 'package:belote_host/belote_host.dart';
import 'package:belote_protocol/belote_protocol.dart';

import 'connection.dart';

/// Connects the creator's own phone to the room it hosts, in-process.
/// Messages are delivered asynchronously in both directions, exactly as over
/// a network, so the room and the phone never call each other re-entrantly.
HostConnection connectLoopback(Room room) {
  final connection = _LoopbackConnection(room);
  room.connect(connection._link);
  return connection;
}

class _LoopbackConnection implements HostConnection {
  _LoopbackConnection(this._room) {
    _link = _LoopbackLink(this);
  }

  final Room _room;
  late final _LoopbackLink _link;
  final _messages = StreamController<HostMessage>.broadcast();
  bool _closed = false;
  bool _closing = false;

  @override
  Stream<HostMessage> get messages => _messages.stream;

  @override
  void send(ClientMessage message) {
    if (_closed || _closing) return;
    final text = encodeMessage(message);
    scheduleMicrotask(() {
      if (!_closed) _room.receive(_link, text);
    });
  }

  void _deliver(String text) {
    if (_closed) return;
    final message = decodeHost(text);
    scheduleMicrotask(() {
      if (!_closed) _messages.add(message);
    });
  }

  void _hostClosed() {
    scheduleMicrotask(_shutDown);
  }

  void _shutDown() {
    if (_closed) return;
    _closed = true;
    _messages.close();
  }

  @override
  Future<void> close() async {
    if (_closed || _closing) return;
    _closing = true;
    // Let the messages already sent reach the room first, as a socket would.
    scheduleMicrotask(() {
      _room.disconnect(_link);
      _shutDown();
    });
  }
}

class _LoopbackLink implements Link {
  _LoopbackLink(this._connection);

  final _LoopbackConnection _connection;

  @override
  void send(String text) => _connection._deliver(text);

  @override
  void close() => _connection._hostClosed();
}
