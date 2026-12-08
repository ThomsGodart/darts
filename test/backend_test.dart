import 'package:darts_points_counter/backend.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('back from Google on the web, startup waits for the sign-in to '
      'finish; otherwise it gives accounts 3 seconds', () {
    final back = Uri.parse('https://example.com/darts/?code=abc');
    final plain = Uri.parse('https://example.com/darts/');
    expect(
      accountsStartTimeout(web: true, page: back),
      const Duration(seconds: 30),
    );
    expect(
      accountsStartTimeout(web: true, page: plain),
      const Duration(seconds: 3),
    );
    expect(
      accountsStartTimeout(web: false, page: back),
      const Duration(seconds: 3),
    );
  });
}
