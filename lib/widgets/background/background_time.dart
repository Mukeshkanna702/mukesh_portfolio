import 'package:flutter/foundation.dart';

class BackgroundTime extends ChangeNotifier {
  double _t = 0.0;
  double get t => _t;

  void update(Duration elapsed) {
    _t = elapsed.inMicroseconds / 1e6;
    notifyListeners();
  }
}
