import 'package:flutter/material.dart';

import '../session/session.dart';
import '../theme/avatar_palette.dart';
import 'avatar_book.dart';

/// A player's avatar: a filled circle with a white icon. Sizes in use: 24
/// in lists, 32 in the top bar, 72 in the account header and the picker.
class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({super.key, required this.player, this.size = 32});

  final Player player;
  final double size;

  @override
  Widget build(BuildContext context) {
    final look = avatarLookOf(context, player);
    return Semantics(
      label: player.name,
      image: true,
      child: ExcludeSemantics(
        child: AvatarBadge(icon: look.icon, color: look.color, size: size),
      ),
    );
  }
}

/// The avatar of icon id [icon] on colour id [color], without a player.
class AvatarBadge extends StatelessWidget {
  const AvatarBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 32,
  });

  final String icon;
  final String color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: avatarColorOf(color),
    ),
    child: avatarGlyph(icon, size * 0.6, avatarOnColor),
  );
}
