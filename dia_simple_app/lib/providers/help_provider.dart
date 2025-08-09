import 'package:flutter/material.dart';

class HelpProvider with ChangeNotifier {
  bool _isHelpModeEnabled = false;

  bool get isHelpModeEnabled => _isHelpModeEnabled;

  void toggleHelpMode() {
    _isHelpModeEnabled = !_isHelpModeEnabled;
    notifyListeners();
  }
}
