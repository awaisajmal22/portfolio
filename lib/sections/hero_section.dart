import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/responsive.dart';
import '../core/three_d.dart';
import '../models/portfolio.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class HeroSection extends StatelessWidget {
  final Personal personal;
  final Stats stats;
  const HeroSection({super.key, required this.personal, required this.stats});

  @override
  Widget build(BuildContext context) {
    final intro = _Intro(personal: personal);
    final card = _IdentityCard(personal: personal, stats: stats);

    return Reveal(
      child: context.isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 6, child: intro),
                const SizedBox(width: 48),
                Expanded(flex: 5, child: card),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                intro,
                SizedBox(height: context.isMobile ? 40 : 48),
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                        maxWidth: context.isMobile ? 340 : 420),
                    child: card,
                  ),
                ),
              ],
            ),
    );
  }
}

class _Intro extends StatelessWidget {
  final Personal personal;
  const _Intro({required this.personal});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${personal.title} · ${personal.location}'.toUpperCase(),
            style: t.labelSmall),
        const SizedBox(height: 18),
        ShaderMask(
          shaderCallback: (r) => Palette.heroGradient.createShader(r),
          child: Text(
            personal.name,
            style: t.displayLarge?.copyWith(
              color: Colors.white,
              fontSize: context.resp<double>(
                  mobile: 38, tablet: 50, desktop: 64),
            ),
          ),
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(personal.summary, style: t.bodyLarge),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            GradientButton(
              label: 'Email me',
              icon: Icons.mail_outline_rounded,
              url: 'mailto:${personal.email}',
            ),
            OutlineIconButton(
              label: 'GitHub',
              icon: Icons.code_rounded,
              url: personal.github,
            ),
          ],
        ),
      ],
    );
  }
}

/// The signature element: a floating identity card with real 3D tilt,
/// an orbiting gradient ring, and the key stats etched on its face.
class _IdentityCard extends StatefulWidget {
  final Personal personal;
  final Stats stats;
  const _IdentityCard({required this.personal, required this.stats});

  @override
  State<_IdentityCard> createState() => _IdentityCardState();
}

class _IdentityCardState extends State<_IdentityCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbit = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();

  @override
  void dispose() {
    _orbit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final initials = widget.personal.name
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0])
        .take(2)
        .join()
        .toUpperCase();

    return Tilt3D(
      maxTilt: 0.16,
      child: AspectRatio(
        aspectRatio: 0.82,
        child: GlassCard(
          padding: EdgeInsets.all(
              context.resp<double>(mobile: 24, tablet: 28, desktop: 32)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar with orbiting dot.
              SizedBox(
                width: 118,
                height: 118,
                child: AnimatedBuilder(
                  animation: _orbit,
                  builder: (context, _) {
                    final a = _orbit.value * math.pi * 2;
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: SweepGradient(
                              transform: GradientRotation(a),
                              colors: const [
                                Palette.cyan,
                                Palette.violet,
                                Colors.transparent,
                                Palette.cyan,
                              ],
                              stops: const [0.0, 0.4, 0.75, 1.0],
                            ),
                          ),
                        ),
                        Container(
                          width: 108,
                          height: 108,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Palette.surfaceHi,
                          ),
                          alignment: Alignment.center,
                          child: Text(initials,
                              style: t.displayMedium
                                  ?.copyWith(fontSize: 34, letterSpacing: 0)),
                        ),
                        // Orbiting satellite dot.
                        Transform.translate(
                          offset: Offset(math.cos(a) * 59, math.sin(a) * 59),
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Palette.cyan,
                              boxShadow: [
                                BoxShadow(
                                  color: Palette.cyan.withOpacity(0.8),
                                  blurRadius: 10,
                                )
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.personal.name, style: t.headlineMedium),
                  const SizedBox(height: 4),
                  Text(widget.personal.title,
                      style: t.bodyMedium?.copyWith(color: Palette.cyan)),
                ],
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    _Stat(
                        value: widget.stats.yearsExperience, label: 'years'),
                    _divider(),
                    _Stat(
                        value: widget.stats.projectsDelivered,
                        label: 'projects'),
                    _divider(),
                    _Stat(value: widget.stats.companies, label: 'companies'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 34,
        margin: const EdgeInsets.symmetric(horizontal: 20),
        color: Palette.stroke,
      );
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: t.headlineMedium?.copyWith(color: Palette.cyan)),
        Text(label, style: t.bodyMedium?.copyWith(fontSize: 12)),
      ],
    );
  }
}
