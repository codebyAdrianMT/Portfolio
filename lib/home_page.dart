import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'core/content.dart';
import 'core/layout.dart';
import 'core/theme.dart';
import 'sections/about_section.dart';
import 'sections/availability_band.dart';
import 'sections/contact_section.dart';
import 'sections/credentials_section.dart';
import 'sections/hero_section.dart';
import 'sections/manifesto_section.dart';
import 'sections/process_section.dart';
import 'sections/projects_section.dart';
import 'sections/services_section.dart';
import 'sections/stack_section.dart';
import 'sections/testimonials_section.dart';
import 'widgets/dot_field.dart';
import 'widgets/intro_curtain.dart';
import 'widgets/nav_bar.dart';
import 'widgets/scroll_activity.dart';
import 'widgets/scroll_scope.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  final ScrollController _scroll = ScrollController();
  final Map<String, GlobalKey> _keys = {
    for (final id in const ['projects', 'services', 'process', 'about', 'contact']) id: GlobalKey(),
  };

  bool _scrolled = false;
  bool _hidden = false;
  bool _menuOpen = false;
  double _lastOffset = 0;
  late final Ticker _wheelTicker = createTicker(_onWheelTick);
  double _wheelTarget = 0;
  double _wheelCurrent = 0;
  Duration _wheelLast = Duration.zero;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _wheelTicker.dispose();
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    PageScroll.ping();
    final offset = _scroll.offset;
    final delta = offset - _lastOffset;
    _lastOffset = offset;
    final scrolled = offset > 24;
    var hidden = _hidden;
    if (offset < 240) {
      hidden = false;
    } else if (delta > 8) {
      hidden = true;
    } else if (delta < -8) {
      hidden = false;
    }
    if (scrolled != _scrolled || hidden != _hidden) {
      setState(() {
        _scrolled = scrolled;
        _hidden = hidden;
      });
    }
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    if (MediaQuery.disableAnimationsOf(context)) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (resolved) {
      _smoothWheel(resolved as PointerScrollEvent);
    });
  }

  void _smoothWheel(PointerScrollEvent event) {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (!_wheelTicker.isActive) {
      _wheelCurrent = position.pixels;
      _wheelTarget = position.pixels;
      _wheelLast = Duration.zero;
    }
    _wheelTarget =
        (_wheelTarget + event.scrollDelta.dy)
            .clamp(position.minScrollExtent, position.maxScrollExtent)
            .toDouble();
    if (!_wheelTicker.isActive) _wheelTicker.start();
  }

  void _onWheelTick(Duration elapsed) {
    final dt =
        _wheelLast == Duration.zero
            ? 0.016
            : ((elapsed - _wheelLast).inMicroseconds / 1000000).clamp(0.0, 0.05).toDouble();
    _wheelLast = elapsed;
    if (!_scroll.hasClients) {
      _wheelTicker.stop();
      return;
    }
    _wheelCurrent += (_wheelTarget - _wheelCurrent) * (1 - math.exp(-dt * 7.5));
    if ((_wheelTarget - _wheelCurrent).abs() < 0.4) {
      _wheelCurrent = _wheelTarget;
      _wheelTicker.stop();
    }
    _scroll.jumpTo(_wheelCurrent);
  }

  void _navigate(String id) {
    final context = _keys[id]?.currentContext;
    if (_menuOpen) setState(() => _menuOpen = false);
    if (context == null) return;
    _wheelTicker.stop();
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeInOutCubic,
    );
  }

  void _toTop() {
    if (_menuOpen) setState(() => _menuOpen = false);
    _wheelTicker.stop();
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 1300),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ScrollScope(
      controller: _scroll,
      child: Scaffold(
        backgroundColor: palette.background,
        body: Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _scroll,
                builder: (context, child) {
                  var fade = 0.0;
                  if (_scroll.hasClients) {
                    final height = MediaQuery.sizeOf(context).height;
                    fade = (_scroll.offset / (height * 0.7)).clamp(0.0, 1.0).toDouble();
                  }
                  return Opacity(opacity: 1 - 0.93 * Curves.easeOut.transform(fade), child: child);
                },
                child: DotField(
                  color: palette.muted.withValues(alpha: 0.3),
                  activeColor: palette.accentText,
                ),
              ),
            ),
            Positioned.fill(
              child: SingleChildScrollView(
                controller: _scroll,
                child: Listener(
                  behavior: HitTestBehavior.translucent,
                  onPointerSignal: _onPointerSignal,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RepaintBoundary(
                        child: HeroSection(
                          onViewWork:
                              () => _navigate(SiteConfig.showProjects ? 'projects' : 'services'),
                          onContact: () => _navigate('contact'),
                        ),
                      ),
                      const RepaintBoundary(child: StackSection()),
                      KeyedSubtree(
                        key: _keys['about'],
                        child: RepaintBoundary(
                          child: AboutSection(onContact: () => _navigate('contact')),
                        ),
                      ),
                      const RepaintBoundary(child: ManifestoSection()),
                      if (SiteConfig.showProjects)
                        KeyedSubtree(
                          key: _keys['projects'],
                          child: const RepaintBoundary(child: ProjectsSection()),
                        ),
                      KeyedSubtree(
                        key: _keys['services'],
                        child: const RepaintBoundary(child: ServicesSection()),
                      ),
                      KeyedSubtree(
                        key: _keys['process'],
                        child: const RepaintBoundary(child: ProcessSection()),
                      ),
                      const RepaintBoundary(child: CredentialsSection()),
                      if (SiteConfig.showTestimonials)
                        const RepaintBoundary(child: TestimonialsSection()),
                      SizedBox(height: Layout.sectionGap(context) * 0.8),
                      const RepaintBoundary(child: AvailabilityBand()),
                      SizedBox(height: Layout.sectionGap(context) * 0.5),
                      KeyedSubtree(
                        key: _keys['contact'],
                        child: RepaintBoundary(child: ContactSection(onBackToTop: _toTop)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(child: MenuOverlay(open: _menuOpen, onNavigate: _navigate)),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: NavBar(
                scrolled: _scrolled,
                hidden: _hidden,
                menuOpen: _menuOpen,
                onNavigate: _navigate,
                onMenuToggle: () => setState(() => _menuOpen = !_menuOpen),
                onLogo: _toTop,
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 3,
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _scroll,
                  builder: (context, _) {
                    var factor = 0.0;
                    if (_scroll.hasClients &&
                        _scroll.position.hasContentDimensions &&
                        _scroll.position.maxScrollExtent > 0) {
                      factor = (_scroll.offset / _scroll.position.maxScrollExtent).clamp(0.0, 1.0);
                    }
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: factor,
                        child: ColoredBox(color: palette.accent, child: const SizedBox.expand()),
                      ),
                    );
                  },
                ),
              ),
            ),
            const Positioned.fill(child: IntroCurtain()),
          ],
        ),
      ),
    );
  }
}
