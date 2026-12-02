import 'package:flutter/material.dart';

import '../core/app_controller.dart';
import '../core/content.dart';
import '../core/theme.dart';

class IntroCurtain extends StatefulWidget {
  const IntroCurtain({super.key});

  @override
  State<IntroCurtain> createState() => _IntroCurtainState();
}

class _IntroCurtainState extends State<IntroCurtain> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  bool _notified = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      if (!_notified && _controller.value > 0.6) {
        _notified = true;
        AppScope.read(context).finishIntro();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) AppScope.read(context).finishIntro();
      });
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF070D0C);
    const paper = Color(0xFFEFF6F4);
    const accent = Color(0xFF2DD4BF);
    final height = MediaQuery.sizeOf(context).height;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        if (t >= 1) return const SizedBox.shrink();
        final fade = Curves.easeOut.transform((t / 0.35).clamp(0.0, 1.0));
        final slide = Curves.easeInOutCubic.transform(((t - 0.55) / 0.45).clamp(0.0, 1.0));
        return IgnorePointer(
          ignoring: slide > 0.1,
          child: Transform.translate(
            offset: Offset(0, -height * slide),
            child: ClipPath(
              clipper: _CurtainClipper(bulge: 80 * (1 - (slide - 0.5).abs() * 2).clamp(0.0, 1.0)),
              child: SizedBox.expand(
                child: ColoredBox(
                  color: ink,
                  child: Center(
                    child: Opacity(
                      opacity: fade,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const DecoratedBox(
                            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                            child: SizedBox(width: 12, height: 12),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            SiteConfig.wordmark,
                            style: AppType.display(
                              context,
                              32,
                              color: paper,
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
          ),
        );
      },
    );
  }
}

class _CurtainClipper extends CustomClipper<Path> {
  _CurtainClipper({required this.bulge});

  final double bulge;

  @override
  Path getClip(Size size) {
    final path =
        Path()
          ..lineTo(0, size.height - bulge)
          ..quadraticBezierTo(size.width / 2, size.height + bulge, size.width, size.height - bulge)
          ..lineTo(size.width, 0)
          ..close();
    return path;
  }

  @override
  bool shouldReclip(_CurtainClipper oldClipper) => oldClipper.bulge != bulge;
}
