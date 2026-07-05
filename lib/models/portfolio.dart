import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Root model — everything on screen comes from `assets/data/portfolio_data.json`.
class Portfolio {
  final Personal personal;
  final Stats stats;
  final List<String> about;
  final List<Experience> experience;
  final List<SkillCategory> skillCategories;
  final List<Project> projects;

  const Portfolio({
    required this.personal,
    required this.stats,
    required this.about,
    required this.experience,
    required this.skillCategories,
    required this.projects,
  });

  static Future<Portfolio> load() async {
    final raw = await rootBundle.loadString('assets/data/portfolio_data.json');
    return Portfolio.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  factory Portfolio.fromJson(Map<String, dynamic> json) => Portfolio(
        personal: Personal.fromJson(json['personal'] as Map<String, dynamic>),
        stats: Stats.fromJson(json['stats'] as Map<String, dynamic>),
        about: (json['about'] as List? ?? const []).cast<String>(),
        experience: (json['experience'] as List? ?? const [])
            .map((e) => Experience.fromJson(e as Map<String, dynamic>))
            .toList(),
        skillCategories: (json['skills'] as List? ?? const [])
            .map((e) => SkillCategory.fromJson(e as Map<String, dynamic>))
            .toList(),
        projects: (json['projects'] as List? ?? const [])
            .map((e) => Project.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class Personal {
  final String name;
  final String title;
  final String email;
  final String phone;
  final String location;
  final String github;
  final String image;
  final String summary;

  const Personal({
    required this.name,
    required this.title,
    required this.email,
    required this.phone,
    required this.location,
    required this.github,
    required this.image,
    required this.summary,
  });

  factory Personal.fromJson(Map<String, dynamic> j) => Personal(
        name: j['name'] as String? ?? '',
        title: j['title'] as String? ?? '',
        email: j['email'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
        location: j['location'] as String? ?? '',
        github: j['github'] as String? ?? '',
        image: j['image'] as String? ?? '',
        summary: j['summary'] as String? ?? '',
      );
}

class Stats {
  final String yearsExperience;
  final String projectsDelivered;
  final String companies;
  final String education;

  const Stats({
    required this.yearsExperience,
    required this.projectsDelivered,
    required this.companies,
    required this.education,
  });

  factory Stats.fromJson(Map<String, dynamic> j) => Stats(
        yearsExperience: '${j['yearsExperience'] ?? ''}',
        projectsDelivered: '${j['projectsDelivered'] ?? ''}',
        companies: '${j['companies'] ?? ''}',
        education: '${j['education'] ?? ''}',
      );
}

class Experience {
  final String company;
  final String role;
  final String period;
  final String location;
  final String description;
  final List<String> technologies;

  const Experience({
    required this.company,
    required this.role,
    required this.period,
    required this.location,
    required this.description,
    required this.technologies,
  });

  factory Experience.fromJson(Map<String, dynamic> j) => Experience(
        company: j['company'] as String? ?? '',
        role: j['role'] as String? ?? '',
        period: j['period'] as String? ?? '',
        location: j['location'] as String? ?? '',
        description: j['description'] as String? ?? '',
        technologies: (j['technologies'] as List? ?? const []).cast<String>(),
      );
}

class SkillCategory {
  final String category;
  final List<Skill> skills;

  const SkillCategory({required this.category, required this.skills});

  factory SkillCategory.fromJson(Map<String, dynamic> j) => SkillCategory(
        category: j['category'] as String? ?? '',
        skills: (j['skills'] as List? ?? const [])
            .map((e) => Skill.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class Skill {
  final String name;
  final int level; // 0–100

  const Skill({required this.name, required this.level});

  factory Skill.fromJson(Map<String, dynamic> j) => Skill(
        // Some entries contain literal "\n" — collapse to a single line.
        name: (j['name'] as String? ?? '').replaceAll('\n', ' ').trim(),
        level: (j['level'] as num? ?? 0).toInt(),
      );
}

/// A store link with a label, so projects with multiple builds
/// (e.g. rider + driver apps) render every button they have.
class StoreLink {
  final String label;
  final String url;
  const StoreLink(this.label, this.url);
}

class Project {
  final String name;
  final String description;
  final List<String> tags;
  final List<String> highlights;
  final List<String> images;
  final List<StoreLink> storeLinks;

  const Project({
    required this.name,
    required this.description,
    required this.tags,
    required this.highlights,
    required this.images,
    required this.storeLinks,
  });

  factory Project.fromJson(Map<String, dynamic> j) {
    final links = <StoreLink>[];
    void add(String key, String label) {
      final v = j[key];
      if (v is String && v.trim().isNotEmpty) links.add(StoreLink(label, v));
    }

    add('playStore', 'Google Play');
    add('appStore', 'App Store');
    add('playStoreRider', 'Rider · Google Play');
    add('playStoreDriver', 'Driver · Google Play');
    add('appStoreRider', 'Rider · App Store');
    add('appStoreDriver', 'Driver · App Store');

    return Project(
      name: j['name'] as String? ?? '',
      description: j['description'] as String? ?? '',
      tags: (j['tags'] as List? ?? const []).cast<String>(),
      highlights: (j['highlights'] as List? ?? const []).cast<String>(),
      images: (j['images'] as List? ?? const []).cast<String>(),
      storeLinks: links,
    );
  }
}
