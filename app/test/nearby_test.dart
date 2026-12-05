import 'dart:async';
import 'dart:typed_data';

import 'package:belote_gasy/net/connection.dart';
import 'package:belote_gasy/net/nearby.dart';
import 'package:belote_host/belote_host.dart';
import 'package:belote_protocol/belote_protocol.dart';
import 'package:flutter_test/flutter_test.dart';

/// Two or more phones in the same room, talking through a pretend radio.
class FakeAir {
  final Map<String, FakeNearby> phones = {};
  FakeNearby? advertiser;
}

class FakeNearby implements NearbyApi {
  FakeNearby(this.air, this.id) {
    air.phones[id] = this;
  }

  final FakeAir air;
  final String id;
  String? name;
  void Function(String, String)? onInitiated;
  void Function(String, bool)? onResult;
  void Function(String)? onDisconnected;
  void Function(String, Uint8List)? onBytes;
  void Function(String, String)? onFound;
  final Set<String> connected = {};

  @override
  Future<bool> startAdvertising(
    String name, {
    required void Function(String id, String name) onInitiated,
    required void Function(String id, bool connected) onResult,
    required void Function(String id) onDisconnected,
  }) async {
    this.name = name;
    this.onInitiated = onInitiated;
    this.onResult = onResult;
    this.onDisconnected = onDisconnected;
    air.advertiser = this;
    return true;
  }

  @override
  Future<void> stopAdvertising() async => air.advertiser = null;

  @override
  Future<bool> startDiscovery(
    String name, {
    required void Function(String id, String name) onFound,
    required void Function(String id) onLost,
  }) async {
    this.onFound = onFound;
    final host = air.advertiser;
    if (host != null) scheduleMicrotask(() => onFound(host.id, host.name!));
    return true;
  }

  @override
  Future<void> stopDiscovery() async {}

  @override
  Future<bool> requestConnection(
    String name,
    String endpointId, {
    required void Function(String id, String name) onInitiated,
    required void Function(String id, bool connected) onResult,
    required void Function(String id) onDisconnected,
  }) async {
    this.onInitiated = onInitiated;
    this.onResult = onResult;
    this.onDisconnected = onDisconnected;
    final host = air.phones[endpointId]!;
    scheduleMicrotask(() {
      host.onInitiated!(id, name);
      onInitiated(endpointId, host.name!);
    });
    return true;
  }

  @override
  Future<bool> accept(
    String endpointId, {
    required void Function(String id, Uint8List bytes) onBytes,
  }) async {
    this.onBytes = onBytes;
    connected.add(endpointId);
    final other = air.phones[endpointId]!;
    if (other.connected.contains(id)) {
      scheduleMicrotask(() {
        onResult!(endpointId, true);
        other.onResult!(id, true);
      });
    }
    return true;
  }

  @override
  Future<void> send(String endpointId, Uint8List bytes) async {
    final other = air.phones[endpointId]!;
    scheduleMicrotask(() => other.onBytes?.call(id, bytes));
  }

  @override
  Future<void> disconnect(String endpointId) async {
    connected.remove(endpointId);
    final other = air.phones[endpointId]!..connected.remove(id);
    scheduleMicrotask(() {
      onDisconnected?.call(endpointId);
      other.onDisconnected?.call(id);
    });
  }

  @override
  Future<void> stopAll() async {
    for (final other in connected.toList()) {
      await disconnect(other);
    }
  }
}

Future<T> next<T extends HostMessage>(HostConnection connection) => connection
    .messages
    .where((m) => m is T)
    .cast<T>()
    .first
    .timeout(const Duration(seconds: 5));

void main() {
  test(
    'a guest finds the host over Bluetooth / Wi-Fi Direct and plays',
    () async {
      final air = FakeAir();
      final hostRadio = FakeNearby(air, 'host-phone');
      final guestRadio = FakeNearby(air, 'guest-phone');
      final room = Room(seed: 1);
      final host = await NearbyHost.start(
        room: room,
        name: 'Aina',
        api: hostRadio,
      );
      addTearDown(host.stop);

      final found = await discoverNearby(
        guestRadio,
        'Bema',
      ).first.timeout(const Duration(seconds: 5));
      expect(found.name, 'Aina');
      expect(found.endpointId, 'host-phone');

      final guest = await connectNearby(guestRadio, 'Bema', found.endpointId);
      final welcome = next<Welcome>(guest);
      guest.send(const Hello(device: 'd-b', nick: 'Bema'));
      expect((await welcome).room.players.single.nick, 'Bema');
    },
  );

  test('the guest sees the end when the host stops', () async {
    final air = FakeAir();
    final hostRadio = FakeNearby(air, 'host-phone');
    final guestRadio = FakeNearby(air, 'guest-phone');
    final host = await NearbyHost.start(
      room: Room(seed: 2),
      name: 'Aina',
      api: hostRadio,
    );
    final guest = await connectNearby(guestRadio, 'Bema', 'host-phone');
    final done = guest.messages.drain<void>();
    await host.stop();
    await done.timeout(const Duration(seconds: 5));
  });
}
