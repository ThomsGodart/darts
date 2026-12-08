import 'package:darts_points_counter/friends/friend_code.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a code is shown as DART-XXXX-XXXX', () {
    expect(formatFriendCode('7K3QM2XA'), 'DART-7K3Q-M2XA');
  });

  test('the link opens the web app with the code', () {
    expect(
      friendLink('7K3QM2XA'),
      'https://thomsgodart.github.io/darts/?friend=7K3QM2XA',
    );
  });

  test('the code is read from ?friend=, or the older ?ami=', () {
    Uri page(String query) =>
        Uri.parse('https://thomsgodart.github.io/darts/?$query');
    expect(friendCodeFromUri(page('friend=7K3QM2XA')), '7K3QM2XA');
    expect(friendCodeFromUri(page('ami=7K3QM2XA')), '7K3QM2XA');
    expect(friendCodeFromUri(page('friend=dart-7k3q-m2xa')), 'DART-7K3Q-M2XA');
    expect(friendCodeFromUri(page('other=1')), isNull);
    expect(friendCodeFromUri(page('friend=')), isNull);
    expect(friendCodeFromUri(Uri.parse('https://x.test/')), isNull);
  });
}
