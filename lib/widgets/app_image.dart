import 'package:flutter/material.dart';

import '../core/theme.dart';

class AppImage extends StatelessWidget {
  const AppImage(
    this.source, {
    super.key,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.semanticLabel,
  });

  final String source;
  final BoxFit fit;
  final Alignment alignment;
  final String? semanticLabel;

  bool get _isNetwork => source.startsWith('http');

  @override
  Widget build(BuildContext context) {
    final fallback = _Fallback(seed: source);
    Widget frame(BuildContext context, Widget child, int? frameNumber, bool wasSynchronous) {
      if (wasSynchronous) return child;
      return AnimatedOpacity(
        opacity: frameNumber == null ? 0 : 1,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOut,
        child: child,
      );
    }

    final image =
        _isNetwork
            ? Image.network(
              source,
              fit: fit,
              alignment: alignment,
              width: double.infinity,
              height: double.infinity,
              semanticLabel: semanticLabel,
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              frameBuilder: frame,
              errorBuilder: (context, error, stack) => fallback,
            )
            : Image.asset(
              source,
              fit: fit,
              alignment: alignment,
              width: double.infinity,
              height: double.infinity,
              semanticLabel: semanticLabel,
              frameBuilder: frame,
              errorBuilder: (context, error, stack) => fallback,
            );

    return ColoredBox(color: context.palette.surface, child: image);
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.seed});

  final String seed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final hue = (seed.hashCode.abs() % 360).toDouble();
    final a = HSLColor.fromAHSL(1, hue, 0.12, 0.62).toColor();
    final b = HSLColor.fromAHSL(1, (hue + 40) % 360, 0.18, 0.4).toColor();
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [a, b],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 40,
          color: palette.background.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}
