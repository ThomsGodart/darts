import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../session/session.dart';
import '../theme/avatar_palette.dart';
import '../theme/darts_space.dart';
import 'avatar_book.dart';
import 'player_avatar.dart';

/// The ids the picker returns.
typedef AvatarChoice = ({String icon, String color});

/// Asks which avatar [player] wants; null if they gave up. Full screen under
/// 600 wide.
Future<AvatarChoice?> showAvatarPicker(BuildContext context, Player player) {
  final look = avatarLookOf(context, player);
  return showDialog<AvatarChoice>(
    context: context,
    builder: (context) => MediaQuery.sizeOf(context).width < 600
        ? Dialog.fullscreen(child: _AvatarPicker(initial: look))
        : Dialog(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: _AvatarPicker(initial: look),
            ),
          ),
  );
}

String _iconName(AppLocalizations l10n, String id) => switch (id) {
  'dart' => l10n.avatarIconDart,
  'target' => l10n.avatarIconTarget,
  'bullseye' => l10n.avatarIconBullseye,
  'crosshair' => l10n.avatarIconCrosshair,
  'trophy' => l10n.avatarIconTrophy,
  'medal' => l10n.avatarIconMedal,
  'flame' => l10n.avatarIconFlame,
  'bolt' => l10n.avatarIconBolt,
  'star' => l10n.avatarIconStar,
  'diamond' => l10n.avatarIconDiamond,
  'beer' => l10n.avatarIconBeer,
  _ => l10n.avatarIconRocket,
};

String _colorName(AppLocalizations l10n, String id) => switch (id) {
  'red' => l10n.avatarColorRed,
  'pink' => l10n.avatarColorPink,
  'purple' => l10n.avatarColorPurple,
  'indigo' => l10n.avatarColorIndigo,
  'blue' => l10n.avatarColorBlue,
  'teal' => l10n.avatarColorTeal,
  'green' => l10n.avatarColorGreen,
  'orange' => l10n.avatarColorOrange,
  'brown' => l10n.avatarColorBrown,
  _ => l10n.avatarColorSlate,
};

class _AvatarPicker extends StatefulWidget {
  const _AvatarPicker({required this.initial});

  final AvatarLook initial;

  @override
  State<_AvatarPicker> createState() => _AvatarPickerState();
}

class _AvatarPickerState extends State<_AvatarPicker> {
  late String _icon = widget.initial.icon;
  late String _color = widget.initial.color;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: l10n.avatarClose,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(l10n.avatarTitle),
        actions: [
          TextButton(
            key: const Key('avatar-ok'),
            onPressed: () =>
                Navigator.of(context).pop((icon: _icon, color: _color)),
            child: Text(l10n.avatarOk),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(DartsSpace.lg),
        children: [
          Center(
            child: AvatarBadge(
              key: const Key('avatar-preview'),
              icon: _icon,
              color: _color,
              size: DartsSpace.avatarXl,
            ),
          ),
          const SizedBox(height: DartsSpace.lg),
          Text(l10n.avatarIconHeading, style: textTheme.titleMedium),
          const SizedBox(height: DartsSpace.sm),
          Wrap(
            spacing: DartsSpace.sm,
            runSpacing: DartsSpace.sm,
            children: [
              for (final id in avatarIconIds)
                _Choice(
                  key: Key('avatar-icon-$id'),
                  label: _iconName(l10n, id),
                  selected: id == _icon,
                  onTap: () => setState(() => _icon = id),
                  child: avatarGlyph(
                    id,
                    24,
                    Theme.of(context).colorScheme.onSurface,
                  ),
                ),
            ],
          ),
          const SizedBox(height: DartsSpace.lg),
          Text(l10n.avatarColorHeading, style: textTheme.titleMedium),
          const SizedBox(height: DartsSpace.sm),
          Wrap(
            spacing: DartsSpace.sm,
            runSpacing: DartsSpace.sm,
            children: [
              for (final id in avatarColorIds)
                _Choice(
                  key: Key('avatar-color-$id'),
                  label: _colorName(l10n, id),
                  selected: id == _color,
                  onTap: () => setState(() => _color = id),
                  fill: avatarColorOf(id),
                  child: id == _color
                      ? const Icon(
                          Icons.check,
                          color: avatarOnColor,
                          size: DartsSpace.avatarSm,
                        )
                      : null,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One option of the picker: a 48 tap target around a 40 disc. The chosen one
/// has a ring (and, for a colour, a check): not its colour alone.
class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.fill,
    this.child,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? fill;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        radius: DartsSpace.tap / 2,
        child: SizedBox(
          width: DartsSpace.tap,
          height: DartsSpace.tap,
          child: Center(
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: fill ?? scheme.surfaceContainerHighest,
                border: Border.all(
                  color: selected ? scheme.primary : Colors.transparent,
                  width: 3,
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
