import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/layout.dart';
import '../core/links.dart';
import '../core/theme.dart';
import '../widgets/app_button.dart';
import '../widgets/cursor.dart';
import 'quote_model.dart';
import 'quote_strings.dart';

class QuoteController extends ChangeNotifier {
  QuoteSelection _selection = const QuoteSelection();

  QuoteSelection get selection => _selection;

  QuoteResult resultIn(QuoteCurrency currency) {
    return QuoteModel.estimate(_selection, currency: currency);
  }

  void selectService(QuoteService service) {
    if (service == _selection.service) return;
    _selection = _selection.copyWith(service: service);
    notifyListeners();
  }

  void selectComplexity(QuoteComplexity complexity) {
    if (complexity == _selection.complexity) return;
    _selection = _selection.copyWith(complexity: complexity);
    notifyListeners();
  }

  void toggleExtra(QuoteExtra extra) {
    if (!QuoteModel.extrasFor(_selection.service).contains(extra)) return;
    final next = {..._selection.extras};
    if (!next.remove(extra)) next.add(extra);
    _selection = _selection.copyWith(extras: next);
    notifyListeners();
  }

  void setUrgent(bool urgent) {
    if (urgent == _selection.urgent) return;
    _selection = _selection.copyWith(urgent: urgent);
    notifyListeners();
  }
}

class QuoteDemo extends StatefulWidget {
  const QuoteDemo({super.key, this.onSend = openWhatsApp});

  final Future<void> Function(String message) onSend;

  @override
  State<QuoteDemo> createState() => _QuoteDemoState();
}

class _QuoteDemoState extends State<QuoteDemo> {
  final QuoteController _controller = QuoteController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = QuoteStrings.of(context);
    final wide = Layout.width(context) >= 700;
    final pad = wide ? 32.0 : 18.0;

    final header = Padding(
      padding: const EdgeInsets.only(right: 56),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.title, style: AppType.display(context, wide ? 34 : 24, height: 1.1)),
          const SizedBox(height: 8),
          Text(t.subtitle.toUpperCase(), style: AppType.label(context)),
        ],
      ),
    );

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final selection = _controller.selection;
        final result = _controller.resultIn(t.currency);
        void send() => widget.onSend(t.whatsappMessage(selection, result));
        final options = _Options(controller: _controller, selection: selection, t: t);

        if (wide) {
          return Padding(
            padding: EdgeInsets.fromLTRB(pad, pad, pad, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                const SizedBox(height: 24),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: SingleChildScrollView(child: options)),
                      const SizedBox(width: 32),
                      SizedBox(
                        width: 340,
                        child: SingleChildScrollView(
                          child: _SummaryCard(result: result, t: t, onSend: send),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: EdgeInsets.fromLTRB(pad, pad, pad, 0), child: header),
            const SizedBox(height: 14),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(pad, 0, pad, 16),
                child: options,
              ),
            ),
            _SummaryBar(result: result, t: t, onSend: send),
          ],
        );
      },
    );
  }
}

class _Options extends StatelessWidget {
  const _Options({required this.controller, required this.selection, required this.t});

  final QuoteController controller;
  final QuoteSelection selection;
  final QuoteStrings t;

  @override
  Widget build(BuildContext context) {
    final extras = QuoteModel.extrasFor(selection.service);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepTitle(t.stepService),
        _Grid(
          maxColumns: 2,
          minTileWidth: 240,
          children: [
            for (final service in QuoteService.values)
              _Choice(
                label: t.serviceName(service),
                hint: t.serviceHint(service),
                selected: selection.service == service,
                onTap: () => controller.selectService(service),
              ),
          ],
        ),
        const SizedBox(height: 24),
        _StepTitle(t.stepComplexity),
        _Grid(
          maxColumns: 3,
          minTileWidth: 170,
          children: [
            for (final level in QuoteComplexity.values)
              _Choice(
                label: t.complexityName(level),
                hint: t.complexityHint(level),
                selected: selection.complexity == level,
                onTap: () => controller.selectComplexity(level),
              ),
          ],
        ),
        if (extras.isNotEmpty) ...[
          const SizedBox(height: 24),
          _StepTitle(t.stepExtras),
          _Grid(
            maxColumns: 2,
            minTileWidth: 240,
            children: [
              for (final extra in extras)
                _Choice(
                  label: t.extraName(extra),
                  selected: selection.extras.contains(extra),
                  check: true,
                  onTap: () => controller.toggleExtra(extra),
                ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        _Choice(
          label: t.urgentLabel,
          hint: t.urgentHint,
          selected: selection.urgent,
          check: true,
          onTap: () => controller.setUrgent(!selection.urgent),
        ),
      ],
    );
  }
}

class _StepTitle extends StatelessWidget {
  const _StepTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(text.toUpperCase(), style: AppType.label(context)),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.maxColumns, required this.minTileWidth, required this.children});

  final int maxColumns;
  final double minTileWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        final fit = ((constraints.maxWidth + gap) / (minTileWidth + gap)).floor();
        final columns = math.max(1, math.min(fit, maxColumns));
        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += columns) {
          final slice = children.sublist(i, math.min(i + columns, children.length));
          if (rows.isNotEmpty) rows.add(const SizedBox(height: gap));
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
        }
        return Column(children: rows);
      },
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
    this.hint,
    this.check = false,
  });

  final String label;
  final String? hint;
  final bool selected;
  final bool check;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final marker = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: check ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: check ? BorderRadius.circular(5) : null,
        color: selected ? palette.accentText : Colors.transparent,
        border: Border.all(color: selected ? palette.accentText : palette.muted, width: 1.5),
      ),
      child:
          selected
              ? Icon(
                check ? Icons.check_rounded : Icons.circle,
                size: check ? 14 : 8,
                color: palette.background,
              )
              : null,
    );

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      hint: hint,
      excludeSemantics: true,
      onTap: onTap,
      child: CursorTarget(
        child: Material(
          color: selected ? palette.accent.withValues(alpha: 0.12) : palette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(
              color: selected ? palette.accentText : palette.line,
              width: selected ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(padding: const EdgeInsets.only(top: 1), child: marker),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: AppType.body(
                            context,
                            size: 15,
                            height: 1.3,
                            weight: FontWeight.w500,
                            color: palette.ink,
                          ),
                        ),
                        if (hint != null) ...[
                          const SizedBox(height: 4),
                          Text(hint!, style: AppType.body(context, size: 13, height: 1.4)),
                        ],
                      ],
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

class _AnimatedPrice extends StatelessWidget {
  const _AnimatedPrice({required this.result, required this.t, required this.style});

  final QuoteResult result;
  final QuoteStrings t;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 420);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: result.minPrice.toDouble()),
        duration: duration,
        curve: Curves.easeOutCubic,
        builder:
            (context, low, _) => TweenAnimationBuilder<double>(
              tween: Tween<double>(end: result.maxPrice.toDouble()),
              duration: duration,
              curve: Curves.easeOutCubic,
              builder:
                  (context, high, _) =>
                      Text(t.priceRange(low.round(), high.round()), style: style, maxLines: 1),
            ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.result, required this.t, required this.onSend});

  final QuoteResult result;
  final QuoteStrings t;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final weeks = t.weeksLabel(result.minWeeks, result.maxWeeks);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              container: true,
              liveRegion: true,
              label:
                  '${t.summaryLabel}: ${t.priceRange(result.minPrice, result.maxPrice)} · $weeks',
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.estimateLabel.toUpperCase(),
                      style: AppType.label(context, color: palette.accentText),
                    ),
                    const SizedBox(height: 12),
                    _AnimatedPrice(result: result, t: t, style: AppType.display(context, 32)),
                    const SizedBox(height: 16),
                    Text(
                      t.timeLabel.toUpperCase(),
                      style: AppType.label(context, color: palette.accentText),
                    ),
                    const SizedBox(height: 8),
                    Text(weeks, style: AppType.display(context, 22, color: palette.ink)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Container(height: 1, color: palette.line),
            const SizedBox(height: 16),
            Text(t.disclaimer, style: AppType.body(context, size: 12, height: 1.45)),
            const SizedBox(height: 20),
            AppButton(label: t.sendWhatsApp, onPressed: onSend, small: true),
          ],
        ),
      ),
    );
  }
}

class _SummaryBar extends StatelessWidget {
  const _SummaryBar({required this.result, required this.t, required this.onSend});

  final QuoteResult result;
  final QuoteStrings t;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final weeks = t.weeksLabel(result.minWeeks, result.maxWeeks);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              container: true,
              liveRegion: true,
              label:
                  '${t.summaryLabel}: ${t.priceRange(result.minPrice, result.maxPrice)} · $weeks',
              child: ExcludeSemantics(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: _AnimatedPrice(
                        result: result,
                        t: t,
                        style: AppType.display(context, 22),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(weeks, style: AppType.body(context, size: 13, color: palette.ink)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(t.disclaimer, style: AppType.body(context, size: 11, height: 1.35)),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: AppButton(label: t.sendWhatsApp, onPressed: onSend, small: true),
            ),
          ],
        ),
      ),
    );
  }
}

class QuotePreview extends StatelessWidget {
  const QuotePreview({super.key});

  @override
  Widget build(BuildContext context) {
    final t = QuoteStrings.of(context);
    final palette = context.palette;
    final result = QuoteModel.estimate(const QuoteSelection(), currency: t.currency);
    const shown = [QuoteService.landing, QuoteService.app];

    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final service in shown)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color:
                          service == QuoteService.landing
                              ? palette.accent.withValues(alpha: 0.14)
                              : palette.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: service == QuoteService.landing ? palette.accentText : palette.line,
                        width: service == QuoteService.landing ? 1.5 : 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 14,
                            height: 14,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    service == QuoteService.landing
                                        ? palette.accentText
                                        : Colors.transparent,
                                border: Border.all(
                                  color:
                                      service == QuoteService.landing
                                          ? palette.accentText
                                          : palette.muted,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              t.serviceName(service),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppType.body(
                                context,
                                size: 14,
                                height: 1.2,
                                weight: FontWeight.w500,
                                color: palette.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 6),
              Text(
                t.priceRange(result.minPrice, result.maxPrice),
                maxLines: 1,
                style: AppType.display(context, 26, color: palette.accentText),
              ),
              const SizedBox(height: 6),
              Text(
                t.weeksLabel(result.minWeeks, result.maxWeeks),
                style: AppType.body(context, size: 14, color: palette.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
