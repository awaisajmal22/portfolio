import 'package:flutter/material.dart';

import '../core/responsive.dart';
import '../core/three_d.dart';
import '../models/portfolio.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class SkillsSection extends StatelessWidget {
  final List<SkillCategory> categories;
  const SkillsSection({super.key, required this.categories});

  @override
  Widget build(BuildContext context) {
    final columns = context.resp<int>(mobile: 1, tablet: 2, desktop: 3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Reveal(
            child: SectionHeader(
                eyebrow: 'Skills', title: 'Tools of the trade')),
        _MasonryGrid(
          columns: columns,
          spacing: 20,
          children: [
            for (var i = 0; i < categories.length; i++)
              Reveal(
                delay: Duration(milliseconds: 80 * (i % columns)),
                child: _SkillCard(category: categories[i]),
              ),
          ],
        ),
      ],
    );
  }
}

/// Simple column-balancing masonry so cards of different heights pack
/// tightly instead of leaving grid gaps.
class _MasonryGrid extends StatelessWidget {
  final int columns;
  final double spacing;
  final List<Widget> children;

  const _MasonryGrid({
    required this.columns,
    required this.spacing,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final cols = List.generate(columns, (_) => <Widget>[]);
    for (var i = 0; i < children.length; i++) {
      cols[i % columns].add(Padding(
        padding: EdgeInsets.only(bottom: spacing),
        child: children[i],
      ));
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < columns; i++) ...[
          Expanded(child: Column(children: cols[i])),
          if (i != columns - 1) SizedBox(width: spacing),
        ],
      ],
    );
  }
}

class _SkillCard extends StatelessWidget {
  final SkillCategory category;
  const _SkillCard({required this.category});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Tilt3D(
      maxTilt: 0.06,
      hoverScale: 1.01,
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(category.category, style: t.titleMedium),
            const SizedBox(height: 20),
            for (final s in category.skills) _SkillBar(skill: s),
          ],
        ),
      ),
    );
  }
}

class _SkillBar extends StatelessWidget {
  final Skill skill;
  const _SkillBar({required this.skill});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(skill.name,
                    style: t.bodyMedium
                        ?.copyWith(color: Palette.text, fontSize: 13)),
              ),
              Text('${skill.level}',
                  style: t.bodyMedium
                      ?.copyWith(color: Palette.cyan, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 7),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: skill.level / 100),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: Stack(children: [
                Container(height: 5, color: Palette.surface),
                FractionallySizedBox(
                  widthFactor: v,
                  child: Container(
                    height: 5,
                    decoration: BoxDecoration(
                      gradient: Palette.heroGradient,
                      boxShadow: [
                        BoxShadow(
                          color: Palette.cyan.withOpacity(0.4),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
