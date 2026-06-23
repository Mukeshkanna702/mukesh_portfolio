import 'package:flutter/material.dart';

class SkillModel {
  final String name;
  final String category;
  final double proficiency;

  const SkillModel({
    required this.name,
    required this.category,
    required this.proficiency,
  });
}

class SkillCategory {
  final String name;
  final IconData icon;
  final List<SkillModel> skills;

  const SkillCategory({
    required this.name,
    required this.icon,
    required this.skills,
  });
}
