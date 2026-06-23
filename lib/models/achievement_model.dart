class AchievementModel {
  final String value;
  final String suffix;
  final String label;
  final String description;

  const AchievementModel({
    required this.value,
    this.suffix = '',
    required this.label,
    required this.description,
  });
}
