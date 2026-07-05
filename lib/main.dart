import 'package:flutter/material.dart';

import 'core/responsive.dart';
import 'models/portfolio.dart';
import 'sections/contact_section.dart';
import 'sections/experience_section.dart';
import 'sections/hero_section.dart';
import 'sections/projects_section.dart';
import 'sections/skills_section.dart';
import 'theme/app_theme.dart';
import 'widgets/particle_field.dart';

void main() => runApp(const PortfolioApp());

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Portfolio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: const PortfolioPage(),
    );
  }
}

class PortfolioPage extends StatelessWidget {
  const PortfolioPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Portfolio>(
        future: Portfolio.load(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Text('Could not load portfolio data.\n${snap.error}',
                  textAlign: TextAlign.center),
            );
          }
          if (!snap.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Palette.cyan),
            );
          }
          return _Body(data: snap.data!);
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final Portfolio data;
  const _Body({required this.data});

  @override
  Widget build(BuildContext context) {
    final width = context.screenWidth;
    final hPad = width > 1200
        ? (width - 1140) / 2
        : context.resp<double>(mobile: 20, tablet: 40, desktop: 48);
    final gap = SizedBox(
        height: context.resp<double>(mobile: 80, tablet: 104, desktop: 130));
    final topPad =
        context.resp<double>(mobile: 56, tablet: 72, desktop: 90);

    // Sections in a lazily-built list so Reveal entrances fire on scroll.
    final sections = <Widget>[
      SizedBox(height: topPad),
      HeroSection(personal: data.personal, stats: data.stats),
      gap,
      AboutSection(about: data.about, education: data.stats.education),
      gap,
      ExperienceSection(experience: data.experience),
      gap,
      SkillsSection(categories: data.skillCategories),
      gap,
      ProjectsSection(projects: data.projects),
      gap,
      ContactSection(personal: data.personal),
      const SizedBox(height: 60),
    ];

    return Stack(
      children: [
        // Depth-parallax particle field behind everything.
        const Positioned.fill(child: ParticleField()),
        // Soft radial glow anchoring the hero.
        Positioned(
          top: -220,
          right: -160,
          child: Container(
            width: 560,
            height: 560,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                Palette.blue.withOpacity(0.16),
                Colors.transparent,
              ]),
            ),
          ),
        ),
        Positioned(
          bottom: -260,
          left: -200,
          child: Container(
            width: 620,
            height: 620,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                Palette.violet.withOpacity(0.12),
                Colors.transparent,
              ]),
            ),
          ),
        ),
        ListView.builder(
          padding: EdgeInsets.symmetric(horizontal: hPad),
          itemCount: sections.length,
          itemBuilder: (context, i) => sections[i],
        ),
      ],
    );
  }
}
