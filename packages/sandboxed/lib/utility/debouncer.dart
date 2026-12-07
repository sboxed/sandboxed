import 'dart:async';

import 'package:flutter/foundation.dart';

class Debouncer {
  final Duration duration;
  Timer? _timer;

  Debouncer({required this.duration});

  void cancel() => _timer?.cancel();

  void debounce(VoidCallback callback) {
    cancel();
    _timer = Timer(duration, callback);
  }
}
