import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/app_controller.dart';
import '../core/content.dart';
import '../core/i18n.dart';
import '../core/layout.dart';
import '../core/theme.dart';
import 'app_button.dart';
import 'cursor.dart';
import 'scroll_activity.dart';

class NavItem {
  const NavItem(this.id, this.label);

  final String id;
  final String label;
}

List<NavItem> navItems(Strings s) => [
  NavItem('about', s.navAbout),
  if (SiteConfig.showProjects) NavItem('projects', s.navProjects),
  NavItem('services', s.navServices),
  NavItem('process', s.navProcess),
  NavItem('contact', s.navContact),
];

class NavBar extends StatelessWidget {
  const NavBar({
    super.key,
    required this.scrolled,
    required this.hidden,
    required this.menuOpen,
    required this.onNavigate,
    required this.onMenuToggle,
    required this.onLogo,
  });

  final bool scrolled;
  final bool hidden;
  final bool menuOpen;
  final ValueChanged<String> onNavigate;
  final VoidCallback onMenuToggle;
  final VoidCallback onLogo;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final compact = Layout.isTablet(context);
    final narrow = Layout.width(context) < 380;
    final filled = scrolled && !menuOpen;

    return AnimatedSlide(
      offset: (hidden && !menuOpen) ? const Offset(0, -1) : Offset.zero,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: filled ? 18 : 0, sigmaY: filled ? 18 : 0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              color: filled ? palette.background.withValues(alpha: 0.78) : Colors.transparent,
              border: Border(bottom: BorderSide(color: filled ? palette.line : Colors.transparent)),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: Layout.gutter(context)),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: Layout.maxWidth(context), minHeight: 76),
                    child: Row(
                      children: [
                        _Logo(onTap: onLogo, small: narrow),
                        const Spacer(),
                        if (!compact) ...[
                          for (final item in navItems(s))
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              child: _NavLink(label: item.label, onTap: () => onNavigate(item.id)),
                            ),
                          const SizedBox(width: 16),
                        ],
                        const LanguageToggle(),
                        SizedBox(width: narrow ? 0 : 4),
                        const ThemeToggle(),
                        SizedBox(width: narrow ? 4 : 12),
                        if (!compact)
                          AppButton(
                            label: s.navCta,
                            small: true,
                            onPressed: () => onNavigate('contact'),
                          )
                        else
                          _MenuButton(open: menuOpen, onTap: onMenuToggle),
                      ],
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

class _Logo extends StatefulWidget {
  const _Logo({required this.onTap, this.small = false});

  final VoidCallback onTap;
  final bool small;

  @override
  State<_Logo> createState() => _LogoState();
}

class _LogoState extends State<_Logo> with HoverGate<_Logo> {
  bool get _hover => hovered;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return CursorTarget(
      child: MouseRegion(
        onEnter: (_) => setHover(true),
        onExit: (_) => setHover(false),
        child: Semantics(
          button: true,
          label: SiteConfig.name,
          child: GestureDetector(
            onTap: widget.onTap,
            behavior: HitTestBehavior.opaque,
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutBack,
                      width: _hover ? 14 : 10,
                      height: _hover ? 14 : 10,
                      decoration: BoxDecoration(color: palette.accent, shape: BoxShape.circle),
                    ),
                    SizedBox(width: widget.small ? 8 : 10),
                    Text(
                      SiteConfig.wordmark,
                      style: AppType.display(
                        context,
                        widget.small ? 17 : 20,
                        weight: FontWeight.w600,
                      ),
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

class _NavLink extends StatefulWidget {
  const _NavLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> with HoverGate<_NavLink> {
  bool get _hover => hovered;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final active = _hover || _focus;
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
          link: true,
          label: widget.label,
          child: GestureDetector(
            onTap: widget.onTap,
            behavior: HitTestBehavior.opaque,
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 250),
                      style: AppType.display(
                        context,
                        15,
                        color: active ? palette.ink : palette.muted,
                      ).copyWith(letterSpacing: 0),
                      child: Text(widget.label),
                    ),
                    const SizedBox(height: 3),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      height: 2,
                      width: active ? 22 : 0,
                      color: palette.accentText,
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

class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final controller = AppScope.of(context);
    final palette = context.palette;
    Widget option(String code, bool active) {
      return AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 250),
        style: AppType.label(
          context,
          color: active ? palette.ink : palette.muted.withValues(alpha: 0.7),
          size: 12,
        ),
        child: Text(code),
      );
    }

    return CursorTarget(
      child: Semantics(
        button: true,
        label: s.toggleLanguage,
        child: GestureDetector(
          onTap: controller.toggleLocale,
          behavior: HitTestBehavior.opaque,
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44, minWidth: 64),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  option('ES', !controller.isEnglish),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text('/', style: AppType.label(context)),
                  ),
                  option('EN', controller.isEnglish),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final controller = AppScope.of(context);
    final brightness = Theme.of(context).brightness;
    final palette = context.palette;
    return CursorTarget(
      child: Semantics(
        button: true,
        label: s.toggleTheme,
        child: GestureDetector(
          onTap: () => controller.toggleTheme(brightness),
          behavior: HitTestBehavior.opaque,
          child: ExcludeSemantics(
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 450),
                  transitionBuilder:
                      (child, animation) => RotationTransition(
                        turns: Tween<double>(begin: 0.25, end: 0).animate(animation),
                        child: FadeTransition(opacity: animation, child: child),
                      ),
                  child: Icon(
                    brightness == Brightness.dark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    key: ValueKey(brightness),
                    size: 20,
                    color: palette.ink,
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

class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.open, required this.onTap});

  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    return Semantics(
      button: true,
      label: open ? s.close : s.menu,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ExcludeSemantics(
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: SizedBox(
                width: 26,
                height: 12,
                child: Stack(
                  children: [
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeInOutCubic,
                      top: open ? 5 : 0,
                      left: 0,
                      right: 0,
                      child: AnimatedRotation(
                        turns: open ? 0.125 : 0,
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeInOutCubic,
                        child: Container(height: 2, color: palette.ink),
                      ),
                    ),
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeInOutCubic,
                      bottom: open ? 5 : 0,
                      left: 0,
                      right: 0,
                      child: AnimatedRotation(
                        turns: open ? -0.125 : 0,
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeInOutCubic,
                        child: Container(height: 2, color: palette.ink),
                      ),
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

class MenuOverlay extends StatelessWidget {
  const MenuOverlay({super.key, required this.open, required this.onNavigate});

  final bool open;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final items = navItems(s);
    return IgnorePointer(
      ignoring: !open,
      child: AnimatedSlide(
        offset: open ? Offset.zero : const Offset(0, -1),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
        child: ColoredBox(
          color: palette.background,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(Layout.gutter(context), 110, Layout.gutter(context), 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < items.length; i++)
                    AnimatedOpacity(
                      opacity: open ? 1 : 0,
                      duration: Duration(milliseconds: 350 + i * 120),
                      curve: Curves.easeOut,
                      child: AnimatedSlide(
                        offset: open ? Offset.zero : const Offset(0, 0.4),
                        duration: Duration(milliseconds: 500 + i * 120),
                        curve: Curves.easeOutCubic,
                        child: GestureDetector(
                          onTap: () => onNavigate(items[i].id),
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 12, right: 14),
                                  child: Text(
                                    '0${i + 1}',
                                    style: AppType.label(context, color: palette.accentText),
                                  ),
                                ),
                                Text(
                                  items[i].label,
                                  style: AppType.display(context, fluid(context, 44, 64)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
