import 'package:flutter/material.dart';

import '../core/three_d.dart';
import '../models/portfolio.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class ContactSection extends StatelessWidget {
  final Personal personal;
  const ContactSection({super.key, required this.personal});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Reveal(
      child: Tilt3D(
        maxTilt: 0.05,
        child: GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 32),
          child: Column(
            children: [
              Text('LET’S BUILD SOMETHING', style: t.labelSmall),
              const SizedBox(height: 16),
              ShaderMask(
                shaderCallback: (r) => Palette.heroGradient.createShader(r),
                child: Text(
                  'Have an app in mind?',
                  textAlign: TextAlign.center,
                  style: t.displayMedium?.copyWith(color: Colors.white),
                ),
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Text(
                  'From idea to store listing — cross-platform, tested, and shipped.',
                  textAlign: TextAlign.center,
                  style: t.bodyLarge,
                ),
              ),
              const SizedBox(height: 32),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                alignment: WrapAlignment.center,
                children: [
                  GradientButton(
                    label: personal.email,
                    icon: Icons.mail_outline_rounded,
                    url: 'mailto:${personal.email}',
                  ),
                  OutlineIconButton(
                    label: personal.phone,
                    icon: Icons.phone_outlined,
                    url: 'tel:${personal.phone.replaceAll(' ', '')}',
                  ),
                  OutlineIconButton(
                    label: 'GitHub',
                    icon: Icons.code_rounded,
                    url: personal.github,
                  ),
                ],
              ),
              const SizedBox(height: 40),
              Text(
                '${personal.name} · ${personal.location}',
                style: t.bodyMedium?.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
