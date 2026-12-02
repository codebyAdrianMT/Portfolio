import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/i18n.dart';
import '../core/layout.dart';
import '../core/theme.dart';
import '../widgets/reveal.dart';
import '../widgets/scroll_activity.dart';
import '../widgets/section_header.dart';

class ServicesSection extends StatelessWidget {
  const ServicesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final services = s.services;
    return SectionFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(index: SiteConfig.sectionIndex(3), title: s.servicesTitle),
          SizedBox(height: fluid(context, 24, 48)),
          for (var i = 0; i < services.length; i++) _ServiceRow(index: i, service: services[i]),
          Container(height: 1, color: palette.line),
        ],
      ),
    );
  }
}

class _ServiceRow extends StatefulWidget {
  const _ServiceRow({required this.index, required this.service});

  final int index;
  final ServiceData service;

  @override
  State<_ServiceRow> createState() => _ServiceRowState();
}

class _ServiceRowState extends State<_ServiceRow> with HoverGate<_ServiceRow> {
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final wide = Layout.width(context) >= 760;
    final active = hovered;
    final titleSize = fluid(context, 28, 58);
    final number = (widget.index + 1).toString().padLeft(2, '0');

    final numberText = AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 300),
      style: AppType.label(context, color: active ? palette.accentText : palette.muted),
      child: Text(number),
    );

    final title = AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 300),
      style: AppType.display(context, titleSize, color: active ? palette.accentText : palette.ink),
      child: Text(widget.service.title),
    );

    final description = Text(widget.service.description, style: AppType.body(context));

    final Widget body;
    if (wide) {
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(width: 80, child: numberText),
          Expanded(flex: 6, child: title),
          const SizedBox(width: 40),
          Expanded(flex: 4, child: description),
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          numberText,
          const SizedBox(height: 12),
          title,
          const SizedBox(height: 14),
          description,
        ],
      );
    }

    return Reveal(
      delay: Duration(milliseconds: 60 * widget.index),
      child: MouseRegion(
        onEnter: (_) => setHover(true),
        onExit: (_) => setHover(false),
        child: DecoratedBox(
          decoration: BoxDecoration(border: Border(top: BorderSide(color: palette.line))),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: fluid(context, 24, 36)),
            child: body,
          ),
        ),
      ),
    );
  }
}
