import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../core/app_controller.dart';

mixin RevealTrigger<T extends StatefulWidget> on State<T> {
  final Key detectorKey = UniqueKey();
  ValueNotifier<bool>? _gate;
  bool _seen = false;
  bool _gateOpen = false;
  bool _fired = false;
  int _epoch = 0;

  void onReveal();

  void onReset();

  void handleVisibility(double fraction, double threshold) {
    if (fraction > threshold) {
      markVisible();
    } else if (fraction == 0) {
      markHidden();
    }
  }

  void scheduleReveal(Duration delay, VoidCallback run) {
    if (delay == Duration.zero) {
      run();
      return;
    }
    final epoch = _epoch;
    Future.delayed(delay, () {
      if (mounted && epoch == _epoch) run();
    });
  }

  void markHidden() {
    _seen = false;
    if (!_fired) return;
    _fired = false;
    _epoch++;
    onReset();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_gate == null) {
      _gate = AppScope.read(context).introDone;
      _gateOpen = _gate!.value;
      _gate!.addListener(_gateChanged);
    }
  }

  void _gateChanged() {
    _gateOpen = _gate!.value;
    _tryFire();
  }

  void markVisible() {
    _seen = true;
    _tryFire();
  }

  void _tryFire() {
    if (_fired || !_seen || !_gateOpen || !mounted) return;
    _fired = true;
    onReveal();
  }

  @override
  void dispose() {
    _gate?.removeListener(_gateChanged);
    super.dispose();
  }
}

class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 0.14),
    this.duration = const Duration(milliseconds: 900),
    this.threshold = 0.1,
  });

  final Widget child;
  final Duration delay;
  final Offset offset;
  final Duration duration;
  final double threshold;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal>
    with SingleTickerProviderStateMixin, RevealTrigger<Reveal> {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void onReveal() => scheduleReveal(widget.delay, () => _controller.forward());

  @override
  void onReset() => _controller.value = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return VisibilityDetector(
      key: detectorKey,
      onVisibilityChanged: (info) {
        handleVisibility(info.visibleFraction, widget.threshold);
      },
      child: FadeTransition(
        opacity: _curve,
        child: SlideTransition(
          position: Tween<Offset>(begin: widget.offset, end: Offset.zero).animate(_curve),
          child: widget.child,
        ),
      ),
    );
  }
}

class WordReveal extends StatefulWidget {
  const WordReveal(
    this.text, {
    super.key,
    required this.style,
    this.delay = Duration.zero,
    this.alignment = WrapAlignment.start,
    this.stagger = const Duration(milliseconds: 70),
    this.threshold = 0.2,
  });

  final String text;
  final TextStyle style;
  final Duration delay;
  final WrapAlignment alignment;
  final Duration stagger;
  final double threshold;

  @override
  State<WordReveal> createState() => _WordRevealState();
}

class _WordRevealState extends State<WordReveal>
    with SingleTickerProviderStateMixin, RevealTrigger<WordReveal> {
  static const _wordDuration = Duration(milliseconds: 800);

  late List<String> _words = _split(widget.text);
  late final AnimationController _controller = AnimationController(vsync: this, duration: _total);

  static List<String> _split(String text) {
    return text.split(' ').where((w) => w.isNotEmpty).toList();
  }

  Duration get _total => _wordDuration + widget.stagger * (_words.length - 1);

  @override
  void didUpdateWidget(WordReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _words = _split(widget.text);
      _controller.duration = _total;
    }
  }

  @override
  void onReveal() => scheduleReveal(widget.delay, () => _controller.forward());

  @override
  void onReset() => _controller.value = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.style.fontSize ?? 16;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final totalMs = _total.inMilliseconds;
    final words = <Widget>[];
    for (var i = 0; i < _words.length; i++) {
      final start = (widget.stagger.inMilliseconds * i) / totalMs;
      final end = start + _wordDuration.inMilliseconds / totalMs;
      final animation = CurvedAnimation(
        parent: _controller,
        curve: Interval(start.clamp(0.0, 1.0), end.clamp(0.0, 1.0), curve: Curves.easeOutCubic),
      );
      final text = Padding(
        padding: EdgeInsets.only(bottom: size * 0.14),
        child: Text(_words[i], style: widget.style),
      );
      words.add(
        reduce
            ? text
            : ClipRect(
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1.05),
                  end: Offset.zero,
                ).animate(animation),
                child: text,
              ),
            ),
      );
    }
    final wrap = Wrap(alignment: widget.alignment, spacing: size * 0.24, children: words);
    return Semantics(
      label: widget.text,
      child: ExcludeSemantics(
        child:
            reduce
                ? wrap
                : VisibilityDetector(
                  key: detectorKey,
                  onVisibilityChanged: (info) {
                    handleVisibility(info.visibleFraction, widget.threshold);
                  },
                  child: wrap,
                ),
      ),
    );
  }
}

class _FractionClipper extends CustomClipper<Rect> {
  _FractionClipper(this.animation) : super(reclip: animation);

  final Animation<double> animation;

  @override
  Rect getClip(Size size) {
    final value = animation.value;
    return Rect.fromLTRB(0, size.height * (1 - value), size.width, size.height);
  }

  @override
  bool shouldReclip(_FractionClipper oldClipper) => oldClipper.animation != animation;
}

class MaskReveal extends StatefulWidget {
  const MaskReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 1200),
    this.threshold = 0.1,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double threshold;

  @override
  State<MaskReveal> createState() => _MaskRevealState();
}

class _MaskRevealState extends State<MaskReveal>
    with SingleTickerProviderStateMixin, RevealTrigger<MaskReveal> {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOutCubic,
  );

  @override
  void onReveal() => scheduleReveal(widget.delay, () => _controller.forward());

  @override
  void onReset() => _controller.value = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return VisibilityDetector(
      key: detectorKey,
      onVisibilityChanged: (info) {
        handleVisibility(info.visibleFraction, widget.threshold);
      },
      child: ClipRect(
        clipper: _FractionClipper(_curve),
        child: AnimatedBuilder(
          animation: _curve,
          builder:
              (context, child) => Transform.scale(scale: 1.18 - 0.18 * _curve.value, child: child),
          child: widget.child,
        ),
      ),
    );
  }
}

class LineReveal extends StatefulWidget {
  const LineReveal({
    super.key,
    required this.color,
    this.height = 1,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 1400),
  });

  final Color color;
  final double height;
  final Duration delay;
  final Duration duration;

  @override
  State<LineReveal> createState() => _LineRevealState();
}

class _LineRevealState extends State<LineReveal>
    with SingleTickerProviderStateMixin, RevealTrigger<LineReveal> {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOutCubic,
  );

  @override
  void onReveal() => scheduleReveal(widget.delay, () => _controller.forward());

  @override
  void onReset() => _controller.value = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final line = SizedBox(
      height: widget.height,
      width: double.infinity,
      child: ColoredBox(color: widget.color),
    );
    if (MediaQuery.disableAnimationsOf(context)) return line;
    return VisibilityDetector(
      key: detectorKey,
      onVisibilityChanged: (info) {
        handleVisibility(info.visibleFraction, 0);
      },
      child: SizedBox(
        height: widget.height,
        child: AnimatedBuilder(
          animation: _curve,
          builder:
              (context, _) => Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(widthFactor: _curve.value, child: line),
              ),
        ),
      ),
    );
  }
}
