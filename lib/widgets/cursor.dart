import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/gestures.dart' show PointerHoverEvent;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../core/theme.dart';
import 'scroll_activity.dart';

enum CursorKind { idle, link, view }

class TouchPulse {
  const TouchPulse(this.position);

  final Offset position;
}

class CursorController {
  CursorController() {
    PageScroll.active.addListener(_onScrollActivity);
  }

  final ValueNotifier<Offset?> position = ValueNotifier<Offset?>(null);
  final ValueNotifier<Offset?> touch = ValueNotifier<Offset?>(null);
  final ValueNotifier<TouchPulse?> pulse = ValueNotifier<TouchPulse?>(null);
  final ValueNotifier<CursorKind> kind = ValueNotifier<CursorKind>(CursorKind.idle);
  final ValueNotifier<bool> hidden = ValueNotifier<bool>(false);
  String label = '';
  CursorKind _requestedKind = CursorKind.idle;
  String _requestedLabel = '';

  void enter(CursorKind next, String nextLabel) {
    _requestedKind = next;
    _requestedLabel = nextLabel;
    _apply();
  }

  void exit(CursorKind previous) {
    if (_requestedKind == previous) {
      _requestedKind = CursorKind.idle;
      _requestedLabel = '';
    }
    _apply();
  }

  void reset() {
    _requestedKind = CursorKind.idle;
    _requestedLabel = '';
    label = '';
    kind.value = CursorKind.idle;
  }

  void _apply() {
    if (PageScroll.active.value) return;
    label = _requestedLabel;
    kind.value = _requestedKind;
  }

  void _onScrollActivity() {
    if (!PageScroll.active.value) _apply();
  }

  void dispose() {
    PageScroll.active.removeListener(_onScrollActivity);
    position.dispose();
    touch.dispose();
    pulse.dispose();
    kind.dispose();
    hidden.dispose();
  }
}

class CursorScope extends InheritedWidget {
  const CursorScope({super.key, required this.controller, required super.child});

  final CursorController controller;

  static CursorController of(BuildContext context) {
    return context.getInheritedWidgetOfExactType<CursorScope>()!.controller;
  }

  @override
  bool updateShouldNotify(CursorScope oldWidget) => controller != oldWidget.controller;
}

class CursorTarget extends StatelessWidget {
  const CursorTarget({
    super.key,
    required this.child,
    this.kind = CursorKind.link,
    this.label = '',
  });

  final Widget child;
  final CursorKind kind;
  final String label;

  @override
  Widget build(BuildContext context) {
    final controller = CursorScope.of(context);
    return MouseRegion(
      cursor: kind == CursorKind.view ? SystemMouseCursors.none : SystemMouseCursors.click,
      onEnter: (_) => controller.enter(kind, label),
      onExit: (_) => controller.exit(kind),
      child: child,
    );
  }
}

class CursorLayer extends StatefulWidget {
  const CursorLayer({super.key, required this.child});

  final Widget child;

  @override
  State<CursorLayer> createState() => _CursorLayerState();
}

class _CursorLayerState extends State<CursorLayer> {
  final CursorController _controller = CursorController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static const _touchQuiet = Duration(milliseconds: 1200);

  Duration? _lastTouch;
  bool _touching = false;

  void _clearPointer() {
    _controller.position.value = null;
    _controller.reset();
  }

  void _touchDown(PointerDownEvent event) {
    if (event.kind != PointerDeviceKind.touch) return;
    _touching = true;
    _lastTouch = event.timeStamp;
    _clearPointer();
    _controller.touch.value = event.position;
    _controller.pulse.value = TouchPulse(event.position);
  }

  void _touchMove(PointerMoveEvent event) {
    if (event.kind != PointerDeviceKind.touch) return;
    _lastTouch = event.timeStamp;
    _controller.touch.value = event.position;
  }

  void _touchEnd(PointerEvent event) {
    if (event.kind != PointerDeviceKind.touch) return;
    _touching = false;
    _lastTouch = event.timeStamp;
    _controller.touch.value = null;
    _clearPointer();
  }

  void _hover(PointerHoverEvent event) {
    if (event.kind != PointerDeviceKind.mouse) return;
    final last = _lastTouch;
    if (_touching || (last != null && event.timeStamp - last < _touchQuiet)) return;
    _controller.position.value = event.position;
  }

  @override
  Widget build(BuildContext context) {
    return CursorScope(
      controller: _controller,
      child: Stack(
        children: [
          Positioned.fill(
            child: MouseRegion(
              opaque: false,
              onHover: _hover,
              onExit: (_) => _clearPointer(),
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerDown: _touchDown,
                onPointerMove: _touchMove,
                onPointerUp: _touchEnd,
                onPointerCancel: _touchEnd,
                child: widget.child,
              ),
            ),
          ),
          Positioned.fill(child: IgnorePointer(child: _CursorOverlay(controller: _controller))),
        ],
      ),
    );
  }
}

class _CursorOverlay extends StatefulWidget {
  const _CursorOverlay({required this.controller});

  final CursorController controller;

  @override
  State<_CursorOverlay> createState() => _CursorOverlayState();
}

class _CursorOverlayState extends State<_CursorOverlay> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Offset _ring = Offset.zero;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final target = widget.controller.position.value;
    if (target == null) {
      _initialized = false;
      return;
    }
    if (!_initialized) {
      _ring = target;
      _initialized = true;
      setState(() {});
      return;
    }
    if ((target - _ring).distance < 0.2) return;
    _ring = Offset.lerp(_ring, target, 0.2)!;
    setState(() {});
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: widget.controller.hidden,
      builder: (context, hidden, _) => hidden ? const SizedBox.shrink() : _buildCursor(context),
    );
  }

  Widget _buildCursor(BuildContext context) {
    final position = widget.controller.position.value;
    if (position == null || !_initialized) return const SizedBox.shrink();
    final palette = context.palette;
    return Material(
      type: MaterialType.transparency,
      child: ValueListenableBuilder<CursorKind>(
        valueListenable: widget.controller.kind,
        builder: (context, kind, _) {
          final isView = kind == CursorKind.view;
          final isLink = kind == CursorKind.link;
          final ringSize = isView ? 92.0 : (isLink ? 56.0 : 34.0);
          return Stack(
            children: [
              Positioned(
                left: _ring.dx - ringSize / 2,
                top: _ring.dy - ringSize / 2,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  width: ringSize,
                  height: ringSize,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isView ? palette.accent : Colors.transparent,
                    border: Border.all(
                      color:
                          isView
                              ? Colors.transparent
                              : palette.accent.withValues(alpha: isLink ? 0.9 : 0.6),
                      width: 1.4,
                    ),
                  ),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: isView ? 1 : 0,
                    child: Text(
                      widget.controller.label.toUpperCase(),
                      style: AppType.label(context, color: palette.onAccent, size: 12),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: position.dx - 3,
                top: position.dy - 3,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: isView ? 0 : 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: palette.accent, shape: BoxShape.circle),
                    child: const SizedBox(width: 6, height: 6),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
