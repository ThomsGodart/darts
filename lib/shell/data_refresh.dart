import 'package:flutter/foundation.dart';

/// Tells the three destinations of the shell that what they list may have
/// changed (a game was played, a session deleted, another tab was chosen),
/// so each reads it again while keeping its own scroll and filters.
class DataRefresh extends ChangeNotifier {
  void bump() => notifyListeners();
}
