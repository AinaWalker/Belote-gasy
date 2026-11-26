class HostBeacon {
  const HostBeacon(
      {required this.name, required this.port, this.players = 1, this.address = ''});
  final String name;
  final int port;
  final int players;
  final String address;
  String encode() => '';
  static HostBeacon? tryParse(String text, String address) => null;
}

class BeaconBroadcaster {
  static Future<BeaconBroadcaster> start(HostBeacon Function() beacon,
          {String target = '255.255.255.255',
          int port = 47801,
          Duration every = const Duration(seconds: 1)}) =>
      throw UnimplementedError();
  Future<void> stop() async {}
}

Stream<HostBeacon> discoverHosts({int port = 47801}) =>
    const Stream.empty();
