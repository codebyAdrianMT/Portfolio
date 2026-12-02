import 'dart:async';

import 'package:flutter/widgets.dart';

class PageScroll {
  PageScroll._();

  static final ValueNotifier<bool> active = ValueNotifier<bool>(false);
  static Timer? _timer;

  static void ping() {
    if (!active.value) active.value = true;
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 180), () => active.value = false);
  }

  static void whenIdle(VoidCallback callback) {
    if (!active.value) {
      callback();
      return;
    }
    late VoidCallback listener;
    listener = () {
      if (active.value) return;
      active.removeListener(listener);
      callback();
    };
    active.addListener(listener);
  }
}

mixin HoverGate<T extends StatefulWidget> on State<T> {
  bool _appliedHover = false;
  bool _requestedHover = false;

  bool get hovered => _appliedHover;

  void setHover(bool value) {
    _requestedHover = value;
    if (PageScroll.active.value) return;
    _commitHover();
  }

  void _commitHover() {
    if (!mounted || _appliedHover == _requestedHover) return;
    setState(() => _appliedHover = _requestedHover);
  }

  void _onScrollActivity() {
    if (!PageScroll.active.value) _commitHover();
  }

  @override
  void initState() {
    super.initState();
    PageScroll.active.addListener(_onScrollActivity);
  }

  @override
  void dispose() {
    PageScroll.active.removeListener(_onScrollActivity);
    super.dispose();
  }
}
