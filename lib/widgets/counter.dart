import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'reveal.dart';

class Counter extends StatefulWidget {
  const Counter({
    super.key,
    required this.value,
    required this.style,
    this.suffix = '',
    this.duration = const Duration(milliseconds: 2000),
  });

  final int value;
  final String suffix;
  final TextStyle style;
  final Duration duration;

  @override
  State<Counter> createState() => _CounterState();
}

class _CounterState extends State<Counter> with RevealTrigger<Counter> {
  bool _run = false;

  @override
  void onReveal() => setState(() => _run = true);

  @override
  void onReset() => setState(() => _run = false);

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return VisibilityDetector(
      key: detectorKey,
      onVisibilityChanged: (info) {
        handleVisibility(info.visibleFraction, 0.3);
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: (_run || reduce) ? widget.value.toDouble() : 0),
        duration: reduce ? Duration.zero : widget.duration,
        curve: Curves.easeOutExpo,
        builder:
            (context, value, _) => Text(
              '${value.round()}${widget.suffix}',
              style: widget.style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            ),
      ),
    );
  }
}
