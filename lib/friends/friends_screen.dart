import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../l10n/l10n.dart';
import '../session/session.dart';
import '../sync/cloud.dart';
import '../theme/avatar_palette.dart';
import '../theme/darts_space.dart';
import '../ui/player_avatar.dart';
import 'friend_code.dart';
import 'friends_gateway.dart';

/// Why the server could not be asked.
enum _Problem { offline, notReady, noOwnPlayer }

_Problem _problemOf(Object error) {
  if (error is! CloudNotReady && error is! CloudRefused) {
    debugPrint('Friends: server not reached: $error');
  }
  return switch (error) {
    CloudNotReady() => _Problem.notReady,
    CloudRefused() => _Problem.noOwnPlayer,
    _ => _Problem.offline,
  };
}

/// What the screen shows once the server answered.
class _Data {
  const _Data(this.code, this.requests, this.friends);

  final String code;
  final List<FriendRequest> requests;
  final List<CloudFriend> friends;
}

/// The account's friend code, the requests waiting, and the friends.
class FriendsScreen extends StatefulWidget {
  const FriendsScreen({
    super.key,
    required this.friends,
    required this.onFriendsChanged,
    this.initialCode,
    this.claimRefused,
  });

  final FriendsGateway friends;

  /// Whether the server refused to bind the own player to the account
  /// (`AccountController.ownPlayerClaimRefused`): said instead of the
  /// generic "profile not ready".
  final bool Function()? claimRefused;

  /// Called when the friends may have changed, so that the device brings
  /// them into its players (a sync).
  final Future<void> Function() onFriendsChanged;

  /// A code the page address carried: opens the add dialog with it.
  final String? initialCode;

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  _Data? _data;
  _Problem? _problem;
  var _loaded = false;

  FriendsGateway get _gateway => widget.friends;

  bool get _claimRefused =>
      _problem == _Problem.noOwnPlayer &&
      (widget.claimRefused?.call() ?? false);

  @override
  void initState() {
    super.initState();
    unawaited(_load().then((_) => _firstLoad()));
  }

  /// Asks the server for everything the screen shows. Without an own
  /// player bound there yet, a sync binds it: tried again once after it.
  Future<void> _load({bool retry = true}) async {
    try {
      final data = _Data(
        await _gateway.myCode(),
        await _gateway.requests(),
        await _gateway.friends(),
      );
      if (mounted) {
        setState(() {
          _data = data;
          _problem = null;
          _loaded = true;
        });
      }
    } catch (error) {
      if (error is CloudRefused && retry && mounted) {
        await _friendsChanged();
        return _load(retry: false);
      }
      if (mounted) {
        setState(() {
          _problem = _problemOf(error);
          _loaded = true;
        });
      }
    }
  }

  Future<void> _friendsChanged() async {
    try {
      await widget.onFriendsChanged();
    } catch (error) {
      debugPrint('Friends: sync after a change failed: $error');
      if (mounted) _say(context.l10n.friendsSyncFailed);
    }
  }

  /// An action failed: says so, and reads the server again, so that a
  /// passing error does not leave the actions disabled.
  Future<void> _actionFailed(Object error, [String? message]) async {
    final problem = _problemOf(error);
    if (!mounted) return;
    _say(message ?? _problemText(context.l10n, problem));
    await _load();
  }

  String _problemText(AppLocalizations l10n, _Problem problem) =>
      switch (problem) {
        _Problem.offline => l10n.friendsConnectionFailed,
        _Problem.notReady => l10n.accountProblemServerNotReady,
        _Problem.noOwnPlayer when _claimRefused => l10n.friendsClaimRefused,
        _Problem.noOwnPlayer => l10n.friendsNoOwnPlayer,
      };

  /// Brings in friends accepted since the last sync, and opens the add
  /// dialog for a code the page address carried.
  void _firstLoad() {
    if (!mounted || _data == null) return;
    unawaited(_friendsChanged());
    if (widget.initialCode != null) unawaited(_add(widget.initialCode));
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _copy(String text, String done) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) _say(done);
  }

  Future<void> _showQr(String code) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.l10n.friendsQrTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: DartsSpace.qrSize,
            child: QrImageView(
              data: friendLink(code),
              backgroundColor: qrBackground,
              semanticsLabel: context.l10n.friendsQrTitle,
            ),
          ),
          const SizedBox(height: DartsSpace.md),
          Text(
            formatFriendCode(code),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: DartsSpace.sm),
          Text(context.l10n.friendsQrHint),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
      ],
    ),
  );

  Future<void> _add([String? code]) async {
    final outcome = await showAddFriendDialog(
      context,
      send: _gateway.request,
      initialCode: code,
    );
    if (outcome == null || !mounted) return;
    _say(
      outcome == FriendRequestOutcome.friends
          ? context.l10n.friendsNowFriends
          : context.l10n.friendsRequestSent,
    );
    await _load();
    if (outcome == FriendRequestOutcome.friends) await _friendsChanged();
  }

  Future<void> _answer(FriendRequest request, {required bool accept}) async {
    try {
      await _gateway.answer(request.fromUser, accept: accept);
    } catch (error) {
      await _actionFailed(error);
      return;
    }
    await _load();
    if (accept) await _friendsChanged();
  }

  Future<void> _changeCode() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.friendsChangeCode),
        content: Text(context.l10n.friendsChangeCodeBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            key: const Key('confirm-change-code'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.friendsChangeCodeConfirm),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false)) return;
    try {
      await _gateway.changeCode();
    } catch (error) {
      await _actionFailed(error);
      return;
    }
    await _load();
  }

  /// "Retirer": ends the friendship once confirmed; the next sync turns the
  /// friend into a local player (docs/adr/0012).
  Future<void> _remove(CloudFriend friend) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.friendsRemoveTitle(friend.name)),
        content: Text(l10n.friendsRemoveBody(friend.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            key: const Key('confirm-remove-friend'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.friendsRemove),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false) || !mounted) return;
    try {
      await _gateway.remove(friend.userId);
    } catch (error) {
      await _actionFailed(error, l10n.friendsRemoveFailed);
      return;
    }
    await _load();
    await _friendsChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final data = _data;
    final online = _problem == null;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.friendsTitle),
        actions: [
          PopupMenuButton<void>(
            key: const Key('friends-menu'),
            itemBuilder: (_) => [
              PopupMenuItem(
                key: const Key('friends-change-code'),
                enabled: online && data != null,
                onTap: _changeCode,
                child: Text(l10n.friendsChangeCode),
              ),
            ],
          ),
        ],
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(DartsSpace.lg),
              children: [
                if (_problem case final problem?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: DartsSpace.md),
                    child: Semantics(
                      liveRegion: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _problemText(l10n, problem),
                            key: const Key('friends-problem'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                          if (!_claimRefused)
                            TextButton(
                              key: const Key('friends-retry'),
                              onPressed: _load,
                              child: Text(l10n.accountSyncRetry),
                            ),
                        ],
                      ),
                    ),
                  ),
                if (data != null) ..._codeRow(context, data.code),
                FilledButton.icon(
                  key: const Key('friends-add'),
                  onPressed: online ? _add : null,
                  icon: const Icon(Icons.person_add_alt_1),
                  label: Text(l10n.friendsAdd),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(DartsSpace.tap),
                  ),
                ),
                if (data != null) ..._lists(context, data),
              ],
            ),
    );
  }

  List<Widget> _codeRow(BuildContext context, String code) {
    final l10n = context.l10n;
    return [
      Row(
        children: [
          Expanded(
            child: Text(
              l10n.friendsYourCode(formatFriendCode(code)),
              key: const Key('friends-code'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          IconButton(
            key: const Key('friends-copy-code'),
            tooltip: l10n.friendsCopyCode,
            icon: const Icon(Icons.copy),
            onPressed: () =>
                _copy(formatFriendCode(code), l10n.friendsCodeCopied),
          ),
        ],
      ),
      Wrap(
        spacing: DartsSpace.sm,
        runSpacing: DartsSpace.itemGap,
        children: [
          OutlinedButton.icon(
            key: const Key('friends-qr'),
            onPressed: () => _showQr(code),
            icon: const Icon(Icons.qr_code_2),
            label: Text(l10n.friendsShowQr),
          ),
          OutlinedButton.icon(
            key: const Key('friends-copy-link'),
            onPressed: () => _copy(friendLink(code), l10n.friendsLinkCopied),
            icon: const Icon(Icons.link),
            label: Text(l10n.friendsCopyLink),
          ),
        ],
      ),
      const SizedBox(height: DartsSpace.lg),
    ];
  }

  List<Widget> _lists(BuildContext context, _Data data) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final online = _problem == null;
    Player player(String id, String name, String? icon, String? color) =>
        Player(id: id, name: name, avatarIcon: icon, avatarColor: color);
    return [
      if (data.requests.isNotEmpty) ...[
        const SizedBox(height: DartsSpace.sectionAbove),
        Text(
          l10n.friendsRequestsHeading(data.requests.length),
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: DartsSpace.sectionBelow),
        for (final request in data.requests) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: PlayerAvatar(
              player: player(
                request.fromUser,
                request.name,
                request.avatarIcon,
                request.avatarColor,
              ),
              size: DartsSpace.avatarLg,
            ),
            title: Text(request.name),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Wrap(
              spacing: DartsSpace.sm,
              runSpacing: DartsSpace.itemGap,
              children: [
                TextButton(
                  key: Key('friend-refuse-${request.fromUser}'),
                  onPressed: online
                      ? () => _answer(request, accept: false)
                      : null,
                  child: Text(l10n.friendsRefuse),
                ),
                FilledButton(
                  key: Key('friend-accept-${request.fromUser}'),
                  onPressed: online
                      ? () => _answer(request, accept: true)
                      : null,
                  child: Text(l10n.friendsAccept),
                ),
              ],
            ),
          ),
        ],
      ],
      if (data.friends.isEmpty && data.requests.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: DartsSpace.sectionAbove),
          child: Text(l10n.friendsEmpty, style: theme.textTheme.bodyMedium),
        ),
      if (data.friends.isNotEmpty) ...[
        const SizedBox(height: DartsSpace.sectionAbove),
        Text(l10n.friendsListHeading, style: theme.textTheme.titleMedium),
        const SizedBox(height: DartsSpace.sectionBelow),
        for (final friend in data.friends)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: PlayerAvatar(
              player: player(
                friend.playerId,
                friend.name,
                friend.avatarIcon,
                friend.avatarColor,
              ),
              size: DartsSpace.avatarLg,
            ),
            title: Text(friend.name),
            trailing: PopupMenuButton<void>(
              key: Key('friend-menu-${friend.userId}'),
              tooltip: l10n.friendsMoreActions(friend.name),
              enabled: online,
              itemBuilder: (_) => [
                PopupMenuItem(
                  key: Key('friend-remove-${friend.userId}'),
                  onTap: () => _remove(friend),
                  child: Text(l10n.friendsRemove),
                ),
              ],
            ),
          ),
      ],
    ];
  }
}

/// Asks for a code and sends the request, the answer told under the field;
/// pops the outcome once the owner was asked or the friendship made.
/// Asks for a friend code and sends the request through [send], the answer
/// told under the field; the outcome once the owner was asked or the
/// friendship made, null when dismissed. Shared by the Amis screen and the
/// player pick of a new session.
Future<FriendRequestOutcome?> showAddFriendDialog(
  BuildContext context, {
  required Future<FriendRequestOutcome> Function(String code) send,
  String? initialCode,
}) => showDialog<FriendRequestOutcome>(
  context: context,
  builder: (_) => _AddFriendDialog(send: send, initialCode: initialCode),
);

class _AddFriendDialog extends StatefulWidget {
  const _AddFriendDialog({required this.send, this.initialCode});

  final Future<FriendRequestOutcome> Function(String code) send;
  final String? initialCode;

  @override
  State<_AddFriendDialog> createState() => _AddFriendDialogState();
}

class _AddFriendDialogState extends State<_AddFriendDialog> {
  late final _code = TextEditingController(text: widget.initialCode);
  var _busy = false;

  /// What was said about the last code, as a text for the language in use.
  String Function(AppLocalizations)? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_code.text.trim().isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    String Function(AppLocalizations)? error;
    try {
      final outcome = await widget.send(_code.text);
      switch (outcome) {
        case FriendRequestOutcome.sent || FriendRequestOutcome.friends:
          if (mounted) Navigator.of(context).pop(outcome);
          return;
        case FriendRequestOutcome.alreadyFriends:
          error = (l10n) => l10n.friendsAlreadyFriends;
        case FriendRequestOutcome.own:
          error = (l10n) => l10n.friendsOwnCode;
        case FriendRequestOutcome.unknown:
          error = (l10n) => l10n.friendsCodeUnknown;
        case FriendRequestOutcome.rateLimited:
          error = (l10n) => l10n.friendsRateLimited;
        case FriendRequestOutcome.noOwnPlayer:
          error = (l10n) => l10n.friendsNoOwnPlayer;
      }
    } catch (e) {
      debugPrint('Friends: request not sent: $e');
      error = switch (e) {
        CloudNotReady() => (l10n) => l10n.accountProblemServerNotReady,
        CloudRefused() => (l10n) => l10n.friendsNoOwnPlayer,
        _ => (l10n) => l10n.friendsConnectionFailed,
      };
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.friendsAdd),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('friend-code-field'),
            controller: _code,
            autofocus: true,
            enabled: !_busy,
            autocorrect: false,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: l10n.friendsCodeLabel,
              error: _error == null
                  ? null
                  : Semantics(liveRegion: true, child: Text(_error!(l10n))),
            ),
            onSubmitted: (_) => _send(),
          ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.only(top: DartsSpace.md),
              child: LinearProgressIndicator(key: Key('friend-code-busy')),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: const Key('friend-code-send'),
          onPressed: _busy ? null : _send,
          child: Text(l10n.friendsSend),
        ),
      ],
    );
  }
}
