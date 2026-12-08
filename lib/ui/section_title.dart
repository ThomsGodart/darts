import 'package:flutter/material.dart';

import '../theme/darts_space.dart';

/// The heading of a section of a screen: clear space above it (none for the
/// [first] one, the page padding is there) and a smaller one below.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.first = false});

  final String text;
  final bool first;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(
      top: first ? 0 : DartsSpace.sectionAbove,
      bottom: DartsSpace.sectionBelow,
    ),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    ),
  );
}
