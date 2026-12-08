/// A friend code as shown: `DART-XXXX-XXXX` for the server's 8 characters.
String formatFriendCode(String code) =>
    'DART-${code.substring(0, 4)}-${code.substring(4)}';

/// The web app, which handles a friend code like the app does (ADR 0012).
const _webApp = 'https://thomsgodart.github.io/darts/';

/// The link that opens the web app with [code] ready to be added.
String friendLink(String code) => '$_webApp?friend=$code';

/// The code a page address carries (`?friend=`, or `?ami=`), upper-cased
/// as the person would read it; null when it carries none.
String? friendCodeFromUri(Uri page) {
  final raw =
      page.queryParameters['friend'] ?? page.queryParameters['ami'] ?? '';
  final code = raw.trim().toUpperCase();
  return code.isEmpty ? null : code;
}
