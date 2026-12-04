import 'package:flutter/material.dart';

import '../core/layout.dart';
import '../core/links.dart';
import '../core/theme.dart';
import '../widgets/app_button.dart';
import 'landings_model.dart';
import 'landings_strings.dart';

class LandingsDemo extends StatelessWidget {
  const LandingsDemo({super.key, this.onVisit = openUrl});

  final Future<void> Function(String url) onVisit;

  @override
  Widget build(BuildContext context) {
    final t = LandingsStrings.of(context);
    final width = Layout.width(context);
    final wide = width >= 700;
    final columns = width >= 760 ? 2 : 1;
    final pad = wide ? 32.0 : 18.0;
    const gap = 20.0;

    final cards = [
      for (final site in LandingsModel.sites) _SiteCard(site: site, t: t, onVisit: onVisit),
    ];

    final rows = <Widget>[];
    for (var i = 0; i < cards.length; i += columns) {
      final slice = cards.sublist(i, i + columns > cards.length ? cards.length : i + columns);
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var j = 0; j < columns; j++) ...[
                if (j > 0) const SizedBox(width: gap),
                Expanded(child: j < slice.length ? slice[j] : const SizedBox.shrink()),
              ],
            ],
          ),
        ),
      );
      if (i + columns < cards.length) rows.add(const SizedBox(height: gap));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(pad, pad, pad + 40, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.title, style: AppType.display(context, wide ? 34 : 24, height: 1.1)),
              const SizedBox(height: 8),
              Text(t.subtitle.toUpperCase(), style: AppType.label(context)),
            ],
          ),
        ),
        SizedBox(height: wide ? 24 : 16),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(pad, 0, pad, pad),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows),
          ),
        ),
      ],
    );
  }
}

class _SiteCard extends StatefulWidget {
  const _SiteCard({required this.site, required this.t, required this.onVisit});

  final LandingSite site;
  final LandingsStrings t;
  final Future<void> Function(String url) onVisit;

  @override
  State<_SiteCard> createState() => _SiteCardState();
}

class _SiteCardState extends State<_SiteCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final site = widget.site;
    final t = widget.t;

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: DecoratedBox(
        key: ValueKey('card-${site.slug}'),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _hover ? palette.accentText : palette.line),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 5 / 3,
                child: ClipRect(
                  child: AnimatedScale(
                    scale: _hover ? 1.04 : 1,
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    child: _Shot(site: site, semanticLabel: t.sitePreviewLabel(site.kind)),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.siteTrade(site.kind).toUpperCase(), style: AppType.label(context)),
                      const SizedBox(height: 8),
                      Text(t.siteName(site.kind), style: AppType.display(context, 24, height: 1.1)),
                      const SizedBox(height: 8),
                      Text(
                        t.siteSummary(site.kind),
                        style: AppType.body(context, size: 14, height: 1.5),
                      ),
                      const Spacer(),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          AppButton(
                            key: ValueKey('visit-${site.slug}'),
                            label: t.visit,
                            small: true,
                            onPressed: () => widget.onVisit(site.url),
                          ),
                          Text(t.visitHint, style: AppType.body(context, size: 12, height: 1.3)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Shot extends StatelessWidget {
  const _Shot({required this.site, this.semanticLabel});

  final LandingSite site;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Image.asset(
      site.imageAsset,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      errorBuilder: (context, error, stackTrace) => ColoredBox(color: palette.surface),
    );
  }
}

class LandingsPreview extends StatelessWidget {
  const LandingsPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final sites = LandingsModel.sites;
    const gap = 8.0;

    Widget tile(LandingSite site) => Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: palette.line),
        ),
        child: ClipRRect(borderRadius: BorderRadius.circular(5), child: _Shot(site: site)),
      ),
    );

    Widget row(LandingSite a, LandingSite b) =>
        Expanded(child: Row(children: [tile(a), const SizedBox(width: gap), tile(b)]));

    return Column(
      children: [row(sites[0], sites[1]), const SizedBox(height: gap), row(sites[2], sites[3])],
    );
  }
}
