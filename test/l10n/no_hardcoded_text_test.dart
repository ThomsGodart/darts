import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A user-visible string literal found in a source file.
class HardcodedText {
  const HardcodedText(this.line, this.where, this.literal);

  final int line;
  final String where;
  final String literal;

  @override
  String toString() => 'line $line: $where $literal';
}

/// Literals allowed in `lib/`, each with the reason it needs no translation.
/// Keep this tiny: a word that is French or English belongs in the ARB files.
const allowedLiterals = <String, String>{
  'C': 'calculator clear key, the same symbol in every language',
  r'S$number': 'dart notation: S(ingle), D(ouble), T(reble), used as is',
  r'D$number': 'dart notation: S(ingle), D(ouble), T(reble), used as is',
  r'T$number': 'dart notation: S(ingle), D(ouble), T(reble), used as is',
};

final _named = [
  'label',
  'title',
  'tooltip',
  'hintText',
  'labelText',
  'helperText',
  'semanticLabel',
  'message',
].join('|');

final _literal = r'''(?:'((?:\\.|[^'\\])*)'|"((?:\\.|[^"\\])*)")''';

/// `Text('…')`, or a named argument given a string literal.
final _usage = RegExp(
  '(?:\\bText\\(\\s*(?:const\\s+)?|\\b(?:$_named):\\s*(?:const\\s+)?)$_literal',
);

final _letter = RegExp(r'\p{L}', unicode: true);

/// [source] with its comments blanked out (newlines kept), skipping the
/// `//` and `/*` found inside string literals.
String stripComments(String source) {
  final out = StringBuffer();
  var i = 0;
  while (i < source.length) {
    final c = source[i];
    final next = i + 1 < source.length ? source[i + 1] : '';
    if (c == '/' && next == '/') {
      while (i < source.length && source[i] != '\n') {
        i++;
      }
    } else if (c == '/' && next == '*') {
      i += 2;
      while (i < source.length &&
          !(source[i] == '*' &&
              i + 1 < source.length &&
              source[i + 1] == '/')) {
        if (source[i] == '\n') out.write('\n');
        i++;
      }
      i += 2;
    } else if (c == "'" || c == '"') {
      final start = i++;
      while (i < source.length && source[i] != c && source[i] != '\n') {
        if (source[i] == r'\') i++;
        i++;
      }
      i++;
      out.write(source.substring(start, i.clamp(0, source.length)));
    } else {
      out.write(c);
      i++;
    }
  }
  return out.toString();
}

/// The user-visible literals of [source] that hold letters and are not
/// in [allowed]. Interpolations (`$x`, `${...}`) do not count as letters.
List<HardcodedText> findHardcodedText(
  String source, {
  Iterable<String> allowed = const [],
}) {
  final code = stripComments(source);
  final found = <HardcodedText>[];
  for (final match in _usage.allMatches(code)) {
    final literal = match.group(1) ?? match.group(2)!;
    final visible = literal
        .replaceAll(RegExp(r'\$\{[^}]*\}|\$\w+'), '')
        .replaceAll(RegExp(r'\\.'), '');
    if (!_letter.hasMatch(visible) || allowed.contains(literal)) continue;
    final line = '\n'.allMatches(code.substring(0, match.start)).length + 1;
    final text = match.group(0)!;
    found.add(
      HardcodedText(line, text.startsWith('Text') ? 'Text' : 'argument', text),
    );
  }
  return found;
}

void main() {
  group('findHardcodedText', () {
    test('catches a planted Text literal', () {
      final found = findHardcodedText("Widget w() => Text('Bonjour');");
      expect(found, hasLength(1));
      expect(found.single.literal, contains('Bonjour'));
    });

    test('catches double quotes, const and a line break', () {
      expect(findHardcodedText('const Text("Hello")'), hasLength(1));
      expect(findHardcodedText("Text(\n  'Bonjour',\n)"), hasLength(1));
    });

    test('catches each named argument', () {
      for (final name in [
        'label',
        'title',
        'tooltip',
        'hintText',
        'labelText',
        'helperText',
        'semanticLabel',
        'message',
      ]) {
        expect(
          findHardcodedText("X($name: 'Valider')"),
          hasLength(1),
          reason: name,
        );
      }
    });

    test('reports the line of the literal', () {
      expect(findHardcodedText("a\nb\nText('Salut')").single.line, 3);
    });

    test('ignores strings without letters and interpolation only', () {
      expect(findHardcodedText(r"Text('$count')"), isEmpty);
      expect(findHardcodedText(r"Text('${a + b}')"), isEmpty);
      expect(findHardcodedText(r"Text('$a / $b')"), isEmpty);
      expect(findHardcodedText("Text(' · ')"), isEmpty);
      expect(findHardcodedText("Text('12')"), isEmpty);
    });

    test('catches letters next to an interpolation', () {
      expect(findHardcodedText(r"Text('$count joueurs')"), hasLength(1));
    });

    test('ignores comments and text taken from the l10n', () {
      expect(findHardcodedText("// Text('Bonjour')"), isEmpty);
      expect(findHardcodedText("/* Text('Bonjour') */"), isEmpty);
      expect(findHardcodedText("/// label: 'Bonjour'"), isEmpty);
      expect(findHardcodedText('Text(context.l10n.hello)'), isEmpty);
      expect(findHardcodedText("Key('title')"), isEmpty);
    });

    test('a // inside a string does not hide what follows', () {
      expect(
        findHardcodedText("final u = 'http://x'; Text('Bonjour');"),
        hasLength(1),
      );
    });

    test('lets an allowed literal through', () {
      expect(findHardcodedText("PadKey(label: 'C')", allowed: ['C']), isEmpty);
      expect(findHardcodedText("PadKey(label: 'C')"), hasLength(1));
    });
  });

  test('every allowed literal has a reason', () {
    for (final entry in allowedLiterals.entries) {
      expect(entry.value.trim(), isNotEmpty, reason: entry.key);
    }
  });

  test('lib/ holds no user-visible text outside lib/l10n', () {
    final violations = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      final path = file.path.replaceAll(r'\', '/');
      if (file is! File ||
          !path.endsWith('.dart') ||
          path.startsWith('lib/l10n/') ||
          path.endsWith('.g.dart') ||
          path.endsWith('.freezed.dart')) {
        continue;
      }
      for (final hit in findHardcodedText(
        file.readAsStringSync(),
        allowed: allowedLiterals.keys,
      )) {
        violations.add('$path $hit');
      }
    }
    expect(
      violations,
      isEmpty,
      reason: 'Move these texts to lib/l10n/app_fr.arb and app_en.arb.',
    );
  });
}
