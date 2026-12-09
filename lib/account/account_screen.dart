import 'package:flutter/material.dart';

import '../friends/friends_screen.dart';
import '../l10n/l10n.dart';
import '../session/session.dart';
import '../theme/darts_space.dart';
import '../ui/avatar_picker.dart';
import '../ui/player_avatar.dart';
import 'account.dart';
import 'account_controller.dart';

/// What to tell the person about [problem]; null when nothing should be
/// said (they closed the Google window themselves).
String? accountProblemText(AppLocalizations l10n, AccountProblem problem) =>
    switch (problem) {
      AccountProblem.wrongCredentials => l10n.accountProblemWrongCredentials,
      AccountProblem.emailNotConfirmed => l10n.accountProblemEmailNotConfirmed,
      AccountProblem.emailTaken => l10n.accountProblemEmailTaken,
      AccountProblem.weakPassword => l10n.accountProblemWeakPassword,
      AccountProblem.invalidEmail => l10n.accountProblemInvalidEmail,
      AccountProblem.tooManyEmails => l10n.accountProblemTooManyEmails,
      AccountProblem.network => l10n.accountProblemNetwork,
      AccountProblem.serverNotReady => l10n.accountProblemServerNotReady,
      AccountProblem.cancelled => null,
      AccountProblem.unknown => l10n.accountProblemUnknown,
    };

/// What went wrong with a request, to be told in the language in use
/// when it is shown.
AccountProblem problemOf(Object error) =>
    error is AccountException ? error.problem : AccountProblem.unknown;

/// Signs out, asking first when the latest games could not be sent to the
/// account: signing out then loses them. Throws what the sign-out throws.
Future<void> signOutAsking(
  BuildContext context,
  AccountController account,
) async {
  try {
    await account.signOut();
  } on UnsyncedChanges {
    if (!context.mounted) return;
    final losing = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.accountSignOutBlockedTitle),
        content: Text(context.l10n.accountSignOutBlockedBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.accountStaySignedIn),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.accountSignOutAnyway),
          ),
        ],
      ),
    );
    if (losing ?? false) await account.signOut(losingChanges: true);
  }
}

/// Opens the Amis screen of [account], which must have a friends gateway.
/// [code] is a friend code to offer to add, from a link.
Future<void> openFriends(
  BuildContext context,
  AccountController account, {
  String? code,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => FriendsScreen(
      friends: account.friends!,
      onFriendsChanged: account.sync,
      claimRefused: () => account.ownPlayerClaimRefused,
      initialCode: code,
    ),
  ),
);

/// Signing in to an account, and what it does once signed in.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, required this.account});

  final AccountController account;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: account,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: Text(
          account.user == null
              ? context.l10n.accountTitle
              : context.l10n.accountMyTitle,
        ),
      ),
      body: account.user == null
          ? SignInPanel(account: account)
          : _SignedIn(account: account, user: account.user!),
    ),
  );
}

enum _Mode { signIn, signUp }

/// What the sign-in form tells the person once a request went through.
enum _Notice { signUpSent, resetSent }

/// Signing in or creating an account: email and password, or Google.
class SignInPanel extends StatefulWidget {
  const SignInPanel({
    super.key,
    required this.account,
    this.header = const [],
    this.footer = const [],
  });

  final AccountController account;

  /// Shown above the form, in place of the line on what an account does.
  final List<Widget> header;

  /// Shown under the form.
  final List<Widget> footer;

  @override
  State<SignInPanel> createState() => _SignInPanelState();
}

class _SignInPanelState extends State<SignInPanel> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _mode = _Mode.signIn;
  var _busy = false;
  var _hidePassword = true;
  AccountProblem? _problem;

  /// What was said, and the address it was said about.
  (_Notice, String)? _notice;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() request) async {
    setState(() {
      _busy = true;
      _problem = null;
      _notice = null;
    });
    try {
      await request();
    } catch (error) {
      if (mounted) setState(() => _problem = problemOf(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final email = _email.text.trim();
    final password = _password.text;
    await _run(() async {
      if (_mode == _Mode.signIn) {
        await widget.account.signIn(email, password);
        return;
      }
      // Whatever the server says about this address, the person is told the
      // same thing, so the form never reveals whether it has an account:
      // "confirm your email" (Supabase's answer for a new address, and for
      // a known one when it confirms emails) and "already registered"
      // (its answer for a known one when it does not) look alike here. An
      // [AccountProblem.emailTaken] from signing up is therefore no error.
      try {
        final outcome = await widget.account.signUp(email, password);
        if (outcome == SignUpOutcome.signedIn) return;
      } on AccountException catch (error) {
        if (error.problem != AccountProblem.emailTaken) rethrow;
      }
      if (mounted) {
        setState(() {
          _mode = _Mode.signIn;
          _notice = (_Notice.signUpSent, email);
        });
      }
    });
  }

  Future<void> _forgotPassword() async {
    final email = await showDialog<String>(
      context: context,
      builder: (_) => _ResetDialog(initialEmail: _email.text.trim()),
    );
    if (email == null) return;
    await _run(() async {
      await widget.account.sendPasswordReset(email);
      if (mounted) {
        setState(() => _notice = (_Notice.resetSent, email));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final signingUp = _mode == _Mode.signUp;
    final error = _problem == null ? null : accountProblemText(l10n, _problem!);
    return ListView(
      padding: const EdgeInsets.all(DartsSpace.lg),
      children: [
        if (widget.header.isNotEmpty)
          ...widget.header
        else
          Text(l10n.accountIntro, style: theme.textTheme.bodyLarge),
        const SizedBox(height: DartsSpace.xl),
        SegmentedButton<_Mode>(
          segments: [
            ButtonSegment(
              value: _Mode.signIn,
              label: Text(l10n.accountModeSignIn),
            ),
            ButtonSegment(
              value: _Mode.signUp,
              label: Text(l10n.accountModeSignUp),
            ),
          ],
          selected: {_mode},
          showSelectedIcon: false,
          onSelectionChanged: _busy
              ? null
              : (selected) => setState(() {
                  _mode = selected.single;
                  _problem = null;
                }),
        ),
        const SizedBox(height: DartsSpace.lg),
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              children: [
                TextFormField(
                  key: const Key('account-email'),
                  controller: _email,
                  // readOnly, not disabled: a disabled field loses focus and
                  // the phone keyboard would not come back after an error.
                  readOnly: _busy,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.accountEmailLabel,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
                        ? null
                        : l10n.accountEmailInvalid;
                  },
                ),
                const SizedBox(height: DartsSpace.fieldGap),
                TextFormField(
                  key: const Key('account-password'),
                  controller: _password,
                  readOnly: _busy,
                  obscureText: _hidePassword,
                  autofillHints: [
                    signingUp
                        ? AutofillHints.newPassword
                        : AutofillHints.password,
                  ],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: l10n.accountPasswordLabel,
                    helperText: signingUp ? l10n.accountPasswordHelper : null,
                    helperMaxLines: 3,
                    errorMaxLines: 3,
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: _hidePassword
                          ? l10n.accountPasswordShow
                          : l10n.accountPasswordHide,
                      icon: Icon(
                        _hidePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _hidePassword = !_hidePassword),
                    ),
                  ),
                  validator: (value) {
                    final password = value ?? '';
                    if (password.isEmpty) return l10n.accountPasswordEmpty;
                    if (signingUp && !isStrongPassword(password)) {
                      return l10n.accountPasswordWeak;
                    }
                    return null;
                  },
                ),
                if (!signingUp)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      key: const Key('account-forgot-password'),
                      onPressed: _busy ? null : _forgotPassword,
                      child: Text(l10n.accountForgotPassword),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: DartsSpace.fieldGap),
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              key: const Key('account-error'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        ],
        if (_notice case (final kind, final email)) ...[
          const SizedBox(height: DartsSpace.fieldGap),
          Text(switch (kind) {
            _Notice.signUpSent => l10n.accountSignUpNotice,
            _Notice.resetSent => l10n.accountResetSent(email),
          }, key: const Key('account-notice')),
        ],
        const SizedBox(height: DartsSpace.sectionAbove),
        FilledButton(
          key: const Key('account-submit'),
          onPressed: _busy ? null : _submit,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(DartsSpace.tap),
          ),
          child: _busy
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  signingUp ? l10n.accountSubmitSignUp : l10n.accountModeSignIn,
                ),
        ),
        if (widget.account.offersGoogle) ...[
          const SizedBox(height: DartsSpace.fieldGap),
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: DartsSpace.md),
                child: Text(l10n.accountOr, style: theme.textTheme.bodyMedium),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: DartsSpace.fieldGap),
          OutlinedButton.icon(
            key: const Key('account-google'),
            onPressed: _busy
                ? null
                : () => _run(widget.account.signInWithGoogle),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(DartsSpace.tap),
            ),
            icon: const Icon(Icons.account_circle_outlined),
            label: Text(l10n.accountGoogle),
          ),
        ],
        ...widget.footer,
      ],
    );
  }
}

class _ResetDialog extends StatefulWidget {
  const _ResetDialog({required this.initialEmail});

  final String initialEmail;

  @override
  State<_ResetDialog> createState() => _ResetDialogState();
}

class _ResetDialogState extends State<_ResetDialog> {
  late final _email = TextEditingController(text: widget.initialEmail);
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _send() {
    if (_form.currentState!.validate()) {
      Navigator.of(context).pop(_email.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.accountResetTitle),
    content: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(context.l10n.accountResetHelper),
          const SizedBox(height: DartsSpace.md),
          TextFormField(
            key: const Key('reset-email'),
            controller: _email,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(
              labelText: context.l10n.accountEmailLabel,
              errorMaxLines: 3,
            ),
            onFieldSubmitted: (_) => _send(),
            validator: (value) => (value?.contains('@') ?? false)
                ? null
                : context.l10n.accountEmailInvalid,
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.commonCancel),
      ),
      FilledButton(
        onPressed: _send,
        child: Text(context.l10n.accountResetSend),
      ),
    ],
  );
}

class _SignedIn extends StatefulWidget {
  const _SignedIn({required this.account, required this.user});

  final AccountController account;
  final AccountUser user;

  @override
  State<_SignedIn> createState() => _SignedInState();
}

class _SignedInState extends State<_SignedIn> {
  var _busy = false;
  AccountProblem? _problem;

  AccountController get _account => widget.account;

  Future<void> _run(Future<void> Function() request) async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await request();
    } catch (error) {
      if (mounted) setState(() => _problem = problemOf(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sync() async {
    try {
      await _account.sync();
    } catch (_) {
      // The status line says it failed.
    }
  }

  Future<void> _renameOwnPlayer() => showDialog<void>(
    context: context,
    builder: (_) => _OwnNameDialog(account: _account),
  );

  Future<void> _pickOwnAvatar() async {
    final own = _account.ownPlayer;
    if (own == null) return;
    final choice = await showAvatarPicker(context, own);
    if (choice == null) return;
    await _account.setOwnAvatar(choice.icon, choice.color);
  }

  Future<void> _signOut() => _run(() => signOutAsking(context, _account));

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final colors = Theme.of(context).colorScheme;
        return AlertDialog(
          title: Text(context.l10n.accountDeleteTitle),
          content: Text(context.l10n.accountDeleteBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(context.l10n.commonCancel),
            ),
            FilledButton(
              key: const Key('confirm-delete-account'),
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(context.l10n.commonDelete),
            ),
          ],
        );
      },
    );
    if (confirmed ?? false) await _run(_account.deleteAccount);
  }

  String _syncLine(AppLocalizations l10n) => switch (_account.status) {
    SyncStatus.syncing => l10n.accountSyncing,
    SyncStatus.failed when _account.serverNotReady =>
      l10n.accountSyncServerNotReady,
    SyncStatus.failed => l10n.accountSyncFailed,
    SyncStatus.idle => switch (_account.lastSynced) {
      final at? => l10n.accountSyncedAt(
        '${at.hour.toString().padLeft(2, '0')}:'
        '${at.minute.toString().padLeft(2, '0')}',
      ),
      null => l10n.accountSyncedAll,
    },
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final syncing = _account.status == SyncStatus.syncing;
    final failed = _account.status == SyncStatus.failed;
    final own = _account.ownPlayer;
    final error = _problem == null ? null : accountProblemText(l10n, _problem!);
    return ListView(
      padding: const EdgeInsets.all(DartsSpace.lg),
      children: [
        Center(
          child: Semantics(
            button: own != null,
            label: l10n.avatarChange,
            child: InkResponse(
              key: const Key('avatar-own-player'),
              radius: 48,
              onTap: _busy || own == null ? null : _pickOwnAvatar,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  if (own != null)
                    PlayerAvatar(player: own, size: DartsSpace.avatarXl)
                  else
                    const Icon(
                      Icons.account_circle_outlined,
                      size: DartsSpace.avatarXl,
                    ),
                  if (own != null)
                    Container(
                      padding: const EdgeInsets.all(DartsSpace.xs),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                      child: const Icon(Icons.edit_outlined, size: 16),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: DartsSpace.lg),
        Row(
          key: const Key('own-player'),
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                own?.name ?? l10n.accountOwnPlayerWaiting,
                key: const Key('own-player-shown'),
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall,
              ),
            ),
            if (own != null)
              IconButton(
                key: const Key('rename-own-player'),
                tooltip: l10n.commonRename,
                icon: const Icon(Icons.edit_outlined),
                onPressed: _busy ? null : _renameOwnPlayer,
              ),
          ],
        ),
        Text(
          widget.user.email ?? '',
          key: const Key('account-email-shown'),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: DartsSpace.sectionAbove),
        Row(
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  _syncLine(l10n),
                  key: const Key('sync-status'),
                  style: failed
                      ? theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                        )
                      : theme.textTheme.bodyMedium,
                ),
              ),
            ),
            if (failed)
              TextButton(
                key: const Key('sync-now'),
                onPressed: _busy ? null : _sync,
                child: Text(l10n.accountSyncRetry),
              )
            else
              IconButton(
                key: const Key('sync-now'),
                tooltip: l10n.accountSyncNow,
                icon: const Icon(Icons.sync),
                onPressed: _busy || syncing ? null : _sync,
              ),
          ],
        ),
        if (error != null) ...[
          const SizedBox(height: DartsSpace.fieldGap),
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              key: const Key('account-error'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        ],
        const Divider(height: DartsSpace.xxl),
        if (_account.friends != null)
          ListTile(
            key: const Key('friends-row'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.group_outlined),
            title: Text(l10n.friendsTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openFriends(context, _account),
          ),
        ListTile(
          key: const Key('sign-out'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.logout),
          title: Text(l10n.accountSignOut),
          subtitle: Text(l10n.accountSignOutNote),
          enabled: !_busy,
          onTap: _signOut,
        ),
        const Divider(height: DartsSpace.xxl),
        TextButton(
          key: const Key('delete-account'),
          onPressed: _busy ? null : _delete,
          style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
          child: Text(l10n.accountDelete),
        ),
      ],
    );
  }
}

/// Asks for a new password after a reset link was opened; null if the
/// person gave up.
Future<void> showNewPasswordDialog(
  BuildContext context,
  AccountController account,
) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _NewPasswordDialog(account: account),
);

class _NewPasswordDialog extends StatefulWidget {
  const _NewPasswordDialog({required this.account});

  final AccountController account;

  @override
  State<_NewPasswordDialog> createState() => _NewPasswordDialogState();
}

class _NewPasswordDialogState extends State<_NewPasswordDialog> {
  final _password = TextEditingController();
  final _form = GlobalKey<FormState>();
  var _busy = false;
  AccountProblem? _problem;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await widget.account.setPassword(_password.text);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) setState(() => _problem = problemOf(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final error = _problem == null ? null : accountProblemText(l10n, _problem!);
    return AlertDialog(
      title: Text(l10n.accountNewPasswordTitle),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              key: const Key('new-password'),
              controller: _password,
              autofocus: true,
              obscureText: true,
              autofillHints: const [AutofillHints.newPassword],
              decoration: InputDecoration(
                labelText: l10n.accountPasswordLabel,
                helperText: l10n.accountPasswordHelper,
                helperMaxLines: 3,
                errorMaxLines: 3,
              ),
              readOnly: _busy,
              onFieldSubmitted: (_) => _save(),
              validator: (value) => isStrongPassword(value ?? '')
                  ? null
                  : l10n.accountPasswordWeak,
            ),
            if (error != null) ...[
              const SizedBox(height: DartsSpace.md),
              Text(
                error,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.accountNewPasswordLater),
        ),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(l10n.accountNewPasswordSave),
        ),
      ],
    );
  }
}

/// Renames the account's own player, the problem told under the field.
class _OwnNameDialog extends StatefulWidget {
  const _OwnNameDialog({required this.account});

  final AccountController account;

  @override
  State<_OwnNameDialog> createState() => _OwnNameDialogState();
}

class _OwnNameDialogState extends State<_OwnNameDialog> {
  late final _name = TextEditingController(
    text: widget.account.ownPlayer?.name,
  );
  PlayerNameProblem? _problem;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final problem = await widget.account.renameOwnPlayer(_name.text);
    if (!mounted) return;
    if (problem == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _problem = problem);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.accountOwnNameTitle),
    content: TextField(
      key: const Key('own-player-name'),
      controller: _name,
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(
        errorText: switch (_problem) {
          null => null,
          PlayerNameProblem.empty => context.l10n.accountOwnNameEmpty,
        },
      ),
      onSubmitted: (_) => _save(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.commonCancel),
      ),
      FilledButton(onPressed: _save, child: Text(context.l10n.commonRename)),
    ],
  );
}
