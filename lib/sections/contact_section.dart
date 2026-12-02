import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/i18n.dart';
import '../core/layout.dart';
import '../core/links.dart';
import '../core/theme.dart';
import '../widgets/app_button.dart';
import '../widgets/dot_field.dart';
import '../widgets/reveal.dart';
import '../widgets/section_header.dart';

class ContactSection extends StatelessWidget {
  const ContactSection({super.key, required this.onBackToTop});

  final VoidCallback onBackToTop;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final wide = Layout.width(context) >= 800;
    final onInverse = palette.onInverse;

    return ColoredBox(
      color: palette.inverse,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.2,
              child: DotField(
                color: onInverse.withValues(alpha: 0.22),
                activeColor: palette.accentOnInverse,
                repaintOnScroll: true,
              ),
            ),
          ),
          Column(
            children: [
              SectionFrame(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      index: SiteConfig.sectionIndex(SiteConfig.showTestimonials ? 7 : 6),
                      title: s.contactTitle,
                      color: onInverse,
                      lineColor: onInverse.withValues(alpha: 0.18),
                    ),
                    SizedBox(height: fluid(context, 40, 72)),
                    WordReveal(
                      s.contactHeadline,
                      style: AppType.display(context, fluid(context, 36, 120), color: onInverse),
                    ),
                    SizedBox(height: fluid(context, 48, 88)),
                    if (wide)
                      const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: _ContactDirect()),
                          SizedBox(width: 88),
                          Expanded(flex: 4, child: _ContactSocials()),
                        ],
                      )
                    else
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [_ContactDirect(), SizedBox(height: 56), _ContactSocials()],
                      ),
                  ],
                ),
              ),
              _Footer(onBackToTop: onBackToTop),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContactDirect extends StatelessWidget {
  const _ContactDirect();

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final onInverse = context.palette.onInverse;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Reveal(
          child: Text(
            s.emailDirect.toUpperCase(),
            style: AppType.label(context, color: onInverse.withValues(alpha: 0.65)),
          ),
        ),
        const SizedBox(height: 12),
        Reveal(
          delay: const Duration(milliseconds: 80),
          child: TextLink(
            label: SiteConfig.email,
            size: fluid(context, 18, 34),
            color: onInverse,
            onPressed: () => openMail(subject: s.mailSubject, body: ''),
          ),
        ),
        const SizedBox(height: 40),
        Reveal(
          delay: const Duration(milliseconds: 160),
          child: AppButton(
            label: s.whatsapp,
            kind: AppButtonKind.inverse,
            icon: Icons.chat_bubble_outline_rounded,
            onPressed: () => openWhatsApp(s.whatsappMessage),
          ),
        ),
        const SizedBox(height: 16),
        Reveal(
          delay: const Duration(milliseconds: 220),
          child: Text(
            s.responseTime,
            style: AppType.body(context, size: 15, color: onInverse.withValues(alpha: 0.65)),
          ),
        ),
      ],
    );
  }
}

class _ContactSocials extends StatelessWidget {
  const _ContactSocials();

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final onInverse = context.palette.onInverse;
    const socials = <(String, String)>[
      ('LinkedIn', SiteConfig.linkedin),
      ('GitHub', SiteConfig.github),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Reveal(
          delay: const Duration(milliseconds: 240),
          child: Text(
            s.followMe.toUpperCase(),
            style: AppType.label(context, color: onInverse.withValues(alpha: 0.65)),
          ),
        ),
        const SizedBox(height: 12),
        Reveal(
          delay: const Duration(milliseconds: 300),
          child: Wrap(
            spacing: 28,
            runSpacing: 12,
            children: [
              for (final link in socials)
                TextLink(
                  label: link.$1,
                  size: fluid(context, 18, 24),
                  color: onInverse,
                  onPressed: () => openUrl(link.$2),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.onBackToTop});

  final VoidCallback onBackToTop;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final onInverse = palette.onInverse;
    final year = DateTime.now().year;
    final mobile = Layout.isMobile(context);

    final meta = Text(
      '© $year ${SiteConfig.name}. ${s.rights}.',
      style: AppType.body(context, size: 14, color: onInverse.withValues(alpha: 0.65), height: 1.3),
    );
    final top = AppButton(
      label: s.backToTop,
      kind: AppButtonKind.inverse,
      small: true,
      icon: Icons.north_rounded,
      onPressed: onBackToTop,
    );

    return SectionFrame(
      top: fluid(context, 80, 140),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Reveal(
            offset: const Offset(0, 0.3),
            duration: const Duration(milliseconds: 1200),
            child: FittedBox(
              fit: BoxFit.fitWidth,
              child: Text(
                SiteConfig.name,
                maxLines: 1,
                style: AppType.display(context, 400, color: onInverse).copyWith(height: 0.9),
              ),
            ),
          ),
          const SizedBox(height: 40),
          if (mobile)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [top, const SizedBox(height: 24), meta],
            )
          else
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [meta, top]),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
