# Flutter 3D Portfolio

A data-driven developer portfolio with real 3D depth: perspective tilt cards, a coverflow screenshot carousel, scroll-entrance reveals with 3D pitch, and a depth-parallax particle field. Every word on screen comes from one JSON file — swap the JSON, swap the developer.

## Run it

This repo ships `lib/`, `assets/`, and `pubspec.yaml`. Generate the platform folders once, then run:

```bash
cd flutter_3d_portfolio
flutter create . --platforms=web,android,ios
flutter pub get
flutter run -d chrome        # or any device
```

Works on web, Android, and iOS. Tilt follows the mouse on desktop/web and drag on touch.

## Where things live

| Path | What it does |
|---|---|
| `assets/data/portfolio_data.json` | All content — profile, stats, experience, skills, projects |
| `lib/models/portfolio.dart` | JSON parsing (handles rider/driver store links, null appStore, etc.) |
| `lib/core/three_d.dart` | `Tilt3D` (perspective tilt + glare) and `Reveal` (scroll entrance) |
| `lib/widgets/particle_field.dart` | Layered parallax starfield background |
| `lib/theme/app_theme.dart` | Palette + type scale (Space Grotesk / Inter) |
| `lib/sections/` | Hero, About, Experience timeline, Skills, Projects, Contact |

## Customize

- **New developer:** replace `assets/data/portfolio_data.json`. The schema is exactly the file included.
- **Colors:** edit `Palette` in `lib/theme/app_theme.dart` — everything derives from it.
- **Tilt intensity:** each `Tilt3D` takes `maxTilt` (radians) and `perspective`.
- **Reduced motion:** `Reveal` and `ParticleField` respect the OS "reduce animations" setting automatically.

## Notes

- Project screenshots load from the Play Store CDN URLs in the JSON via `cached_network_image`, with placeholders and error fallbacks.
- Google Fonts are fetched at runtime; for fully-offline builds, bundle the fonts and swap `google_fonts` for asset fonts.
