import 'package:flutter/material.dart';

/// Real perspective tilt. Wraps any child in a Matrix4 with a
/// perspective entry, then rotates it toward the pointer (desktop/web)
/// or the drag position (touch). Springs back on exit/release.
///
/// Sizing is read from the render box at event time, so this works
/// inside scroll views, IntrinsicHeight, and unbounded parents.
class Tilt3D extends StatefulWidget {
  final Widget child;

  /// Max rotation in radians (~0.12 ≈ 7°).
  final double maxTilt;

  /// Perspective strength. 0.0012–0.002 looks natural.
  final double perspective;

  /// Scale applied while the pointer is engaged.
  final double hoverScale;

  /// Optional glare overlay that follows the tilt.
  final bool glare;

  const Tilt3D({
    super.key,
    required this.child,
    this.maxTilt = 0.12,
    this.perspective = 0.0015,
    this.hoverScale = 1.02,
    this.glare = true,
  });

  @override
  State<Tilt3D> createState() => _Tilt3DState();
}

class _Tilt3DState extends State<Tilt3D> {
  final _boxKey = GlobalKey();

  // Normalised pointer position, -1..1 from card centre.
  Offset _pos = Offset.zero;
  bool _engaged = false;

  void _update(Offset globalPosition) {
    final box = _boxKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || box.size.isEmpty) return;
    final local = box.globalToLocal(globalPosition);
    setState(() {
      _engaged = true;
      _pos = Offset(
        ((local.dx / box.size.width) * 2 - 1).clamp(-1.0, 1.0),
        ((local.dy / box.size.height) * 2 - 1).clamp(-1.0, 1.0),
      );
    });
  }

  void _reset() {
    if (!mounted) return;
    setState(() {
      _engaged = false;
      _pos = Offset.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return KeyedSubtree(key: _boxKey, child: widget.child);
    }

    return MouseRegion(
      onHover: (e) => _update(e.position),
      onExit: (_) => _reset(),
      child: GestureDetector(
        onPanStart: (d) => _update(d.globalPosition),
        onPanUpdate: (d) => _update(d.globalPosition),
        onPanEnd: (_) => _reset(),
        onPanCancel: _reset,
        child: TweenAnimationBuilder<Offset>(
          tween: Tween(end: _pos),
          duration: Duration(milliseconds: _engaged ? 90 : 450),
          curve: _engaged ? Curves.easeOut : Curves.elasticOut,
          builder: (context, pos, child) {
            final m = Matrix4.identity()
              ..setEntry(3, 2, widget.perspective)
              ..rotateX(-pos.dy * widget.maxTilt)
              ..rotateY(pos.dx * widget.maxTilt)
              ..scale(_engaged ? widget.hoverScale : 1.0);
            return Transform(
              transform: m,
              alignment: Alignment.center,
              child: Stack(
                children: [
                  child!,
                  if (widget.glare)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                center: Alignment(-pos.dx, -pos.dy),
                                radius: 1.4,
                                colors: [
                                  Colors.white
                                      .withOpacity(_engaged ? 0.10 : 0.0),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
          child: KeyedSubtree(key: _boxKey, child: widget.child),
        ),
      ),
    );
  }
}

/// Entrance reveal: rises out of the page with a slight 3D pitch.
/// Because sections live in a lazily-built scroll view, the animation
/// fires the first time the widget scrolls into view.
class Reveal extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;

  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 650),
  });

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.duration);
  late final Animation<double> _t =
      CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return widget.child;

    return AnimatedBuilder(
      animation: _t,
      builder: (context, child) {
        final v = _t.value;
        final m = Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..translate(0.0, 36 * (1 - v))
          ..rotateX(0.10 * (1 - v));
        return Opacity(
          opacity: v.clamp(0.0, 1.0),
          child: Transform(
              transform: m, alignment: Alignment.topCenter, child: child),
        );
      },
      child: widget.child,
    );
  }
}
