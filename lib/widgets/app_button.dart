import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'cursor.dart';
import 'magnetic.dart';
import 'scroll_activity.dart';

enum AppButtonKind { filled, outline, inverse }

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = AppButtonKind.filled,
    this.icon = Icons.arrow_outward_rounded,
    this.small = false,
  });

  final String label;
  final VoidCallback onPressed;
  final AppButtonKind kind;
  final IconData? icon;
  final bool small;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> with HoverGate<AppButton> {
  bool get _hover => hovered;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final dark = palette.onAccent;

    late final Color base;
    late final Color baseText;
    late final Color sweep;
    late final Color hoverText;
    Color? border;

    switch (widget.kind) {
      case AppButtonKind.filled:
        base = palette.ink;
        baseText = palette.background;
        sweep = palette.accent;
        hoverText = dark;
      case AppButtonKind.outline:
        base = Colors.transparent;
        baseText = palette.ink;
        sweep = palette.ink;
        hoverText = palette.background;
        border = palette.ink.withValues(alpha: 0.35);
      case AppButtonKind.inverse:
        base = palette.onInverse;
        baseText = palette.inverse;
        sweep = palette.accent;
        hoverText = dark;
    }

    final textColor = _hover ? hoverText : baseText;
    final style = AppType.display(
      context,
      widget.small ? 14 : 16,
      color: textColor,
      weight: FontWeight.w500,
    ).copyWith(letterSpacing: 0.1);

    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: widget.small ? 44 : 56),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: widget.small ? 20 : 30, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 280),
              style: style,
              child: Text(widget.label),
            ),
            if (widget.icon != null) ...[
              const SizedBox(width: 10),
              AnimatedSlide(
                offset: _hover ? const Offset(0.12, -0.12) : Offset.zero,
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: textColor),
                  duration: const Duration(milliseconds: 280),
                  builder: (context, color, _) => Icon(widget.icon, size: 18, color: color),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return Magnetic(
      child: CursorTarget(
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          onShowHoverHighlight: setHover,
          onShowFocusHighlight: (value) => setState(() => _focus = value),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                widget.onPressed();
                return null;
              },
            ),
          },
          child: Semantics(
            button: true,
            label: widget.label,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onPressed,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color:
                        _focus
                            ? (widget.kind == AppButtonKind.inverse
                                ? palette.accentOnInverse
                                : palette.accentText)
                            : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: ExcludeSemantics(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: base,
                      borderRadius: BorderRadius.circular(999),
                      border: border == null ? null : Border.all(color: border),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: AnimatedSlide(
                              offset: _hover ? Offset.zero : const Offset(0, 1.05),
                              duration: const Duration(milliseconds: 420),
                              curve: Curves.easeOutCubic,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: sweep,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(999),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          content,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TextLink extends StatefulWidget {
  const TextLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
    this.size = 15,
  });

  final String label;
  final VoidCallback onPressed;
  final Color? color;
  final double size;

  @override
  State<TextLink> createState() => _TextLinkState();
}

class _TextLinkState extends State<TextLink> with HoverGate<TextLink> {
  bool get _hover => hovered;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.palette.ink;
    return CursorTarget(
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: setHover,
        onShowFocusHighlight: (value) => setState(() => _focus = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed();
              return null;
            },
          ),
        },
        child: Semantics(
          link: true,
          label: widget.label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onPressed,
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.label, style: AppType.display(context, widget.size, color: color)),
                    const SizedBox(height: 4),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      height: _focus ? 2 : 1,
                      width: (_hover || _focus) ? widget.label.length * widget.size * 0.62 : 18,
                      color:
                          (_hover || _focus)
                              ? (widget.color == null
                                  ? context.palette.accentText
                                  : context.palette.accentOnInverse)
                              : color.withValues(alpha: 0.5),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
