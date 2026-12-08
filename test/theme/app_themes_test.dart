import 'package:darts_points_counter/theme/app_themes.dart';
import 'package:darts_points_counter/theme/contrast.dart';
import 'package:darts_points_counter/theme/darts_space.dart';
import 'package:darts_points_counter/theme/darts_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the catalog exposes a theme with id "default"', () {
    expect(appThemes.keys, contains(defaultThemeId));
    expect(defaultThemeId, 'default');
  });

  test('every theme carries the app-specific darts tokens', () {
    for (final id in appThemes.keys) {
      final tokens = themeById(id).extension<DartsTokens>();
      expect(tokens, isNotNull, reason: 'theme "$id" has no DartsTokens');
      expect(tokens!.remainingFontSize, greaterThan(tokens.playerNameFontSize));
    }
  });

  test('an unknown id falls back to the default theme', () {
    expect(
      themeById('does-not-exist').extension<DartsTokens>(),
      themeById(defaultThemeId).extension<DartsTokens>(),
    );
  });

  test('tokens interpolate so theme transitions animate', () {
    final a = themeById(defaultThemeId).extension<DartsTokens>()!;
    final b = a.copyWith(remainingFontSize: a.remainingFontSize * 2);
    expect(a.lerp(b, 0.5).remainingFontSize, a.remainingFontSize * 1.5);
  });

  test('the dark theme is dark, the light theme is light', () {
    expect(themeById(defaultThemeId).brightness, Brightness.dark);
    expect(lightAppTheme.brightness, Brightness.light);
    expect(lightAppTheme.extension<DartsTokens>(), isNotNull);
  });

  for (final (name, theme) in [
    ('dark', themeById(defaultThemeId)),
    ('light', lightAppTheme),
  ]) {
    group('$name theme contrast', () {
      final tokens = theme.extension<DartsTokens>()!;
      final scheme = theme.colorScheme;

      test('semantic text-on-color pairs meet WCAG AA 4.5:1', () {
        for (final (text, fill) in [
          (tokens.onCheckout, tokens.checkout),
          (tokens.onBust, tokens.bust),
          (tokens.onActivePlayer, tokens.activePlayer),
          (scheme.onSurface, scheme.surface),
          (scheme.onPrimary, scheme.primary),
          (scheme.onError, scheme.error),
        ]) {
          expect(contrastRatio(text, fill), greaterThanOrEqualTo(4.5));
        }
      });

      test('live cricket marks stay readable on the board surface', () {
        final surface = scheme.surface;
        final activeColumn = Color.alphaBlend(
          tokens.cricketActiveColumn,
          surface,
        );
        for (final background in [surface, activeColumn]) {
          for (final mark in [tokens.cricketMark, tokens.cricketClosed]) {
            expect(contrastRatio(mark, background), greaterThanOrEqualTo(4.5));
          }
        }
      });

      test('a dead cricket row stays readable struck through', () {
        expect(
          contrastRatio(tokens.cricketDead, tokens.cricketDeadRow),
          greaterThanOrEqualTo(4.5),
        );
      });
    });
  }

  test('spacing scale exposes a 48 dp tap target', () {
    expect(DartsSpace.tap, 48);
    expect(DartsSpace.sm, lessThan(DartsSpace.md));
    expect(DartsSpace.md, lessThan(DartsSpace.lg));
  });
}
