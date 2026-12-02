import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/i18n.dart';
import '../core/layout.dart';
import '../core/theme.dart';
import '../widgets/app_button.dart';
import '../widgets/pointer_parallax.dart';
import '../widgets/reveal.dart';
import '../widgets/rotating_badge.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key, required this.onViewWork, required this.onContact});

  final VoidCallback onViewWork;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final width = Layout.width(context);
    final height = Layout.height(context);
    final mobile = Layout.isMobile(context);
    final showBadge = width >= 900;
    final contentWidth = Layout.contentWidth(context);

    final line1Em = (s.heroLine1.length + s.heroLine1Outline.length) * 0.57 + 0.25;
    final line2Em = (s.heroLine2Start.length + s.heroLine2End.length) * 0.57 + 0.2;
    final line3Em = (s.heroLine3.length + 1) * 0.57;
    final widestEm = math.max(line1Em, math.max(line2Em, line3Em)) * 1.04;
    final byWidth = contentWidth / (showBadge ? math.max(widestEm, line2Em + 1.0) : widestEm);
    final byHeight = (height - (mobile ? 400 : 410)) / 3.3;
    final size = math.min(byWidth, byHeight).clamp(32.0, 250.0).toDouble();
    final minHeight = math.max(height, 620.0);
    final topSpace = fluid(context, 96, 130);

    final style = AppType.display(context, size, weight: FontWeight.w500);
    final outline = AppType.outline(context, size, stroke: math.max(1.4, size * 0.011));
    final badgeSize = (size * 1.05).clamp(120.0, 210.0).toDouble();

    final headline = SizedBox(
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PointerParallax(
                depth: 5,
                child: Wrap(
                  spacing: size * 0.22,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    WordReveal(s.heroLine1, style: style, delay: const Duration(milliseconds: 150)),
                    WordReveal(
                      s.heroLine1Outline,
                      style: outline,
                      delay: const Duration(milliseconds: 260),
                    ),
                  ],
                ),
              ),
              PointerParallax(
                depth: 10,
                child: Wrap(
                  spacing: size * 0.2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    WordReveal(
                      s.heroLine2Start,
                      style: style,
                      delay: const Duration(milliseconds: 380),
                    ),
                    WordReveal(
                      s.heroLine2End,
                      style: style,
                      delay: const Duration(milliseconds: 500),
                    ),
                  ],
                ),
              ),
              PointerParallax(
                depth: 16,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WordReveal(s.heroLine3, style: style, delay: const Duration(milliseconds: 620)),
                    WordReveal(
                      '.',
                      style: style.copyWith(color: palette.accent),
                      delay: const Duration(milliseconds: 760),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (showBadge)
            Positioned(
              right: 0,
              top: size * 0.55,
              child: PointerParallax(
                depth: 20,
                child: RotatingBadge(
                  text: s.available,
                  size: badgeSize,
                  semanticLabel: s.letsTalk,
                  onPressed: onContact,
                ),
              ),
            ),
        ],
      ),
    );

    return Stack(
      children: [
        const Positioned.fill(child: _HeroBackdrop()),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Layout.gutter(context)),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: Layout.maxWidth(context), minHeight: minHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(height: topSpace),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: fluid(context, 28, 44)),
                    child: headline,
                  ),
                  _HeroFooter(onViewWork: onViewWork, onContact: onContact),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroFooter extends StatelessWidget {
  const _HeroFooter({required this.onViewWork, required this.onContact});

  final VoidCallback onViewWork;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final stacked = Layout.width(context) < 720;

    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Reveal(
          delay: const Duration(milliseconds: 800),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Text(s.heroIntro, style: AppType.body(context, size: fluid(context, 16, 19))),
          ),
        ),
        const SizedBox(height: 28),
        Reveal(
          delay: const Duration(milliseconds: 950),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              AppButton(
                label: SiteConfig.showProjects ? s.viewWork : s.viewServices,
                onPressed: onViewWork,
                icon: Icons.south_rounded,
              ),
              AppButton(label: s.letsTalk, onPressed: onContact, kind: AppButtonKind.outline),
            ],
          ),
        ),
      ],
    );

    final right = Reveal(
      delay: const Duration(milliseconds: 1100),
      child: Column(
        crossAxisAlignment: stacked ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          Text(s.role.toUpperCase(), style: AppType.label(context, color: context.palette.ink)),
          const SizedBox(height: 8),
          Text(s.location.toUpperCase(), style: AppType.label(context)),
        ],
      ),
    );

    if (stacked) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [left, const SizedBox(height: 32), right],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 40),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [Expanded(child: left), const SizedBox(width: 24), right],
      ),
    );
  }
}

class _HeroBackdrop extends StatelessWidget {
  const _HeroBackdrop();

  @override
  Widget build(BuildContext context) {
    final accent = context.palette.accent;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.85, -0.7),
            radius: 0.8,
            colors: [accent.withValues(alpha: 0.16), accent.withValues(alpha: 0)],
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}
