import 'package:flutter/material.dart';

import 'scroll_scope.dart';

class Marquee extends StatefulWidget {
  const Marquee({
    super.key,
    required this.height,
    required this.itemCount,
    required this.itemBuilder,
    this.scrollFactor = 0.5,
    this.reverse = false,
  });

  final double height;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double scrollFactor;
  final bool reverse;

  @override
  State<Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<Marquee> {
  static const double _origin = 100000;

  final ScrollController _scroll = ScrollController(initialScrollOffset: _origin);
  ScrollController? _page;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = ScrollScope.maybeOf(context);
    if (next != _page) {
      _page?.removeListener(_sync);
      _page = next;
      _page?.addListener(_sync);
      _sync();
    }
  }

  void _sync() {
    if (!mounted || !_scroll.hasClients) return;
    final page = _page;
    final offset = (page != null && page.hasClients) ? page.offset : 0.0;
    _scroll.jumpTo(_origin + offset * widget.scrollFactor);
  }

  @override
  void dispose() {
    _page?.removeListener(_sync);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: ExcludeSemantics(
        child: ListView.builder(
          controller: _scroll,
          reverse: widget.reverse,
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) => widget.itemBuilder(context, index % widget.itemCount),
        ),
      ),
    );
  }
}
