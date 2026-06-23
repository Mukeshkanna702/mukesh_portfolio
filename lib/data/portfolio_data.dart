import '../models/project_model.dart';
import '../models/skill_model.dart';
import '../models/achievement_model.dart';
import 'package:flutter/material.dart';

class PortfolioData {
  PortfolioData._();

  // ── Roles for typewriter ─────────────────────────────────────────────────────
  static const List<String> roles = [
    'Flutter Developer',
    'Mobile Application Architect',
    'Android & iOS Specialist',
    'BLoC Architecture Expert',
    'Clean Code Enthusiast',
  ];

  // ── Projects ─────────────────────────────────────────────────────────────────
  static const List<ProjectModel> projects = [
    ProjectModel(
      id: 'starr',
      name: 'STARR BOARD',
      shortDescription: 'Employee Performance Management System',
      longDescription:
          'An 8-module enterprise performance platform with KPI dashboards, attendance tracking, '
          'task management, org charts, and rich data visualizations. Used by organizations to '
          'align team goals and drive measurable productivity improvements.',
      status: 'Live on Play Store & App Store',
      isLive: true,
      releases: '18 Releases',
      imagePlaceholder: 'SB',
      responsibilities: [
        'Flutter Development & Architecture',
        'BLoC State Management',
        'REST API Integration',
        'Push Notifications (WhatsApp Cloud API + Elixir)',
        'Deep Linking Architecture',
        'Enterprise Security (Root Detection, Secure Storage, OTP 2FA)',
        'Data Visualization (SyncFusion, fl_chart, Sankey, Radar)',
        'PDF & Excel Report Generation',
        'Speech-to-Text Integration',
        'GPS Geolocation Features',
        'Play Store & App Store Deployment',
        'Release Management (18 Builds)',
      ],
      technologies: [
        'Flutter', 'Dart', 'BLoC/Cubit', 'Clean Architecture', 'Dio', 'go_router',
        'SyncFusion', 'fl_chart', 'Sankey Chart', 'Radar Chart', 'GraphView',
        'OTP Autofill', 'Geolocation', 'Speech-to-Text', 'PDF Generation',
        'Excel Export', 'Deep Linking', 'safe_device', 'flutter_secure_storage',
        'get_it', 'WhatsApp Cloud API', 'Elixir Push Notifications',
      ],
      playStoreUrl: 'https://play.google.com/store/apps/details?id=com.tectalikalign.star',
      appStoreUrl: 'https://apps.apple.com/us/app/starr-board/id6738404615',
    ),
    ProjectModel(
      id: 'fabinos',
      name: 'FABINOS',
      shortDescription: 'Board Member Collaboration & Communication Platform',
      longDescription:
          'A secure family-business board-level governance platform with real-time WebSocket '
          'messaging, digital meeting management, document workflows, and AI-powered constitution '
          'assistant. Eliminates paper-based approvals via in-app digital signature capture.',
      status: 'Live on Play Store & App Store',
      isLive: true,
      releases: '18 Releases',
      imagePlaceholder: 'FB',
      responsibilities: [
        'Flutter Development & Architecture',
        'BLoC State Management',
        'Real-time WebSocket Messaging',
        'PDF Generation Pipeline',
        'Digital Signature Capture',
        'Cryptographic Data Protection',
        'Interactive Org Chart',
        'SyncFusion Gauge Dashboards',
        'Audio Recording & Playback',
        'Meeting Management System',
        'Document Workflow Automation',
        'Play Store & App Store Deployment',
      ],
      technologies: [
        'Flutter', 'Dart', 'BLoC/Cubit', 'Clean Architecture', 'Dio', 'WebSocket',
        'PDF Generation', 'flutter_pdfview', 'Digital Signature', 'Org Chart',
        'SyncFusion Gauges', 'Audio Recording', 'Crypto', 'Cached Network Image',
        'File Saver', 'Share Plus',
      ],
      playStoreUrl: 'https://play.google.com/store/apps/details?id=com.tectalikalign.board',
      appStoreUrl: 'https://apps.apple.com/us/app/fabinos/id6747063735',
    ),
    ProjectModel(
      id: 'jewell',
      name: 'JEWELL APP',
      shortDescription: 'Jewellery ERP Mobile Application',
      longDescription:
          'A mobile ERP companion for jewellery retail enabling real-time inventory lookup via '
          'QR/barcode scanning, product cataloguing with image capture, and REST API sync with '
          'offline fallback. Complete production build pipeline ready for immediate publication.',
      status: 'Production Ready – Deployment Pending',
      isLive: false,
      releases: 'Production Ready',
      imagePlaceholder: 'JA',
      responsibilities: [
        'Flutter Development',
        'State Management',
        'REST API Integration',
        'QR & Barcode Scanner',
        'Image Capture & Management',
        'Offline Storage & Sync',
        'Testing & QA',
        'Android AAB & iOS IPA Build',
        'App Signing & Store Assets',
        'Release Preparation',
      ],
      technologies: [
        'Flutter', 'Dart', 'REST APIs', 'mobile_scanner', 'Image Picker',
        'Share Plus', 'Shared Preferences', 'Offline Fallback',
      ],
    ),
  ];

  // ── Skill Categories ─────────────────────────────────────────────────────────
  static final List<SkillCategory> skillCategories = [
    SkillCategory(
      name: 'Mobile Development',
      icon: Icons.phone_android_rounded,
      skills: [
        const SkillModel(name: 'Flutter', category: 'Mobile', proficiency: 0.95),
        const SkillModel(name: 'Dart', category: 'Mobile', proficiency: 0.95),
        const SkillModel(name: 'Android', category: 'Mobile', proficiency: 0.85),
        const SkillModel(name: 'iOS', category: 'Mobile', proficiency: 0.80),
      ],
    ),
    SkillCategory(
      name: 'State Management',
      icon: Icons.account_tree_rounded,
      skills: [
        const SkillModel(name: 'BLoC / Cubit', category: 'State', proficiency: 0.92),
        const SkillModel(name: 'Provider', category: 'State', proficiency: 0.85),
        const SkillModel(name: 'Riverpod', category: 'State', proficiency: 0.75),
      ],
    ),
    SkillCategory(
      name: 'Architecture',
      icon: Icons.architecture_rounded,
      skills: [
        const SkillModel(name: 'Clean Architecture', category: 'Architecture', proficiency: 0.90),
        const SkillModel(name: 'Repository Pattern', category: 'Architecture', proficiency: 0.90),
        const SkillModel(name: 'MVVM', category: 'Architecture', proficiency: 0.82),
        const SkillModel(name: 'MVC', category: 'Architecture', proficiency: 0.80),
      ],
    ),
    SkillCategory(
      name: 'Networking & Backend',
      icon: Icons.api_rounded,
      skills: [
        const SkillModel(name: 'REST APIs', category: 'Backend', proficiency: 0.92),
        const SkillModel(name: 'Dio / HTTP', category: 'Backend', proficiency: 0.90),
        const SkillModel(name: 'WebSocket', category: 'Backend', proficiency: 0.82),
        const SkillModel(name: 'Firebase', category: 'Backend', proficiency: 0.78),
      ],
    ),
    SkillCategory(
      name: 'DevOps & Publishing',
      icon: Icons.rocket_launch_rounded,
      skills: [
        const SkillModel(name: 'Play Store', category: 'Publishing', proficiency: 0.95),
        const SkillModel(name: 'App Store Connect', category: 'Publishing', proficiency: 0.90),
        const SkillModel(name: 'Git / GitHub', category: 'Publishing', proficiency: 0.88),
        const SkillModel(name: 'Bitbucket', category: 'Publishing', proficiency: 0.82),
      ],
    ),
    SkillCategory(
      name: 'Tools & Specialties',
      icon: Icons.build_rounded,
      skills: [
        const SkillModel(name: 'Deep Linking', category: 'Tools', proficiency: 0.88),
        const SkillModel(name: 'PDF Generation', category: 'Tools', proficiency: 0.85),
        const SkillModel(name: 'Push Notifications', category: 'Tools', proficiency: 0.88),
        const SkillModel(name: 'Secure Storage', category: 'Tools', proficiency: 0.85),
      ],
    ),
  ];

  // ── Achievements ─────────────────────────────────────────────────────────────
  static const List<AchievementModel> achievements = [
    AchievementModel(
      value: '3', suffix: '+', label: 'Live Production Apps',
      description: 'Published on both Google Play Store and Apple App Store with 98%+ crash-free rate',
    ),
    AchievementModel(
      value: '18', suffix: '+', label: 'Production Releases',
      description: 'Per app — full CI ownership across Android AAB and iOS IPA pipeline',
    ),
    AchievementModel(
      value: '2', suffix: '+', label: 'Years Experience',
      description: 'Building and shipping enterprise Flutter applications at scale',
    ),
    AchievementModel(
      value: '98', suffix: '%', label: 'Crash-Free Rate',
      description: 'Maintained across all production apps through rigorous QA and monitoring',
    ),
    AchievementModel(
      value: '40', suffix: '%', label: 'Delivery Boost',
      description: 'Improved notification delivery and user action completion via deep-link pipeline',
    ),
    AchievementModel(
      value: '30', suffix: '%', label: 'Efficiency Gain',
      description: 'Improved organizational workflow efficiency with Starr Board platform',
    ),
  ];

  // ── Experience ───────────────────────────────────────────────────────────────
  static const List<Map<String, dynamic>> experience = [
    {
      'company': 'Tectalik – From Human to AI',
      'role': 'Flutter Developer',
      'period': 'March 2024 – Present',
      'duration': '2+ Years',
      'location': 'Chennai, India',
      'description':
          'Architected, built, and published 3 cross-platform Flutter apps on Play Store & App Store. '
          'Owned full release lifecycle from feature development to store submission.',
      'highlights': [
        'Implemented BLoC/Cubit + Clean Architecture + get_it DI',
        'Engineered enterprise security stack: root detection, OTP 2FA, encryption',
        'Built WhatsApp Cloud API + Elixir push notification pipeline',
        'Managed 18+ production releases per app on both stores',
        'Delivered PDF/Excel reports, Speech-to-Text, and GPS geolocation features',
      ],
    },
  ];
}
