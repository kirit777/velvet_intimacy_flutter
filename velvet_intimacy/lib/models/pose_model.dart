class PoseModel {
  final int id;
  final String name;
  final String category;
  final String difficulty;
  final int intimacy; // 1 to 5
  final String tagline;
  final String description;
  final List<String> steps;
  final String tip;

  const PoseModel({
    required this.id,
    required this.name,
    required this.category,
    required this.difficulty,
    required this.intimacy,
    required this.tagline,
    required this.description,
    required this.steps,
    required this.tip,
  });

  String get code => '#${id.toString().padLeft(2, '0')}';

  /// Expects assets/pose_image/pose_01.png through assets/pose_image/pose_53.png
  String get assetPath => 'assets/pose_image/pose_${id.toString().padLeft(2, '0')}.png';
}