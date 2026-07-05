import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/responsive.dart';
import '../core/three_d.dart';
import '../models/portfolio.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class ProjectsSection extends StatelessWidget {
  final List<Project> projects;
  const ProjectsSection({super.key, required this.projects});

  @override
  Widget build(BuildContext context) {
    final columns = context.resp<int>(mobile: 1, tablet: 2, desktop: 3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Reveal(
            child:
                SectionHeader(eyebrow: 'Work', title: 'Shipped & live')),
        LayoutBuilder(builder: (context, constraints) {
          const spacing = 20.0;
          final itemWidth =
              (constraints.maxWidth - spacing * (columns - 1)) / columns;
          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              for (var i = 0; i < projects.length; i++)
                SizedBox(
                  width: itemWidth,
                  child: Reveal(
                    delay: Duration(milliseconds: 60 * (i % columns)),
                    child: _ProjectCard(project: projects[i]),
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final Project project;
  const _ProjectCard({required this.project});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Tilt3D(
      maxTilt: 0.10,
      child: GestureDetector(
        onTap: () => _ProjectSheet.show(context, project),
        child: GlassCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Screenshot strip (or gradient placeholder for spec projects).
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                child: SizedBox(
                  height: 170,
                  width: double.infinity,
                  child: project.images.isNotEmpty
                      ? _ScreenshotStrip(images: project.images.take(3).toList())
                      : Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Palette.violet.withOpacity(0.35),
                                Palette.blue.withOpacity(0.25),
                              ],
                            ),
                          ),
                          child: const Center(
                            child: Icon(Icons.view_in_ar_rounded,
                                size: 48, color: Palette.cyan),
                          ),
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                            child:
                                Text(project.name, style: t.titleMedium)),
                        if (project.storeLinks.isNotEmpty)
                          const Icon(Icons.open_in_new_rounded,
                              size: 16, color: Palette.textDim),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      project.description,
                      style: t.bodyMedium?.copyWith(fontSize: 13),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final tag in project.tags.take(4)) TagChip(tag)
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScreenshotStrip extends StatelessWidget {
  final List<String> images;
  const _ScreenshotStrip({required this.images});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final url in images)
          Expanded(
            child: CachedNetworkImage(
              imageUrl: url,
              height: 170,
              fit: BoxFit.cover,
              placeholder: (c, _) =>
                  Container(color: Palette.surfaceHi),
              errorWidget: (c, _, __) => Container(
                color: Palette.surfaceHi,
                child: const Icon(Icons.smartphone_rounded,
                    color: Palette.textDim),
              ),
            ),
          ),
      ],
    );
  }
}

/// Full project detail: swipeable screenshot carousel, highlights,
/// tags, and store buttons.
class _ProjectSheet extends StatefulWidget {
  final Project project;
  const _ProjectSheet({required this.project});

  static void show(BuildContext context, Project project) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 760),
      builder: (_) => _ProjectSheet(project: project),
    );
  }

  @override
  State<_ProjectSheet> createState() => _ProjectSheetState();
}

class _ProjectSheetState extends State<_ProjectSheet> {
  PageController? _page;
  double _current = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Wider pages on phones so each screenshot stays legible.
    _page ??= PageController(
      viewportFraction:
          context.resp<double>(mobile: 0.78, tablet: 0.62, desktop: 0.55),
    )..addListener(() => setState(() => _current = _page?.page ?? 0));
  }

  @override
  void dispose() {
    _page?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final p = widget.project;
    final hPad = context.resp<double>(mobile: 20, tablet: 24, desktop: 28);

    return Container(
      margin: EdgeInsets.all(context.isMobile ? 8 : 12),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Palette.stroke),
      ),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: context.isMobile ? 0.92 : 0.85,
        minChildSize: 0.5,
        builder: (context, scroll) => ListView(
          controller: scroll,
          padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 40),
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Palette.stroke,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(p.name,
                style: t.displayMedium?.copyWith(
                    fontSize: context.resp<double>(
                        mobile: 24, tablet: 27, desktop: 30))),
            const SizedBox(height: 10),
            Text(p.description, style: t.bodyLarge),
            const SizedBox(height: 24),

            // 3D coverflow-style carousel: side pages recede in depth.
            if (p.images.isNotEmpty) ...[
              SizedBox(
                height: context.resp<double>(
                    mobile: 300, tablet: 340, desktop: 380),
                child: PageView.builder(
                  controller: _page,
                  itemCount: p.images.length,
                  itemBuilder: (context, i) {
                    final delta = (i - _current);
                    final m = Matrix4.identity()
                      ..setEntry(3, 2, 0.0016)
                      ..rotateY(delta.clamp(-1.0, 1.0) * -0.45)
                      ..scale(1 - delta.abs().clamp(0.0, 1.0) * 0.12);
                    return Transform(
                      transform: m,
                      alignment: Alignment.center,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: CachedNetworkImage(
                            imageUrl: p.images[i],
                            fit: BoxFit.cover,
                            placeholder: (c, _) =>
                                Container(color: Palette.surfaceHi),
                            errorWidget: (c, _, __) => Container(
                              color: Palette.surfaceHi,
                              child: const Icon(Icons.broken_image_outlined,
                                  color: Palette.textDim),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 28),
            ],

            if (p.highlights.isNotEmpty) ...[
              Text('Highlights', style: t.titleMedium),
              const SizedBox(height: 12),
              for (final h in p.highlights)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 5),
                        child: Icon(Icons.bolt_rounded,
                            size: 15, color: Palette.amber),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(h, style: t.bodyMedium)),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
            ],

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final tag in p.tags) TagChip(tag)],
            ),

            if (p.storeLinks.isNotEmpty) ...[
              const SizedBox(height: 28),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final link in p.storeLinks)
                    GradientButton(
                      label: link.label,
                      icon: link.label.contains('App Store')
                          ? Icons.apple
                          : Icons.play_arrow_rounded,
                      url: link.url,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
