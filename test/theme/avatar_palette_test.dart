import 'package:darts_points_counter/theme/avatar_palette.dart';
import 'package:darts_points_counter/theme/contrast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('there are 10 colours and 12 icons, each id once', () {
    expect(avatarColorIds, hasLength(10));
    expect(avatarColorIds.toSet(), hasLength(10));
    expect(avatarIconIds, hasLength(12));
    expect(avatarIconIds.toSet(), hasLength(12));
  });

  test('white on every colour is at least 3:1', () {
    for (final id in avatarColorIds) {
      expect(
        contrastRatio(Colors.white, avatarColorOf(id)),
        greaterThanOrEqualTo(3),
        reason: id,
      );
    }
  });

  test('the default is stable for an id', () {
    final first = defaultAvatarOf('p17');
    expect(defaultAvatarOf('p17'), first);
    expect(avatarColorIds, contains(first.color));
    expect(avatarIconIds, contains(first.icon));
    // Pinned: a changed hash would change every player's avatar.
    expect(defaultAvatarOf('p1'), (icon: 'beer', color: 'brown'));
    expect(first, (icon: 'medal', color: 'indigo'));
  });

  test('the default spreads 50 ids over at least 6 colours and 6 icons', () {
    final looks = [for (var i = 1; i <= 50; i++) defaultAvatarOf('p$i')];
    expect(looks.map((l) => l.color).toSet().length, greaterThanOrEqualTo(6));
    expect(looks.map((l) => l.icon).toSet().length, greaterThanOrEqualTo(6));
  });

  test('a null or unknown stored id falls back to the default', () {
    final fallback = defaultAvatarOf('p3');
    expect(resolveAvatar('p3'), fallback);
    expect(resolveAvatar('p3', icon: 'nope', color: 'nope'), fallback);
    final chosen = resolveAvatar('p3', icon: 'rocket', color: 'teal');
    expect(chosen.icon, 'rocket');
    expect(chosen.color, 'teal');
    // Each half falls back on its own.
    final half = resolveAvatar('p3', icon: 'rocket', color: 'nope');
    expect(half.icon, 'rocket');
    expect(half.color, fallback.color);
  });
}
