class ProjectModel {
  final String id;
  final String name;
  final String shortDescription;
  final String longDescription;
  final String status;
  final List<String> responsibilities;
  final List<String> technologies;
  final String? playStoreUrl;
  final String? appStoreUrl;
  final String? githubUrl;
  final bool isLive;
  final String releases;
  final String imagePlaceholder;

  const ProjectModel({
    required this.id,
    required this.name,
    required this.shortDescription,
    required this.longDescription,
    required this.status,
    required this.responsibilities,
    required this.technologies,
    this.playStoreUrl,
    this.appStoreUrl,
    this.githubUrl,
    required this.isLive,
    this.releases = '',
    required this.imagePlaceholder,
  });
}
