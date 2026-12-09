import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../multiplayer/services.dart';
import '../net/connection.dart';
import '../net/discovery.dart';
import '../net/wifi.dart';
import '../settings/settings.dart';
import 'multiplayer_screen.dart';

/// "Play with friends": choose a nickname, then host a game or join one found
/// on the local network (or typed by address).
class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key, this.services = const WifiServices()});

  final MultiplayerServices services;

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final _nick = TextEditingController();
  final _address = TextEditingController();
  final Map<String, HostBeacon> _found = {};
  StreamSubscription<HostBeacon>? _discovery;
  bool _busy = false;
  String? _error;
  bool _initialised = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    _nick.text = SettingsScope.of(context).settings.nickname ?? '';
    _discovery = widget.services.discover().listen(
      (beacon) =>
          setState(() => _found['${beacon.address}:${beacon.port}'] = beacon),
      onError: (_) {},
    );
  }

  @override
  void dispose() {
    _discovery?.cancel();
    _nick.dispose();
    _address.dispose();
    super.dispose();
  }

  String get _nickname => _nick.text.trim();

  bool get _nickValid => _nickname.isNotEmpty && _nickname.length <= 16;

  void _rememberNickname() {
    final settings = SettingsScope.of(context);
    settings.update(settings.settings.copyWith(nickname: _nickname));
  }

  Future<void> _host() async {
    if (!_nickValid || _busy) return;
    _rememberNickname();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final (session, hosted) = await widget.services.host(_nickname);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MultiplayerScreen(session: session, hosted: hosted),
        ),
      );
    } on Object {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context).joinFailedMessage);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _join(String address, int port, {bool nearby = false}) async {
    if (!_nickValid || _busy) return;
    _rememberNickname();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final session = await widget.services.join(
        address,
        port,
        _nickname,
        nearby: nearby,
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MultiplayerScreen(session: session),
        ),
      );
    } on HostUnreachable {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context).joinFailedMessage);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _joinTyped() {
    final text = _address.text.trim();
    if (text.isEmpty) return;
    final parts = text.split(':');
    final port = parts.length > 1 ? int.tryParse(parts[1]) : null;
    _join(parts.first, port ?? defaultHostPort);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final found = _found.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return Scaffold(
      key: const Key('friends'),
      appBar: AppBar(title: Text(l10n.playWithFriends)),
      // Keeps the end of the list above the phone's navigation bar.
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              key: const Key('nickname'),
              controller: _nick,
              maxLength: 16,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: l10n.nicknameLabel,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              key: const Key('host-game'),
              onPressed: _nickValid && !_busy ? _host : null,
              icon: const Icon(Icons.wifi_tethering),
              label: Text(l10n.hostGame),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 24),
            Text(l10n.gamesNearby, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (found.isEmpty) ...[
              Row(
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l10n.searchingGames)),
                ],
              ),
              const SizedBox(height: 8),
              Text(l10n.noGamesHint, style: theme.textTheme.bodySmall),
            ],
            for (final beacon in found)
              Card(
                child: ListTile(
                  key: Key('game-${beacon.address}'),
                  leading: Icon(beacon.nearby ? Icons.bluetooth : Icons.wifi),
                  title: Text(beacon.name),
                  subtitle: Text(
                    beacon.nearby
                        ? l10n.viaNearby
                        : '${l10n.viaWifi} · ${l10n.playersCount(beacon.players)}',
                  ),
                  trailing: FilledButton.tonal(
                    onPressed: _nickValid && !_busy
                        ? () => _join(
                            beacon.address,
                            beacon.port,
                            nearby: beacon.nearby,
                          )
                        : null,
                    child: Text(l10n.join),
                  ),
                ),
              ),
            const SizedBox(height: 24),
            Text(l10n.joinByAddress, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('address'),
                    controller: _address,
                    keyboardType: TextInputType.url,
                    decoration: InputDecoration(
                      hintText: l10n.addressHint,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  key: const Key('join-address'),
                  onPressed: _nickValid && !_busy ? _joinTyped : null,
                  child: Text(l10n.join),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
