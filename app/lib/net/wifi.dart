import 'package:belote_host/belote_host.dart';

import 'connection.dart';

class WifiHost {
  static Future<WifiHost> start({required Room room, int port = 0}) =>
      throw UnimplementedError();
  int get port => 0;
  HostConnection connectSelf() => throw UnimplementedError();
  Future<void> stop() async {}
}

Future<HostConnection> connectWifi(String address, int port) =>
    throw UnimplementedError();
