import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/i18n.dart';
import '../core/layout.dart';
import '../core/theme.dart';
import '../widgets/app_image.dart';
import '../widgets/cursor.dart';
import '../widgets/reveal.dart';
import '../widgets/scroll_activity.dart';
import '../widgets/section_header.dart';

class TestimonialsSection extends StatefulWidget {
  const TestimonialsSection({super.key});

  @override
  State<TestimonialsSection> createState() => _TestimonialsSectionState();
}

class _TestimonialsSectionState extends State<TestimonialsSection> {
  int _index = 0;
  int _direction = 1;

  void _go(int delta) {
    final count = SiteContent.testimonials.length;
    setState(() {
      _direction = delta;
      _index = (_index + delta + count) % count;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final items = SiteContent.testimonials;
    final item = items[_index];
    final counter =
        '${(_index + 1).toString().padLeft(2, '0')} / ${items.length.toString().padLeft(2, '0')}';

    return SectionFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(index: SiteConfig.sectionIndex(6), title: s.testimonialsTitle),
          SizedBox(height: fluid(context, 40, 72)),
          Reveal(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topLeft,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 650),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final incoming = child.key == ValueKey(_index);
                  final begin = Offset(incoming ? 0.06 * _direction : -0.06 * _direction, 0);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(begin: begin, end: Offset.zero).animate(animation),
                      child: child,
                    ),
                  );
                },
                layoutBuilder:
                    (current, previous) => Stack(
                      alignment: Alignment.topLeft,
                      children: [...previous, if (current != null) current],
                    ),
                child: Semantics(
                  key: ValueKey(_index),
                  liveRegion: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.format_quote_rounded, size: 56, color: palette.accentText),
                      const SizedBox(height: 12),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1000),
                        child: Text(
                          item.quote,
                          style: AppType.display(
                            context,
                            fluid(context, 24, 60),
                            weight: FontWeight.w400,
                            height: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 36),
                      Row(
                        children: [
                          ClipOval(
                            child: SizedBox(width: 56, height: 56, child: AppImage(item.avatar)),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.name, style: AppType.display(context, 20)),
                              const SizedBox(height: 4),
                              Text(item.role, style: AppType.body(context, size: 14, height: 1.3)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 44),
          Row(
            children: [
              _ArrowButton(icon: Icons.arrow_back_rounded, label: s.previous, onTap: () => _go(-1)),
              const SizedBox(width: 12),
              _ArrowButton(icon: Icons.arrow_forward_rounded, label: s.next, onTap: () => _go(1)),
              const SizedBox(width: 24),
              Text(counter, style: AppType.label(context, color: palette.ink)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ArrowButton extends StatefulWidget {
  const _ArrowButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  State<_ArrowButton> createState() => _ArrowButtonState();
}

class _ArrowButtonState extends State<_ArrowButton> with HoverGate<_ArrowButton> {
  bool get _hover => hovered;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return CursorTarget(
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: setHover,
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: Semantics(
          button: true,
          label: widget.label,
          child: GestureDetector(
            onTap: widget.onTap,
            behavior: HitTestBehavior.opaque,
            child: ExcludeSemantics(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _hover ? palette.accent : Colors.transparent,
                  border: Border.all(
                    color:
                        _focus
                            ? palette.accentText
                            : (_hover ? palette.accent : palette.ink.withValues(alpha: 0.35)),
                    width: _focus ? 2 : 1,
                  ),
                ),
                child: Icon(widget.icon, color: _hover ? palette.onAccent : palette.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
