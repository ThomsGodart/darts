import 'package:flutter/material.dart';

/// The avatar colours and icons by id (docs/adr/0013, DESIGN.md "avatars").
/// A player stores ids, never colour values, so the palette can be retuned.
/// The same colours in the light and the dark theme: white on each is at
/// least 3:1 (test/theme/avatar_palette_test.dart).

/// Colour ids, in the order the picker shows them.
const avatarColorIds = [
  'red',
  'pink',
  'purple',
  'indigo',
  'blue',
  'teal',
  'green',
  'orange',
  'brown',
  'slate',
];

/// Icon ids, in the order the picker shows them.
const avatarIconIds = [
  'dart',
  'target',
  'bullseye',
  'crosshair',
  'trophy',
  'medal',
  'flame',
  'bolt',
  'star',
  'diamond',
  'beer',
  'rocket',
];

const _colors = <String, Color>{
  'red': Color(0xFFC62828),
  'pink': Color(0xFFAD1457),
  'purple': Color(0xFF6A1B9A),
  'indigo': Color(0xFF283593),
  'blue': Color(0xFF1565C0),
  'teal': Color(0xFF00695C),
  'green': Color(0xFF2E7D32),
  'orange': Color(0xFFE65100),
  'brown': Color(0xFF4E342E),
  'slate': Color(0xFF455A64),
};

const _icons = <String, IconData>{
  'target': Icons.track_changes,
  'bullseye': Icons.adjust,
  'crosshair': Icons.gps_fixed,
  'trophy': Icons.emoji_events,
  'medal': Icons.military_tech,
  'flame': Icons.local_fire_department,
  'bolt': Icons.bolt,
  'star': Icons.star,
  'diamond': Icons.diamond,
  'beer': Icons.sports_bar,
  'rocket': Icons.rocket_launch,
};

/// The colour of [id]; the first one for an id this version does not know.
Color avatarColorOf(String id) => _colors[id] ?? _colors[avatarColorIds.first]!;

/// An icon id and a colour id.
typedef AvatarLook = ({String icon, String color});

/// A small deterministic hash of [text]'s code units. Not `String.hashCode`,
/// which may differ across platforms and runs; stays under 2^31 so it is
/// exact on every platform.
int _hash(String text, int multiplier, int seed) {
  var h = seed;
  for (final unit in text.codeUnits) {
    h = (h * multiplier + unit) & 0x7FFFFFFF;
  }
  return h;
}

/// The avatar a player has until they choose one, drawn from their [id]:
/// the same on every device and after a rename.
AvatarLook defaultAvatarOf(String id) => (
  icon: avatarIconIds[_hash(id, 37, 17) % avatarIconIds.length],
  color: avatarColorIds[_hash(id, 31, 7) % avatarColorIds.length],
);

/// What to draw for player [id] storing [icon] and [color] (null: not
/// chosen). An id this version does not know is drawn as the default, each
/// half on its own.
AvatarLook resolveAvatar(String id, {String? icon, String? color}) {
  final fallback = defaultAvatarOf(id);
  return (
    icon: avatarIconIds.contains(icon) ? icon! : fallback.icon,
    color: avatarColorIds.contains(color) ? color! : fallback.color,
  );
}

/// The glyph of icon [id], [size] square, drawn in [color].
Widget avatarGlyph(String id, double size, Color color) => switch (id) {
  'dart' => CustomPaint(size: Size.square(size), painter: _DartPainter(color)),
  _ => Icon(_icons[id] ?? Icons.star, size: size, color: color),
};

/// The dart: a shaft from the lower left to the point at the upper right,
/// with its flight at the tail. Painted: Material has no dart.
class _DartPainter extends CustomPainter {
  const _DartPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    List<Offset> poly(List<(double, double)> points) => [
      for (final (x, y) in points) Offset(x * s, y * s),
    ];
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s * 0.09;
    canvas.drawLine(
      Offset(0.2 * s, 0.8 * s),
      Offset(0.78 * s, 0.22 * s),
      paint,
    );
    // The point, then the flight: two vanes either side of the tail.
    for (final shape in [
      [(0.95, 0.05), (0.66, 0.2), (0.8, 0.34)],
      [(0.1, 0.9), (0.1, 0.55), (0.4, 0.6)],
      [(0.1, 0.9), (0.45, 0.9), (0.4, 0.6)],
    ]) {
      canvas.drawPath(Path()..addPolygon(poly(shape), true), paint);
    }
  }

  @override
  bool shouldRepaint(_DartPainter old) => old.color != color;
}

/// The glyph colour on an avatar's fill (white: at least 3:1 on each).
const avatarOnColor = Colors.white;

/// The QR code's background: always light, so that scanners read it in the
/// dark theme too.
const qrBackground = Colors.white;
