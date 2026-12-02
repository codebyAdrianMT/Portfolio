import 'package:flutter/material.dart';

import 'scroll_scope.dart';

class ScrollFillText extends StatefulWidget {
  const ScrollFillText({
    super.key,
    required this.text,
    required this.style,
    required this.baseColor,
    required this.fillColor,
    this.highlightColor,
    this.highlightEvery = 0,
    this.alignment = WrapAlignment.start,
  });

  final String text;
  final TextStyle style;
  final Color baseColor;
  final Color fillColor;
  final Color? highlightColor;
  final int highlightEvery;
  final WrapAlignment alignment;

  @override
  State<ScrollFillText> createState() => _ScrollFillTextState();
}

class _ScrollFillTextState extends State<ScrollFillText> {
  final GlobalKey _key = GlobalKey();

  double _progress(double viewportHeight) {
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return 0;
    final top = box.localToGlobal(Offset.zero).dy;
    final start = viewportHeight * 0.88;
    final end = viewportHeight * 0.38;
    final span = (start - end) + box.size.height;
    return ((start - top) / span).clamp(0.0, 1.0).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.text.split(' ').where((w) => w.isNotEmpty).toList();
    final reduce = MediaQuery.disableAnimationsOf(context);
    final controller = ScrollScope.of(context);
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final size = widget.style.fontSize ?? 16;

    return Semantics(
      label: widget.text,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            final progress = reduce ? 1.0 : _progress(viewportHeight);
            final scaled = progress * words.length * 1.15;
            return Wrap(
              key: _key,
              alignment: widget.alignment,
              spacing: size * 0.26,
              children: [
                for (var i = 0; i < words.length; i++)
                  Text(
                    words[i],
                    style: widget.style.copyWith(
                      color: Color.lerp(
                        widget.baseColor,
                        (widget.highlightEvery > 0 && (i + 1) % widget.highlightEvery == 0)
                            ? (widget.highlightColor ?? widget.fillColor)
                            : widget.fillColor,
                        (scaled - i).clamp(0.0, 1.0).toDouble(),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
