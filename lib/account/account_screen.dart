import 'package:flutter/material.dart';

import '../session/session.dart';
import '../theme/darts_space.dart';
import 'account.dart';
import 'account_controller.dart';

/// What to tell the person about [problem]; null when nothing should be
/// said (they closed the Google window themselves).
String? accountProblemText(AccountProblem problem) => switch (problem) {
  AccountProblem.wrongCredentials => 'Email ou mot de passe incorrect.',
  AccountProblem.emailNotConfirmed =>
    'Confirmez d’abord votre adresse : ouvrez le lien reçu par email.',
  AccountProblem.emailTaken =>
    'Un compte existe déjà pour cette adresse. Connectez-vous.',
  AccountProblem.weakPassword =>
    'Mot de passe trop faible : au moins 8 caractères.',
  AccountProblem.invalidEmail => 'Adresse email invalide.',
  AccountProblem.tooManyEmails =>
    'Trop de tentatives. Réessayez dans quelques minutes.',
  AccountProblem.network => 'Connexion impossible. Vérifiez le réseau.',
  AccountProblem.serverNotReady =>
    'Le serveur des comptes n’est pas encore installé. Réessayez plus tard.',
  AccountProblem.cancelled => null,
  AccountProblem.unknown => 'Une erreur est survenue. Réessayez.',
};

String? _problemOf(Object error) => error is AccountException
    ? accountProblemText(error.problem)
    : accountProblemText(AccountProblem.unknown);

/// Signing in to an account, and what it does once signed in.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, required this.account});

  final AccountController account;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Compte')),
    body: ListenableBuilder(
      listenable: account,
      builder: (context, _) => account.user == null
          ? SignInPanel(account: account)
          : _SignedIn(account: account, user: account.user!),
    ),
  );
}

enum _Mode { signIn, signUp }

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
  String? _error;
  String? _notice;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() request) async {
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await request();
    } catch (error) {
      if (mounted) setState(() => _error = _problemOf(error));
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
      final outcome = await widget.account.signUp(email, password);
      if (outcome == SignUpOutcome.confirmEmail && mounted) {
        setState(() {
          _mode = _Mode.signIn;
          _notice =
              'Un email de confirmation a été envoyé à $email. Ouvrez le '
              'lien, puis connectez-vous ici.';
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
        setState(
          () => _notice =
              'Si un compte existe pour $email, un lien pour choisir un '
              'nouveau mot de passe vient de lui être envoyé.',
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final signingUp = _mode == _Mode.signUp;
    return ListView(
      padding: const EdgeInsets.all(DartsSpace.lg),
      children: [
        if (widget.header.isNotEmpty)
          ...widget.header
        else
          Text(
            'Avec un compte, votre historique et vos statistiques vous '
            'suivent sur tous vos appareils. Sans compte, tout reste sur cet '
            'appareil.',
            style: theme.textTheme.bodyLarge,
          ),
        const SizedBox(height: DartsSpace.xl),
        SegmentedButton<_Mode>(
          segments: const [
            ButtonSegment(value: _Mode.signIn, label: Text('Se connecter')),
            ButtonSegment(value: _Mode.signUp, label: Text('Créer un compte')),
          ],
          selected: {_mode},
          showSelectedIcon: false,
          onSelectionChanged: _busy
              ? null
              : (selected) => setState(() {
                  _mode = selected.single;
                  _error = null;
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
                  enabled: !_busy,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
                        ? null
                        : 'Saisissez une adresse email.';
                  },
                ),
                const SizedBox(height: DartsSpace.md),
                TextFormField(
                  key: const Key('account-password'),
                  controller: _password,
                  enabled: !_busy,
                  obscureText: _hidePassword,
                  autofillHints: [
                    signingUp
                        ? AutofillHints.newPassword
                        : AutofillHints.password,
                  ],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: 'Mot de passe',
                    helperText: signingUp ? 'Au moins 8 caractères' : null,
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: _hidePassword
                          ? 'Afficher le mot de passe'
                          : 'Masquer le mot de passe',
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
                    if (password.isEmpty) return 'Saisissez un mot de passe.';
                    if (signingUp && password.length < 8) {
                      return 'Au moins 8 caractères.';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        if (_error case final error?) ...[
          const SizedBox(height: DartsSpace.md),
          Text(
            error,
            key: const Key('account-error'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
        if (_notice case final notice?) ...[
          const SizedBox(height: DartsSpace.md),
          Text(notice, key: const Key('account-notice')),
        ],
        const SizedBox(height: DartsSpace.lg),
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
              : Text(signingUp ? 'Créer mon compte' : 'Se connecter'),
        ),
        if (!signingUp)
          Align(
            child: TextButton(
              onPressed: _busy ? null : _forgotPassword,
              child: const Text('Mot de passe oublié ?'),
            ),
          ),
        if (widget.account.offersGoogle) ...[
          const SizedBox(height: DartsSpace.md),
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: DartsSpace.md),
                child: Text('ou', style: theme.textTheme.bodyMedium),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: DartsSpace.md),
          OutlinedButton.icon(
            key: const Key('account-google'),
            onPressed: _busy
                ? null
                : () => _run(widget.account.signInWithGoogle),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(DartsSpace.tap),
            ),
            icon: const Icon(Icons.account_circle_outlined),
            label: const Text('Continuer avec Google'),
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
    title: const Text('Mot de passe oublié'),
    content: Form(
      key: _form,
      child: TextFormField(
        key: const Key('reset-email'),
        controller: _email,
        autofocus: true,
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
        decoration: const InputDecoration(
          labelText: 'Email',
          helperText: 'Vous recevrez un lien pour en choisir un nouveau.',
        ),
        onFieldSubmitted: (_) => _send(),
        validator: (value) => (value?.contains('@') ?? false)
            ? null
            : 'Saisissez une adresse email.',
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Annuler'),
      ),
      FilledButton(onPressed: _send, child: const Text('Envoyer le lien')),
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
  String? _error;

  AccountController get _account => widget.account;

  Future<void> _run(Future<void> Function() request) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await request();
    } catch (error) {
      if (mounted) setState(() => _error = _problemOf(error));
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

  Future<void> _signOut() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _account.signOut();
    } on UnsyncedChanges {
      if (!mounted) return;
      final losing = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Synchronisation impossible'),
          content: const Text(
            'Les dernières parties de cet appareil ne sont pas encore dans '
            'votre compte. En vous déconnectant maintenant, elles seront '
            'perdues.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Rester connecté'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Se déconnecter quand même'),
            ),
          ],
        ),
      );
      if (losing ?? false) {
        await _run(() => _account.signOut(losingChanges: true));
      }
    } catch (error) {
      if (mounted) setState(() => _error = _problemOf(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final colors = Theme.of(context).colorScheme;
        return AlertDialog(
          title: const Text('Supprimer le compte ?'),
          content: const Text(
            'Votre compte, et l’historique et les statistiques qu’il garde, '
            'seront effacés définitivement de nos serveurs. Cet appareil '
            'garde sa copie.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              key: const Key('confirm-delete-account'),
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );
    if (confirmed ?? false) await _run(_account.deleteAccount);
  }

  String _syncLine() => switch (_account.status) {
    SyncStatus.syncing => 'Synchronisation…',
    SyncStatus.failed when _account.serverNotReady =>
      'Le serveur des comptes n’est pas encore installé : rien n’a pu être '
          'synchronisé. Vos parties restent sur cet appareil.',
    SyncStatus.failed =>
      'Dernière synchronisation échouée. Vos parties restent sur cet '
          'appareil et partiront à la prochaine.',
    SyncStatus.idle => switch (_account.lastSynced) {
      final at? =>
        'Synchronisé à ${at.hour.toString().padLeft(2, '0')}:'
            '${at.minute.toString().padLeft(2, '0')}',
      null => 'Historique et statistiques synchronisés avec votre compte.',
    },
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final syncing = _account.status == SyncStatus.syncing;
    return ListView(
      padding: const EdgeInsets.all(DartsSpace.lg),
      children: [
        Text('Connecté', style: theme.textTheme.titleLarge),
        const SizedBox(height: DartsSpace.xs),
        Text(
          widget.user.email ?? '',
          key: const Key('account-email-shown'),
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: DartsSpace.xl),
        Text('Votre joueur', style: theme.textTheme.titleLarge),
        const SizedBox(height: DartsSpace.xs),
        ListTile(
          key: const Key('own-player'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.person_outline),
          title: Text(
            _account.ownPlayer?.name ?? 'En attente de synchronisation…',
          ),
          subtitle: const Text(
            'Toujours dans la liste des joueurs, coché pour une nouvelle '
            'session.',
          ),
          trailing: _account.ownPlayer == null
              ? null
              : IconButton(
                  key: const Key('rename-own-player'),
                  tooltip: 'Renommer',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: _busy ? null : _renameOwnPlayer,
                ),
        ),
        const SizedBox(height: DartsSpace.xl),
        Text('Synchronisation', style: theme.textTheme.titleLarge),
        const SizedBox(height: DartsSpace.xs),
        Text(
          _syncLine(),
          key: const Key('sync-status'),
          style: _account.status == SyncStatus.failed
              ? theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                )
              : theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: DartsSpace.md),
        OutlinedButton.icon(
          key: const Key('sync-now'),
          onPressed: _busy || syncing ? null : _sync,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(DartsSpace.tap),
          ),
          icon: const Icon(Icons.sync),
          label: const Text('Synchroniser maintenant'),
        ),
        if (_error case final error?) ...[
          const SizedBox(height: DartsSpace.md),
          Text(
            error,
            key: const Key('account-error'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
        const SizedBox(height: DartsSpace.xl),
        FilledButton.tonal(
          key: const Key('sign-out'),
          onPressed: _busy ? null : _signOut,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(DartsSpace.tap),
          ),
          child: const Text('Se déconnecter'),
        ),
        const SizedBox(height: DartsSpace.xs),
        Text(
          'Les parties jouées connecté restent dans votre compte et quittent '
          'cet appareil. Celles jouées sans compte restent ici.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: DartsSpace.xxl),
        TextButton(
          key: const Key('delete-account'),
          onPressed: _busy ? null : _delete,
          style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
          child: const Text('Supprimer mon compte'),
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
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.account.setPassword(_password.text);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) setState(() => _error = _problemOf(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Nouveau mot de passe'),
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
              decoration: const InputDecoration(
                labelText: 'Mot de passe',
                helperText: 'Au moins 8 caractères',
              ),
              onFieldSubmitted: (_) => _save(),
              validator: (value) =>
                  (value?.length ?? 0) >= 8 ? null : 'Au moins 8 caractères.',
            ),
            if (_error case final error?) ...[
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
          child: const Text('Plus tard'),
        ),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: const Text('Enregistrer'),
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
  String? _error;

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
    setState(
      () => _error = switch (problem) {
        PlayerNameProblem.empty => 'Saisissez un nom.',
        PlayerNameProblem.taken => 'Un autre joueur porte déjà ce nom.',
      },
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Votre nom'),
    content: TextField(
      key: const Key('own-player-name'),
      controller: _name,
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(errorText: _error),
      onSubmitted: (_) => _save(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Annuler'),
      ),
      FilledButton(onPressed: _save, child: const Text('Renommer')),
    ],
  );
}
