import 'dart:typed_data';

import 'package:belote_host/belote_host.dart';

import 'connection.dart';

abstract interface class NearbyApi {
  Future<bool> startAdvertising(String name,
      {required void Function(String id, String name) onInitiated,
      required void Function(String id, bool connected) onResult,
      required void Function(String id) onDisconnected});
  Future<void> stopAdvertising();
  Future<bool> startDiscovery(String name,
      {required void Function(String id, String name) onFound,
      required void Function(String id) onLost});
  Future<void> stopDiscovery();
  Future<bool> requestConnection(String name, String endpointId,
      {required void Function(String id, String name) onInitiated,
      required void Function(String id, bool connected) onResult,
      required void Function(String id) onDisconnected});
  Future<bool> accept(String endpointId,
      {required void Function(String id, Uint8List bytes) onBytes});
  Future<void> send(String endpointId, Uint8List bytes);
  Future<void> disconnect(String endpointId);
  Future<void> stopAll();
}

class NearbyEndpoint {
  const NearbyEndpoint(this.endpointId, this.name);
  final String endpointId;
  final String name;
}

class NearbyHost {
  static Future<NearbyHost> start(
          {required Room room, required String name, required NearbyApi api}) =>
      throw UnimplementedError();
  Future<void> stop() async {}
}

Stream<NearbyEndpoint> discoverNearby(NearbyApi api, String name) =>
    const Stream.empty();

Future<HostConnection> connectNearby(
        NearbyApi api, String name, String endpointId) =>
    throw UnimplementedError();
