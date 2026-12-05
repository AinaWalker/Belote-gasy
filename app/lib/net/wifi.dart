import 'dart:async';
import 'dart:io';

import 'package:belote_host/belote_host.dart';
import 'package:belote_protocol/belote_protocol.dart';

import 'connection.dart';
import 'loopback.dart';

/// Default TCP port of a "Play with friends" host on the local network.
const defaultHostPort = 47800;

/// A game host reachable on the local network (Wi-Fi or phone hotspot): a
/// WebSocket server on the host phone, one [Room] behind it.
class WifiHost {
  WifiHost._(this.room, this._server);

  /// Starts listening on [port] (0 picks a free port).
  static Future<WifiHost> start({
    required Room room,
    int port = defaultHostPort,
  }) async {
    final HttpServer server;
    try {
      server = await HttpServer.bind(InternetAddress.anyIPv4, port);
    } on SocketException {
      // The usual port is taken: any free port will do, the beacon says which.
      if (port == 0) rethrow;
      return start(room: room, port: 0);
    }
    final host = WifiHost._(room, server);
    server.listen(host._onRequest);
    return host;
  }

  final Room room;
  final HttpServer _server;
  final Set<WebSocket> _sockets = {};

  int get port => _server.port;

  /// The creator's own phone, connected in-process.
  HostConnection connectSelf() => connectLoopback(room);

  Future<void> _onRequest(HttpRequest request) async {
    if (!WebSocketTransformer.isUpgradeRequest(request)) {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
      return;
    }
    final socket = await WebSocketTransformer.upgrade(request);
    socket.pingInterval = const Duration(seconds: 5);
    _sockets.add(socket);
    final link = _SocketLink(socket);
    room.connect(link);
    socket.listen(
      (data) {
        if (data is String) {
          room.receive(link, data);
        } else {
          socket.close(WebSocketStatus.unsupportedData);
        }
      },
      onDone: () {
        _sockets.remove(socket);
        room.disconnect(link);
      },
      onError: (_) {},
      cancelOnError: true,
    );
  }

  /// Stops accepting players, closes the room and every connection.
  Future<void> stop() async {
    room.close();
    await _server.close(force: true);
    for (final socket in _sockets.toList()) {
      await socket.close(WebSocketStatus.goingAway);
    }
    _sockets.clear();
  }

  /// This phone's IPv4 addresses on the local network, to show to guests who
  /// type the address by hand.
  static Future<List<String>> localAddresses() async {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
    );
    return [
      for (final interface in interfaces)
        for (final address in interface.addresses) address.address,
    ];
  }
}

class _SocketLink implements Link {
  _SocketLink(this._socket);

  final WebSocket _socket;

  @override
  void send(String text) {
    if (_socket.readyState == WebSocket.open) _socket.add(text);
  }

  @override
  void close() => _socket.close(WebSocketStatus.normalClosure);
}

/// Connects to a host on the local network.
Future<HostConnection> connectWifi(
  String address,
  int port, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final WebSocket socket;
  try {
    socket = await WebSocket.connect('ws://$address:$port').timeout(timeout);
  } on Object catch (e) {
    throw HostUnreachable('$address:$port ($e)');
  }
  socket.pingInterval = const Duration(seconds: 5);
  return _SocketConnection(socket);
}

class _SocketConnection implements HostConnection {
  _SocketConnection(this._socket) {
    _socket.listen(
      (data) {
        if (data is! String) return;
        try {
          _messages.add(decodeHost(data));
        } on FormatException {
          // A message we do not understand (newer host): ignore it.
        }
      },
      onDone: _messages.close,
      onError: (_) {},
      cancelOnError: true,
    );
  }

  final WebSocket _socket;
  final _messages = StreamController<HostMessage>.broadcast();

  @override
  Stream<HostMessage> get messages => _messages.stream;

  @override
  void send(ClientMessage message) {
    if (_socket.readyState == WebSocket.open) {
      _socket.add(encodeMessage(message));
    }
  }

  @override
  Future<void> close() => _socket.close(WebSocketStatus.normalClosure);
}
