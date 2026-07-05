import 'package:flutter/material.dart';

import '../core/responsive.dart';
import '../core/three_d.dart';
import '../models/portfolio.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class AboutSection extends StatelessWidget {
  final List<String> about;
  final String education;
  const AboutSection({super.key, required this.about, required this.education});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Reveal(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(eyebrow: 'About', title: 'The short version'),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final p in about) ...[
                  Text(p, style: t.bodyLarge),
                  const SizedBox(height: 16),
                ],
                Row(children: [
                  const Icon(Icons.school_outlined,
                      size: 18, color: Palette.cyan),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(education,
                        style: t.bodyMedium
                            ?.copyWith(color: Palette.text)),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ExperienceSection extends StatelessWidget {
  final List<Experience> experience;
  const ExperienceSection({super.key, required this.experience});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Reveal(
            child: SectionHeader(
                eyebrow: 'Experience', title: 'Where the miles came from')),
        for (var i = 0; i < experience.length; i++)
          Reveal(
            delay: Duration(milliseconds: 120 * i),
            child: _TimelineEntry(
              exp: experience[i],
              isLast: i == experience.length - 1,
            ),
          ),
      ],
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  final Experience exp;
  final bool isLast;
  const _TimelineEntry({required this.exp, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline spine.
          Column(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: Palette.heroGradient,
                  boxShadow: [
                    BoxShadow(
                        color: Palette.cyan.withOpacity(0.5), blurRadius: 12),
                  ],
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(width: 2, color: Palette.stroke),
                ),
            ],
          ),
          SizedBox(width: context.resp<double>(mobile: 16, desktop: 24)),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 32),
              child: Tilt3D(
                maxTilt: 0.04,
                hoverScale: 1.005,
                glare: false,
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(exp.role, style: t.titleMedium),
                          Text('· ${exp.company}',
                              style: t.bodyMedium
                                  ?.copyWith(color: Palette.cyan)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('${exp.period}  ·  ${exp.location}',
                          style: t.bodyMedium?.copyWith(fontSize: 13)),
                      const SizedBox(height: 14),
                      Text(exp.description, style: t.bodyMedium),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final tech in exp.technologies) TagChip(tech)
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
