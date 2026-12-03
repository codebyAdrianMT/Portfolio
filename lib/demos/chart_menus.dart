import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme.dart';
import '../widgets/cursor.dart';
import '../widgets/scroll_activity.dart';

abstract class MenuEntry {
  const MenuEntry();
}

class MenuHeading extends MenuEntry {
  const MenuHeading(this.label);

  final String label;
}

class MenuDivider extends MenuEntry {
  const MenuDivider();
}

class MenuOption extends MenuEntry {
  const MenuOption({
    required this.label,
    required this.selected,
    required this.onTap,
    this.radio = false,
    this.closes = false,
    this.enabled = true,
    this.trailing,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool radio;
  final bool closes;
  final bool enabled;
  final Widget? trailing;
}

class MenuAction extends MenuEntry {
  const MenuAction({
    required this.label,
    required this.onTap,
    this.icon,
    this.closes = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool closes;
  final bool enabled;
}

class MenuSwatches extends MenuEntry {
  const MenuSwatches({required this.colors, required this.selected, required this.onSelected});

  final List<Color> colors;
  final Color selected;
  final ValueChanged<Color> onSelected;
}

class ChartMenuButton extends StatefulWidget {
  const ChartMenuButton({
    super.key,
    required this.label,
    required this.icon,
    required this.listenable,
    required this.entries,
    this.badge,
    this.active = false,
  });

  final String label;
  final IconData icon;
  final Listenable listenable;
  final List<MenuEntry> Function() entries;
  final String? badge;
  final bool active;

  @override
  State<ChartMenuButton> createState() => _ChartMenuButtonState();
}

class _ChartMenuButtonState extends State<ChartMenuButton> with HoverGate<ChartMenuButton> {
  OverlayEntry? _entry;
  bool _focus = false;

  bool get _open => _entry != null;

  void _toggle() {
    if (_open) {
      _close();
      return;
    }
    final box = context.findRenderObject() as RenderBox;
    final anchor = box.localToGlobal(Offset.zero) & box.size;
    final entry = OverlayEntry(
      builder:
          (_) => _MenuLayer(
            anchor: anchor,
            listenable: widget.listenable,
            entries: widget.entries,
            onClose: _close,
          ),
    );
    Overlay.of(context).insert(entry);
    setState(() => _entry = entry);
  }

  void _close() {
    final entry = _entry;
    if (entry == null) return;
    entry.remove();
    entry.dispose();
    if (mounted) {
      setState(() => _entry = null);
    } else {
      _entry = null;
    }
  }

  @override
  void dispose() {
    final entry = _entry;
    if (entry != null) {
      entry.remove();
      entry.dispose();
      _entry = null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final filled = widget.active || _open;
    final highlight = hovered || _focus;
    final foreground = filled ? palette.background : palette.ink;
    return CursorTarget(
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: setHover,
        onShowFocusHighlight: (value) => setState(() => _focus = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _toggle();
              return null;
            },
          ),
        },
        child: Semantics(
          button: true,
          expanded: _open,
          label: widget.label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _toggle,
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.only(left: 14, right: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: filled ? palette.ink : Colors.transparent,
                    border: Border.all(
                      color:
                          _focus
                              ? palette.accentText
                              : (filled
                                  ? palette.ink
                                  : (highlight
                                      ? palette.ink.withValues(alpha: 0.5)
                                      : palette.line)),
                      width: _focus ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(widget.icon, size: 18, color: foreground),
                      const SizedBox(width: 8),
                      Text(
                        widget.label,
                        style: AppType.body(
                          context,
                          size: 14,
                          height: 1.2,
                          color: foreground,
                          weight: FontWeight.w500,
                        ),
                      ),
                      if (widget.badge != null) ...[
                        const SizedBox(width: 8),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            color: filled ? palette.background : palette.accentText,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            child: Text(
                              widget.badge!,
                              style: AppType.body(
                                context,
                                size: 11,
                                height: 1.2,
                                weight: FontWeight.w600,
                                color: filled ? palette.ink : palette.background,
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: 2),
                      AnimatedRotation(
                        turns: _open ? 0.5 : 0,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        child: Icon(Icons.expand_more_rounded, size: 20, color: foreground),
                      ),
                    ],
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

class _MenuLayer extends StatelessWidget {
  const _MenuLayer({
    required this.anchor,
    required this.listenable,
    required this.entries,
    required this.onClose,
  });

  final Rect anchor;
  final Listenable listenable;
  final List<MenuEntry> Function() entries;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return FocusScope(
      autofocus: true,
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): onClose},
        child: Focus(
          autofocus: true,
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: onClose,
                  child: const SizedBox.expand(),
                ),
              ),
              Positioned.fill(
                child: CustomSingleChildLayout(
                  delegate: _MenuLayout(anchor: anchor),
                  child: Material(
                    type: MaterialType.transparency,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: palette.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: palette.line),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.16),
                            blurRadius: 28,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: ListenableBuilder(
                          listenable: listenable,
                          builder: (context, _) {
                            return ListView(
                              shrinkWrap: true,
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              children: [for (final entry in entries()) _entry(context, entry)],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _entry(BuildContext context, MenuEntry entry) {
    if (entry is MenuHeading) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(entry.label.toUpperCase(), style: AppType.label(context, size: 10)),
      );
    }
    if (entry is MenuDivider) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        child: SizedBox(height: 1, child: ColoredBox(color: context.palette.line)),
      );
    }
    if (entry is MenuOption) {
      return _OptionRow(
        label: entry.label,
        selected: entry.selected,
        radio: entry.radio,
        enabled: entry.enabled,
        trailing: entry.trailing,
        onTap: () {
          entry.onTap();
          if (entry.closes) onClose();
        },
      );
    }
    if (entry is MenuAction) {
      return _ActionRow(
        label: entry.label,
        icon: entry.icon,
        enabled: entry.enabled,
        onTap: () {
          entry.onTap();
          if (entry.closes) onClose();
        },
      );
    }
    if (entry is MenuSwatches) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Wrap(
          children: [
            for (final color in entry.colors)
              _Swatch(
                color: color,
                selected: color.toARGB32() == entry.selected.toARGB32(),
                onTap: () => entry.onSelected(color),
              ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _MenuLayout extends SingleChildLayoutDelegate {
  const _MenuLayout({required this.anchor});

  final Rect anchor;

  static const _margin = 8.0;
  static const _gap = 6.0;

  bool _below(Size size) {
    final below = size.height - anchor.bottom - _gap - _margin;
    final above = anchor.top - _gap - _margin;
    return below >= 280 || below >= above;
  }

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final size = constraints.biggest;
    final room =
        _below(size) ? size.height - anchor.bottom - _gap - _margin : anchor.top - _gap - _margin;
    return BoxConstraints(
      minWidth: math.min(244.0, size.width - _margin * 2),
      maxWidth: math.min(284.0, size.width - _margin * 2),
      maxHeight: math.max(room, 160),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final maxX = math.max(_margin, size.width - childSize.width - _margin);
    final x = anchor.left.clamp(_margin, maxX).toDouble();
    final y =
        _below(size)
            ? anchor.bottom + _gap
            : math.max(_margin, anchor.top - _gap - childSize.height);
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_MenuLayout oldDelegate) => oldDelegate.anchor != anchor;
}

class _RowShell extends StatefulWidget {
  const _RowShell({
    required this.semanticsLabel,
    required this.enabled,
    required this.onTap,
    required this.builder,
    this.toggled,
    this.selected,
  });

  final String semanticsLabel;
  final bool enabled;
  final VoidCallback onTap;
  final Widget Function(BuildContext context, bool highlighted) builder;
  final bool? toggled;
  final bool? selected;

  @override
  State<_RowShell> createState() => _RowShellState();
}

class _RowShellState extends State<_RowShell> with HoverGate<_RowShell> {
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final highlighted = (hovered || _focus) && widget.enabled;
    return CursorTarget(
      child: FocusableActionDetector(
        enabled: widget.enabled,
        mouseCursor: widget.enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowHoverHighlight: setHover,
        onShowFocusHighlight: (value) => setState(() => _focus = value),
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
          enabled: widget.enabled,
          toggled: widget.toggled,
          selected: widget.selected,
          label: widget.semanticsLabel,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.enabled ? widget.onTap : null,
            child: ExcludeSemantics(
              child: Opacity(
                opacity: widget.enabled ? 1 : 0.45,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: highlighted ? palette.surface : Colors.transparent,
                      border: _focus ? Border.all(color: palette.accentText, width: 2) : null,
                    ),
                    child: widget.builder(context, highlighted),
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

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.label,
    required this.selected,
    required this.radio,
    required this.enabled,
    required this.onTap,
    this.trailing,
  });

  final String label;
  final bool selected;
  final bool radio;
  final bool enabled;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return _RowShell(
      semanticsLabel: label,
      enabled: enabled,
      onTap: onTap,
      toggled: radio ? null : selected,
      selected: radio ? selected : null,
      builder:
          (context, highlighted) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: radio ? BoxShape.circle : BoxShape.rectangle,
                      borderRadius: radio ? null : BorderRadius.circular(4),
                      color: selected && !radio ? palette.ink : Colors.transparent,
                      border: Border.all(
                        color: selected ? palette.ink : palette.muted.withValues(alpha: 0.7),
                        width: 1.4,
                      ),
                    ),
                    child:
                        selected
                            ? (radio
                                ? Center(
                                  child: SizedBox(
                                    width: 8,
                                    height: 8,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: palette.ink,
                                      ),
                                    ),
                                  ),
                                )
                                : Icon(Icons.check_rounded, size: 14, color: palette.background))
                            : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: AppType.body(
                      context,
                      size: 14,
                      height: 1.25,
                      color: selected ? palette.ink : palette.muted,
                      weight: FontWeight.w500,
                    ),
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 10), trailing!],
              ],
            ),
          ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.label, required this.enabled, required this.onTap, this.icon});

  final String label;
  final bool enabled;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return _RowShell(
      semanticsLabel: label,
      enabled: enabled,
      onTap: onTap,
      builder:
          (context, highlighted) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                SizedBox(
                  width: 18,
                  child: icon == null ? null : Icon(icon, size: 18, color: palette.ink),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: AppType.body(
                      context,
                      size: 14,
                      height: 1.25,
                      color: palette.ink,
                      weight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}

class _Swatch extends StatefulWidget {
  const _Swatch({required this.color, required this.selected, required this.onTap});

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_Swatch> createState() => _SwatchState();
}

class _SwatchState extends State<_Swatch> with HoverGate<_Swatch> {
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return CursorTarget(
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: setHover,
        onShowFocusHighlight: (value) => setState(() => _focus = value),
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
          selected: widget.selected,
          label: '#${widget.color.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: ExcludeSemantics(
              child: SizedBox(
                width: 40,
                height: 44,
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: widget.selected || hovered ? 28 : 24,
                    height: widget.selected || hovered ? 28 : 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.color,
                      border: Border.all(
                        color:
                            _focus
                                ? palette.accentText
                                : (widget.selected ? palette.ink : Colors.transparent),
                        width: 2,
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
